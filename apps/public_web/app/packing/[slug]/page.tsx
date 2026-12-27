import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { PrintButton } from "@/components/print-button";
import { categoryGuide, content, etiquette, packingList } from "@/lib/content";

type Props = { params: Promise<{ slug: string }> };

export const dynamicParams = false;
export const generateStaticParams = () => content.packingLists.map(({ slug }) => ({ slug }));

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const p = packingList((await params).slug);
  return p ? { title: `What to pack: ${p.name}`, description: `${p.items.slice(0, 5).join(", ")} and more.`, alternates: { canonical: `/packing/${p.slug}` } } : {};
}

export default async function PackingList({ params }: Props) {
  const p = packingList((await params).slug);
  if (!p) notFound();
  const manners = etiquette(p.slug);
  return (
    <main className="reading">
      <nav aria-label="Breadcrumb" className="crumbs"><Link href="/packing">Packing lists</Link></nav>
      <h1>What to pack: {p.name}</h1>
      <ul className="boxes">{p.items.map((i) => <li key={i}><label className="check"><input type="checkbox" /> {i}</label></li>)}</ul>
      <p className="no-print"><PrintButton>Print this list</PrintButton></p>
      {manners && <><h2>Good manners</h2><p>{manners}</p></>}
      {categoryGuide(p.slug) && <p><Link href={`/c/${p.slug}`}>What to expect, and what&apos;s on</Link></p>}
    </main>
  );
}
