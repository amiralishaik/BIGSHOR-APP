import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Answer } from "@/components/answer";
import { article, content, topicName } from "@/lib/content";
import { safeJson } from "@/lib/events";

type Props = { params: Promise<{ id: string }> };

export const dynamicParams = false;
export const generateStaticParams = () => content.help.map(({ id }) => ({ id }));

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const a = article((await params).id);
  return a ? { title: a.question, description: a.answer[0].replace(/^- /, "").slice(0, 160), alternates: { canonical: `/help/${a.id}` } } : {};
}

export default async function HelpArticle({ params }: Props) {
  const a = article((await params).id);
  if (!a) notFound();
  const text = a.answer.map((l) => l.replace(/^- /, "")).join(" ");
  const faq = { "@context": "https://schema.org", "@type": "FAQPage", mainEntity: [{ "@type": "Question", name: a.question, acceptedAnswer: { "@type": "Answer", text } }] };
  const related = content.help.filter((o) => o.topic === a.topic && o.id !== a.id).slice(0, 6);
  return (
    <main className="reading">
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: safeJson(faq) }} />
      <nav aria-label="Breadcrumb" className="crumbs"><Link href="/help">Help</Link> <span aria-hidden="true">/</span> <Link href={`/help#${a.topic}`}>{topicName(a.topic)}</Link></nav>
      <h1>{a.question}</h1>
      <Answer lines={a.answer} />
      {related.length > 0 && <><h2>Related</h2><ul className="links">{related.map((r) => <li key={r.id}><Link href={`/help/${r.id}`}>{r.question}</Link></li>)}</ul></>}
    </main>
  );
}
