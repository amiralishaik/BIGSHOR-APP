import Link from "next/link";
import { fewLeft, soon } from "@/lib/discover";
import { formatDate, priceLabel } from "@/lib/events";
import type { EventCard } from "@/lib/supabase";

export function EventGrid({ events, past = false, heading = "h2" }: { events: EventCard[]; past?: boolean; heading?: "h2" | "h3" }) {
  const Title = heading;
  return (
    <ul className="grid">
      {events.map((e) => {
        const near = past ? null : soon(e.starts_at, e.ends_at);
        const few = past ? null : fewLeft(e.ticket_tiers);
        return (
          <li key={e.id}>
            <Link href={`/e/${e.id}`} className="card">
              {e.cover_url ? <img src={e.cover_url} alt="" loading="lazy" decoding="async" width={640} height={360} /> : <div className="cover" aria-hidden="true">{e.title.slice(0, 1)}</div>}
              <div className="body">
                <Title>{e.title}</Title>
                <div className="muted">{near && <span className="tag">{near}</span>}<time dateTime={e.starts_at}>{formatDate(e.starts_at)}</time></div>
                <div className="muted">{e.mode === "online" ? "Online" : [e.venues?.name, e.city].filter(Boolean).join(", ")}{e.mode === "hybrid" && " and online"}</div>
                <div className="price">{past ? "Ended" : priceLabel(e.ticket_tiers)}{few && <span className="few">{few}</span>}</div>
              </div>
            </Link>
          </li>
        );
      })}
    </ul>
  );
}
