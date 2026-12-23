import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { formatRange, formatTime, formatDate, refundLines, safeJson, saleState, sortTiers, tierLabel } from "@/lib/events";
import { eventById } from "@/lib/queries";
import { SITE_URL, type EventDetail } from "@/lib/supabase";

export const revalidate = 60;

type Props = { params: Promise<{ id: string }> };

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const event = await eventById((await params).id);
  if (!event) return { title: "Event not found", robots: { index: false } };
  const description = event.summary ?? `${formatDate(event.starts_at)}${event.city ? `, ${event.city}` : ""}. Book on BIGSHOR.`;
  const images = event.cover_url ? [event.cover_url] : undefined;
  return {
    title: event.title,
    description,
    alternates: { canonical: `/e/${event.id}` },
    openGraph: { title: event.title, description, url: `/e/${event.id}`, images },
    twitter: { card: images ? "summary_large_image" : "summary", title: event.title, description, images },
  };
}

/** Lets search engines show the date, place and price. https://schema.org/Event */
function structuredData(e: EventDetail) {
  const online = { "@type": "VirtualLocation", url: `${SITE_URL}/e/${e.id}` };
  const place = { "@type": "Place", name: e.venues?.name ?? e.city, address: e.venues?.address ?? e.city };
  return {
    "@context": "https://schema.org",
    "@type": "Event",
    name: e.title,
    description: e.summary ?? undefined,
    image: e.cover_url ? [e.cover_url] : undefined,
    startDate: e.starts_at,
    endDate: e.ends_at,
    eventStatus: `https://schema.org/${e.status === "cancelled" ? "EventCancelled" : "EventScheduled"}`,
    eventAttendanceMode: `https://schema.org/${{ online: "Online", hybrid: "Mixed" }[e.mode] ?? "Offline"}EventAttendanceMode`,
    location: e.mode === "online" ? online : e.mode === "hybrid" ? [place, online] : place,
    organizer: e.organizers ? { "@type": "Organization", name: e.organizers.name } : undefined,
    offers: e.ticket_tiers.map((t) => ({
      "@type": "Offer",
      name: t.name,
      price: (t.price_paise / 100).toFixed(2),
      priceCurrency: "INR",
      url: `${SITE_URL}/e/${e.id}`,
      availability: `https://schema.org/${{ on_sale: "InStock", sold_out: "SoldOut", not_started: "PreOrder", closed: "OutOfStock" }[saleState(t)]}`,
    })),
  };
}

export default async function EventPage({ params }: Props) {
  const event = await eventById((await params).id);
  if (!event) notFound();
  const ended = event.status === "ended" || Date.parse(event.ends_at) <= Date.now();
  const cancelled = event.status === "cancelled";
  const tiers = sortTiers(event.ticket_tiers);
  const canBook = !ended && !cancelled && tiers.some((t) => saleState(t) === "on_sale");
  const address = [event.venues?.name, event.venues?.address].filter(Boolean).join(", ") || event.city || "";
  const sessions = [...event.event_sessions].sort((a, b) => a.starts_at.localeCompare(b.starts_at));

  return (
    <main className="event">
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: safeJson(structuredData(event)) }} />
      {cancelled && (
        <p className="notice" role="status">
          This event was cancelled{event.cancelled_reason ? `: ${event.cancelled_reason}` : "."} Everyone who booked gets a full refund.
        </p>
      )}
      {ended && !cancelled && <p className="notice" role="status">This event has ended.</p>}
      {event.cover_url && <img className="hero" src={event.cover_url} alt="" width={1280} height={720} fetchPriority="high" />}
      <h1>{event.title}</h1>
      <p className="muted">
        <time dateTime={event.starts_at}>{formatRange(event.starts_at, event.ends_at)}</time>
        <br />
        {event.mode === "online" ? "Online. The joining link is shown to ticket holders in the app." : (
          <a href={`https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(address)}`} rel="noreferrer">{address}</a>
        )}
        {event.mode === "hybrid" && " and online"}
        {event.organizers && <><br />Hosted by {event.organizers.name}</>}
      </p>
      {event.summary && <p className="lead">{event.summary}</p>}
      {event.description && <p className="prose">{event.description}</p>}

      {sessions.length > 0 && (
        <section aria-labelledby="agenda">
          <h2 id="agenda">Agenda</h2>
          <ol className="tiers">
            {sessions.map((s) => (
              <li key={s.id}>
                <span><strong>{s.title}</strong>{s.description && <><br />{s.description}</>}{s.location && <><br /><span className="muted">{s.location}</span></>}</span>
                <time className="nowrap" dateTime={s.starts_at}>{formatTime(s.starts_at)}</time>
              </li>
            ))}
          </ol>
        </section>
      )}

      {event.speakers.length > 0 && (
        <section aria-labelledby="speakers">
          <h2 id="speakers">Speakers</h2>
          <ul className="people">
            {event.speakers.map((s) => <li key={s.id}><strong>{s.name}</strong>{s.title && <span className="muted">{s.title}</span>}</li>)}
          </ul>
        </section>
      )}

      {tiers.length > 0 && (
        <section aria-labelledby="tickets">
          <h2 id="tickets">Tickets</h2>
          <ul className="tiers">
            {tiers.map((t) => (
              <li key={t.id}>
                <span>{t.name}{t.description && <><br /><span className="muted">{t.description}</span></>}</span>
                <span className="nowrap">{ended || cancelled ? "Closed" : tierLabel(t)}</span>
              </li>
            ))}
          </ul>
          <p className="muted">A small booking fee and its GST are added at checkout for paid tickets. You see the full amount before you pay.</p>
        </section>
      )}

      {canBook && (
        <p className="book">
          <a className="button" href={`bigshor://app/e/${event.id}`}>Book in the BIGSHOR app</a>
          <span className="muted">Booking happens in the app. If nothing opens, install BIGSHOR on this phone first.</span>
        </p>
      )}

      {!ended && !cancelled && (
        <section aria-labelledby="refunds">
          <h2 id="refunds">Refunds</h2>
          <ul>{refundLines(event.refund_policy).map((l) => <li key={l}>{l}</li>)}</ul>
        </section>
      )}
    </main>
  );
}
