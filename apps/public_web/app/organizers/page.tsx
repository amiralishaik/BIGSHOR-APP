import type { Metadata } from "next";
import Link from "next/link";
import { Answer } from "@/components/answer";
import { PayoutCalculator } from "@/components/payout-calculator";
import { PrintButton } from "@/components/print-button";
import { content } from "@/lib/content";

export const metadata: Metadata = { title: "Host events", description: "What it costs to sell tickets on BIGSHOR, how to plan an event, and guides for organizers.", alternates: { canonical: "/organizers" } };

const when = (d: number) => (d > 1 ? `${d} days before` : d === 1 ? "The day before" : d === 0 ? "On the day" : `${-d} ${d === -1 ? "day" : "days"} after`);

export default function Organizers() {
  return (
    <main className="reading">
      <h1>Host events on BIGSHOR</h1>
      <p className="lead">Make an organizer page in the app, add your event and its tickets, and send it for review. Free events cost you nothing.</p>
      <p className="book no-print"><a className="button" href="bigshor://app/host">Open Host events in the app</a><span className="muted">If nothing opens, install BIGSHOR on this phone first.</span></p>
      <nav className="chips no-print" aria-label="On this page"><a href="#earn">What you earn</a><a href="#guides">Guides</a><a href="#checklist">Checklist</a><a href="#questions">Questions</a></nav>
      <h2 id="earn">What you earn</h2>
      <PayoutCalculator />
      <h2 id="guides">Guides</h2>
      {content.organizerGuides.map((g) => <details key={g.id}><summary>{g.title}</summary><Answer lines={g.body} /></details>)}
      <h2 id="checklist">Planning checklist</h2>
      <p className="no-print"><PrintButton>Print the checklist</PrintButton></p>
      <ul className="tiers">{content.checklist.map((c) => <li key={c.id}><span>{c.task}</span><span className="nowrap muted">{when(c.daysBefore)}</span></li>)}</ul>
      <p><Link href="/plan">Run sheets, a budget, room sizes, letters and more</Link></p>
      <h2 id="questions">Questions</h2>
      <ul className="links">{content.help.filter((a) => a.topic === "host").map((a) => <li key={a.id}><Link href={`/help/${a.id}`}>{a.question}</Link></li>)}</ul>
    </main>
  );
}
