import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { EVENT_COLUMNS, formatDate, formatPaise, supabase, type EventRow } from "@/lib/supabase";

export const revalidate = 60;

type Props = { params: Promise<{ id: string }> };

async function load(id: string): Promise<EventRow | null> {
  if (!supabase || !/^[0-9a-f-]{36}$/i.test(id)) return null;
  const { data } = await supabase.from("events").select(EVENT_COLUMNS).eq("id", id).maybeSingle<EventRow>();
  return data;
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const event = await load((await params).id);
  if (!event) return { title: "Event not found" };
  return {
    title: event.title,
    description: event.summary ?? undefined,
    openGraph: { title: event.title, description: event.summary ?? undefined, images: event.cover_url ? [event.cover_url] : [] },
  };
}

export default async function EventPage({ params }: Props) {
  const { id } = await params;
  const event = await load(id);
  if (!event) notFound();
  const place = event.mode === "online" ? "Online event" : [event.venues?.name, event.venues?.address].filter(Boolean).join(", ");
  return (
    <main>
      {event.status === "cancelled" && <p className="notice">This event was cancelled. Everyone who booked gets a full refund automatically.</p>}
      {event.cover_url && <img src={event.cover_url} alt="" style={{ width: "100%", borderRadius: "var(--bs-radius-card)" }} />}
      <h1>{event.title}</h1>
      <p className="muted">
        {formatDate(event.starts_at)} · {place}
        {event.organizers && <> · Hosted by {event.organizers.name}</>}
      </p>
      {event.summary && <p>{event.summary}</p>}
      {event.description && <p style={{ whiteSpace: "pre-line" }}>{event.description}</p>}
      <h2>Tickets</h2>
      <ul className="tiers">
        {event.ticket_tiers.map((t) => (
          <li key={t.id}>
            <span>{t.name}</span>
            <span>{t.sold >= t.quantity ? "Sold out" : formatPaise(t.price_paise)}</span>
          </li>
        ))}
      </ul>
      {event.status === "published" && (
        <p>
          {/* Opens the app on phones that have it (Universal Links / App Links on /e/...); otherwise the store page. */}
          <a className="button" href={`https://bigshor.com/e/${event.id}`}>Book in the BIGSHOR app</a>
        </p>
      )}
    </main>
  );
}
