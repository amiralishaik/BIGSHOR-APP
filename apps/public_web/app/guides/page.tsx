import type { Metadata } from "next";
import Link from "next/link";
import { content } from "@/lib/content";

export const metadata: Metadata = { title: "Guides to going out", description: "Going alone, getting home, sitting up front and talking to people: short guides to nights and days out.", alternates: { canonical: "/guides" } };

export default function Guides() {
  return (
    <main className="reading">
      <h1>Guides to going out</h1>
      <ul className="links">{content.guides.map((g) => <li key={g.id}><Link href={`/guides/${g.id}`}>{g.title}</Link></li>)}</ul>
      <h2>Before you go</h2>
      <ul className="links">
        <li><Link href="/packing">Packing lists</Link><span className="muted">For {content.packingLists.length} kinds of event</span></li>
        <li><Link href="/what-if">If something goes wrong</Link><span className="muted">Lost phone, missed train, bad weather</span></li>
        <li><Link href="/conversation-cards">Conversation cards</Link><span className="muted">Things to ask people you just met</span></li>
        <li><Link href="/safety">Staying safe</Link></li>
      </ul>
    </main>
  );
}
