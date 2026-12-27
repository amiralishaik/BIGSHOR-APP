import type { Metadata } from "next";
import Link from "next/link";
import { content } from "@/lib/content";

export const metadata: Metadata = { title: "Cities", description: "What's on, how to get around and what to wear, city by city.", alternates: { canonical: "/city" } };

export default function Cities() {
  const cities = [...content.cityGuides].sort((a, b) => a.name.localeCompare(b.name));
  return (
    <main>
      <h1>Cities</h1>
      <p className="lead">{cities.length} city guides, with the events on sale in each.</p>
      <ul className="grid small">{cities.map((c) => <li key={c.slug}><Link className="card" href={`/city/${c.slug}`}><div className="body"><h2>{c.name}</h2><p className="muted">{c.gettingAround}</p></div></Link></li>)}</ul>
    </main>
  );
}
