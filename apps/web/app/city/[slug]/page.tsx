import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { EventGrid } from "@/components/event-grid";
import { cityGuide, content } from "@/lib/content";
import { upcomingEvents } from "@/lib/queries";

export const revalidate = 300;
export const dynamicParams = false;
export const generateStaticParams = () => content.cityGuides.map(({ slug }) => ({ slug }));

type Props = { params: Promise<{ slug: string }> };

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const c = cityGuide((await params).slug);
  return c ? { title: `Events in ${c.name}`, description: `What's on in ${c.name}, how to get around and what to wear.`, alternates: { canonical: `/city/${c.slug}` } } : {};
}

export default async function City({ params }: Props) {
  const c = cityGuide((await params).slug);
  if (!c) notFound();
  const { events, more } = await upcomingEvents({ city: c.name });
  return (
    <main>
      <h1>Events in {c.name}</h1>
      {events.length ? <EventGrid events={events} /> : <p className="notice">Nothing on sale in {c.name} yet. <Link href="/?online=1">See online events</Link></p>}
      {more && <p><Link className="quiet" href={`/?city=${encodeURIComponent(c.name)}&page=2`}>More in {c.name}</Link></p>}
      <h2>Going out in {c.name}</h2>
      <dl className="facts"><div><dt>Getting around</dt><dd>{c.gettingAround}</dd></div><div><dt>Weather</dt><dd>{c.weather}</dd></div></dl>
      <h2>Other cities</h2>
      <nav className="chips wrap" aria-label="Other cities">{content.cityGuides.filter((o) => o.slug !== c.slug).map((o) => <Link key={o.slug} href={`/city/${o.slug}`}>{o.name}</Link>)}</nav>
    </main>
  );
}
