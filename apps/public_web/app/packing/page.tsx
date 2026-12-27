import type { Metadata } from "next";
import Link from "next/link";
import { content } from "@/lib/content";

export const metadata: Metadata = { title: "Packing lists", description: "What to take to a concert, a trek, a workshop and more. Print it or tick it off in the app.", alternates: { canonical: "/packing" } };

export default function Packing() {
  return (
    <main className="reading">
      <h1>Packing lists</h1>
      <p className="lead">What to take, by the kind of event.</p>
      <ul className="links">{content.packingLists.map((p) => <li key={p.slug}><Link href={`/packing/${p.slug}`}>{p.name}</Link><span className="muted">{p.items.length} things</span></li>)}</ul>
    </main>
  );
}
