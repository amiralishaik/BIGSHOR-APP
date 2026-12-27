import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Answer } from "@/components/answer";
import { content, guide } from "@/lib/content";

type Props = { params: Promise<{ id: string }> };

export const dynamicParams = false;
export const generateStaticParams = () => content.guides.map(({ id }) => ({ id }));

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const g = guide((await params).id);
  return g ? { title: g.title, description: g.body[0].replace(/^- /, "").slice(0, 160), alternates: { canonical: `/guides/${g.id}` } } : {};
}

export default async function Guide({ params }: Props) {
  const g = guide((await params).id);
  if (!g) notFound();
  const at = content.guides.indexOf(g);
  const next = content.guides[(at + 1) % content.guides.length];
  return (
    <main className="reading">
      <nav aria-label="Breadcrumb" className="crumbs"><Link href="/guides">Guides</Link></nav>
      <h1>{g.title}</h1>
      <Answer lines={g.body} />
      <p>Next: <Link href={`/guides/${next.id}`}>{next.title}</Link></p>
    </main>
  );
}
