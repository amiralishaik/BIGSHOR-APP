import type { Metadata } from "next";
import Link from "next/link";
import { EventGrid } from "@/components/event-grid";
import { pastEvents } from "@/lib/queries";

export const revalidate = 3600;
export const metadata: Metadata = { title: "Past events", description: "Events that already happened on BIGSHOR.", alternates: { canonical: "/past" } };

export default async function Past() {
  const events = await pastEvents();
  return (
    <main>
      <h1>Past events</h1>
      {events.length ? <EventGrid events={events} past /> : <p className="notice">Nothing here yet.</p>}
      <p><Link href="/">See what&apos;s coming up</Link></p>
    </main>
  );
}
