import Link from "next/link";
import { EVENT_COLUMNS, formatDate, formatPaise, fromPrice, supabase, type EventRow } from "@/lib/supabase";

export const revalidate = 60;

async function upcoming(): Promise<EventRow[]> {
  if (!supabase) return [];
  const { data } = await supabase
    .from("events")
    .select(EVENT_COLUMNS)
    .eq("status", "published")
    .gt("ends_at", new Date().toISOString())
    .order("starts_at")
    .limit(24)
    .returns<EventRow[]>();
  return data ?? [];
}

export default async function Home() {
  const events = await upcoming();
  return (
    <main>
      <h1>Happening soon</h1>
      {!supabase && <p className="notice">Set NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_ANON_KEY to load events.</p>}
      {supabase && events.length === 0 && <p className="muted">No upcoming events yet. New events are added every week.</p>}
      <div className="grid">
        {events.map((e) => {
          const price = fromPrice(e.ticket_tiers);
          return (
            <Link key={e.id} href={`/e/${e.id}`} className="card">
              {e.cover_url && <img src={e.cover_url} alt="" />}
              <div className="body">
                <h3>{e.title}</h3>
                <div className="muted">{formatDate(e.starts_at)}</div>
                <div className="muted">{e.mode === "online" ? "Online" : e.venues?.name ?? e.city}</div>
                <div>{price === null ? "Sold out" : `From ${formatPaise(price)}`}</div>
              </div>
            </Link>
          );
        })}
      </div>
    </main>
  );
}
