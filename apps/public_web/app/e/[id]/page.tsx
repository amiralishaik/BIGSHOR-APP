import type { Metadata } from "next";
import { notFound } from "next/navigation";
import Link from "next/link";
import { EventGrid } from "@/components/event-grid";
import { GoodToKnow, Questions, Reviews } from "@/components/event-extras";
import { Share } from "@/components/share";
import { categoryGuide, packingList } from "@/lib/content";
import { byDay, duration, fewLeft, googleCalendar, shareText, soon, timeSpan } from "@/lib/discover";
import { formatRange, formatDate, refundLines, safeJson, saleState, sortTiers, tierLabel } from "@/lib/events";
import { placeOf } from "@/lib/place";
import { eventById, eventExtras, moreEvents } from "@/lib/queries";
import { SITE_URL, type EventDetail } from "@/lib/supabase";

export const revalidate = 60;

type Props = { params: Promise<{ id: string }> };

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const event = await eventById((await params).id);
  if (!event) return { title: "Event not found", robots: { index: false } };
  const description = event.summary ?? `${formatDate(event.starts_at)}${event.city ? `, ${event.city}` : ""}. Book on BIGSHOR.`;
  const images = event.cover_url ? [event.cover_url] : ["/opengraph-image"];
  return {
    title: event.title,
    description,
    alternates: { canonical: `/e/${event.id}` },
    openGraph: { title: event.title, description, url: `/e/${event.id}`, images },
    twitter: { card: "summary_large_image", title: event.title, description, images },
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
  const address = placeOf(event);
  const days = byDay(event.event_sessions);
  const near = cancelled ? null : soon(event.starts_at, event.ends_at);
  const few = cancelled ? null : fewLeft(tiers);
  const guide = event.categories && categoryGuide(event.categories.slug);
  const [extras, fromHost, similar] = await Promise.all([
    eventExtras(event.id),
    moreEvents("organizer_id", event.organizers?.id, event.id),
    moreEvents("categories.slug", event.categories?.slug, event.id),
  ]);
  const alsoLike = similar.filter((e) => !fromHost.some((h) => h.id === e.id));
  const crumbs = {
    "@context": "https://schema.org", "@type": "BreadcrumbList",
    itemListElement: [["Events", SITE_URL], ...(event.categories ? [[event.categories.name, `${SITE_URL}/?category=${event.categories.slug}`]] : []), [event.title, `${SITE_URL}/e/${event.id}`]]
      .map(([name, item], i) => ({ "@type": "ListItem", position: i + 1, name, item })),
  };

  return (
    <main className="event">
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: safeJson([structuredData(event), crumbs]) }} />
      <nav aria-label="Breadcrumb" className="crumbs">
        <Link href="/">Events</Link>
        {event.categories && <> <span aria-hidden="true">/</span> <Link href={`/?category=${event.categories.slug}`}>{event.categories.name}</Link></>}
      </nav>
      {cancelled && (
        <p className="notice" role="status">
          This event was cancelled{event.cancelled_reason ? `: ${event.cancelled_reason}` : "."} Everyone who booked gets a full refund.
        </p>
      )}
      {ended && !cancelled && <p className="notice" role="status">This event has ended.</p>}
      {event.cover_url && <img className="hero" src={event.cover_url} alt="" width={1280} height={720} fetchPriority="high" />}
      <h1>{event.title}</h1>
      {(near || few) && <p>{near && <span className="tag">{near}</span>}{few && <span className="few">{few}</span>}</p>}
      <p className="muted">
        <time dateTime={event.starts_at}>{formatRange(event.starts_at, event.ends_at)}</time> ({duration(event.starts_at, event.ends_at)})
        <br />
        {event.mode === "online" ? "Online. The joining link is shown to ticket holders in the app." : (
          <a href={`https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(address)}`} rel="noreferrer">{address}</a>
        )}
        {event.mode === "hybrid" && " and online"}
        {event.organizers && <><br />Hosted by <Link href={`/o/${event.organizers.id}`}>{event.organizers.name}</Link>{event.organizers.kyc_status === "verified" && " (verified)"}</>}
      </p>
      <Share text={shareText(event, address, SITE_URL)} url={`${SITE_URL}/e/${event.id}`} />
      {!ended && !cancelled && (
        <div className="actions">
          <a className="quiet" href={`/e/${event.id}/calendar.ics`} download>Add to calendar</a>
          <a className="quiet" href={googleCalendar(event, address, SITE_URL)} target="_blank" rel="noreferrer">Google Calendar</a>
        </div>
      )}
      {event.summary && <p className="lead">{event.summary}</p>}
      {event.description && <p className="prose">{event.description}</p>}

      {days.length > 0 && (
        <section aria-labelledby="agenda">
          <h2 id="agenda">Agenda</h2>
          {days.map((d) => (
            <div key={d.day}>
              {days.length > 1 && <h3>{d.day}</h3>}
              <ol className="tiers">
                {d.items.map((s) => (
                  <li key={s.id}>
                    <span><strong>{s.title}</strong>{s.description && <><br />{s.description}</>}{s.location && <><br /><span className="muted">{s.location}</span></>}</span>
                    <time className="nowrap" dateTime={s.starts_at}>{timeSpan(s.starts_at, s.ends_at)}</time>
                  </li>
                ))}
              </ol>
            </div>
          ))}
        </section>
      )}

      {event.speakers.length > 0 && (
        <section aria-labelledby="speakers">
          <h2 id="speakers">Speakers</h2>
          <ul className="people">
            {event.speakers.map((s) => <li key={s.id}><strong>{s.name}</strong>{s.title && <span className="muted">{s.title}</span>}{s.bio && <span>{s.bio}</span>}</li>)}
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

      {!cancelled && <GoodToKnow details={extras.details} />}
      <Questions faqs={extras.faqs} questions={extras.questions} />
      <Reviews reviews={extras.reviews} />

      {guide && !ended && !cancelled && (
        <section aria-labelledby="first">
          <h2 id="first">If this is your first time</h2>
          <p>{guide.expect} {guide.firstTime}</p>
          <p className="muted">Worth bringing: {guide.bring.join(", ").toLowerCase()}.{packingList(guide.slug) && <> <Link href={`/packing/${guide.slug}`}>Full packing list</Link></>}</p>
        </section>
      )}

      {event.organizers?.description && (
        <section aria-labelledby="host"><h2 id="host">About {event.organizers.name}</h2><p className="prose">{event.organizers.description}</p></section>
      )}

      <p><Link href="/help">Questions about booking or refunds?</Link> · <Link href="/safety">Staying safe at events</Link></p>
      {fromHost.length > 0 && <section aria-labelledby="more"><h2 id="more">More from {event.organizers?.name}</h2><EventGrid events={fromHost} heading="h3" /></section>}
      {alsoLike.length > 0 && <section aria-labelledby="like"><h2 id="like">You may also like</h2><EventGrid events={alsoLike} heading="h3" /></section>}
    </main>
  );
}
