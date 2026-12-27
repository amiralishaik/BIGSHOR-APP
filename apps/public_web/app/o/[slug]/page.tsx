import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { EventGrid } from "@/components/event-grid";
import { organizerEvents, organizerPage } from "@/lib/queries";

export const revalidate = 300;

type Props = { params: Promise<{ slug: string }> };

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const o = await organizerPage((await params).slug);
  if (!o) return { title: "Organizer not found", robots: { index: false } };
  return { title: o.name, description: o.description?.slice(0, 160) ?? `Events by ${o.name} on BIGSHOR.`, alternates: { canonical: `/o/${o.slug}` } };
}

export default async function Organizer({ params }: Props) {
  const o = await organizerPage((await params).slug);
  if (!o) notFound();
  const { next, past } = await organizerEvents(o.id);
  const year = new Intl.DateTimeFormat("en-IN", { year: "numeric", timeZone: "Asia/Kolkata" }).format(new Date(o.since));
  return (
    <main>
      <h1>{o.name}</h1>
      <p className="muted">
        {o.verified && <span className="tag">Verified</span>}
        {[`On BIGSHOR since ${year}`, o.events_held > 0 && `${o.events_held} ${o.events_held === 1 ? "event" : "events"} held`, o.followers > 0 && `${o.followers.toLocaleString("en-IN")} ${o.followers === 1 ? "follower" : "followers"}`,
          o.rating && `${o.rating} out of 5 from ${o.reviews} ${o.reviews === 1 ? "review" : "reviews"}`].filter(Boolean).join(" · ")}
      </p>
      {o.description && <p className="prose">{o.description}</p>}
      <p className="book"><a className="button" href={`bigshor://app/o/${o.slug}`}>Follow in the BIGSHOR app</a><span className="muted">Followers hear about new events first.</span></p>
      <h2>Coming up</h2>
      {next.length ? <EventGrid events={next} heading="h3" /> : <p>Nothing on sale right now.</p>}
      {past.length > 0 && <><h2>Before</h2><EventGrid events={past} past heading="h3" /></>}
    </main>
  );
}
