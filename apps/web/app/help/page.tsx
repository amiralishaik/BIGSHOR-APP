import type { Metadata } from "next";
import Link from "next/link";
import { content, topicName } from "@/lib/content";
import { searchHelp } from "@/lib/discover";

export const metadata: Metadata = { title: "Help", description: "Answers about booking, tickets, refunds, meeting people and hosting events on BIGSHOR.", alternates: { canonical: "/help" } };

export default async function Help({ searchParams }: { searchParams: Promise<{ q?: string | string[] }> }) {
  const raw = (await searchParams).q;
  const q = (Array.isArray(raw) ? raw[0] : raw)?.trim().slice(0, 80) ?? "";
  const found = searchHelp(content.help, q);
  return (
    <main className="reading">
      <h1>Help</h1>
      <form className="search" role="search" action="/help">
        <label htmlFor="q" className="sr-only">Search help</label>
        <input id="q" name="q" type="search" placeholder="Refund, QR code, password" maxLength={80} defaultValue={q} />
        <button className="button">Search</button>
      </form>
      {q && (
        <section aria-labelledby="found">
          <h2 id="found">{found.length ? `${found.length} ${found.length === 1 ? "answer" : "answers"} for “${q}”` : `Nothing for “${q}”`}</h2>
          {found.length ? <ul className="links">{found.map((a) => <li key={a.id}><Link href={`/help/${a.id}`}>{a.question}</Link><span className="muted">{topicName(a.topic)}</span></li>)}</ul>
            : <p>Try one word, such as “refund”, or pick a topic below.</p>}
        </section>
      )}
      {content.helpTopics.map((t) => (
        <section key={t.id} id={t.id} aria-labelledby={`t-${t.id}`}>
          <h2 id={`t-${t.id}`}>{t.name}</h2>
          <ul className="links">{content.help.filter((a) => a.topic === t.id).map((a) => <li key={a.id}><Link href={`/help/${a.id}`}>{a.question}</Link></li>)}</ul>
        </section>
      ))}
    </main>
  );
}
