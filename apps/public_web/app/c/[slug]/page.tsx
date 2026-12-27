import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { EventGrid } from "@/components/event-grid";
import { categoryGuide, content, etiquette, packingList } from "@/lib/content";
import { upcomingEvents } from "@/lib/queries";

export const revalidate = 300;
export const dynamicParams = false;
export const generateStaticParams = () => content.categoryGuides.map(({ slug }) => ({ slug }));

type Props = { params: Promise<{ slug: string }> };

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const g = categoryGuide((await params).slug);
  return g ? { title: g.name, description: g.line, alternates: { canonical: `/c/${g.slug}` } } : {};
}

export default async function CategoryPage({ params }: Props) {
  const g = categoryGuide((await params).slug);
  if (!g) notFound();
  const { events, more } = await upcomingEvents({ category: g.slug });
  return (
    <main>
      <h1>{g.name}</h1>
      <p className="lead">{g.line}</p>
      {events.length ? <EventGrid events={events} /> : <p className="notice">Nothing on sale yet. <Link href="/">See all events</Link></p>}
      {more && <p><Link className="quiet" href={`/?category=${g.slug}&page=2`}>More</Link></p>}
      <h2>First time?</h2>
      <dl className="facts">
        <div><dt>What to expect</dt><dd>{g.expect}</dd></div>
        <div><dt>What to bring</dt><dd><ul>{g.bring.map((b) => <li key={b}>{b}</li>)}</ul></dd></div>
        <div><dt>A tip</dt><dd>{g.firstTime}</dd></div>
        {etiquette(g.slug) && <div><dt>Good manners</dt><dd>{etiquette(g.slug)}</dd></div>}
      </dl>
      {packingList(g.slug) && <p><Link href={`/packing/${g.slug}`}>Packing list</Link></p>}
      <h2>More things to do</h2>
      <nav className="chips wrap" aria-label="Other categories">{content.categoryGuides.filter((o) => o.slug !== g.slug).map((o) => <Link key={o.slug} href={`/c/${o.slug}`}>{o.name}</Link>)}</nav>
    </main>
  );
}
