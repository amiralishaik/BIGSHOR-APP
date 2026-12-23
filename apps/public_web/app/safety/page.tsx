import type { Metadata } from "next";
import { content } from "@/lib/content";

export const metadata: Metadata = { title: "Staying safe", description: "Safety tips for going to events and meeting people, and helplines in India.", alternates: { canonical: "/safety" } };

export default function Safety() {
  return (
    <main className="reading">
      <h1>Staying safe</h1>
      <h2>In danger now? Call</h2>
      <ul className="tiers">{content.helplines.map((h) => <li key={h.number}><span>{h.name}</span><a className="button" href={`tel:${h.number}`} aria-label={`Call ${h.name} on ${h.number}`}>{h.number}</a></li>)}</ul>
      {([["before", "Before you go"], ["during", "At the event"], ["after", "Afterwards"]] as const).map(([when, title]) => (
        <section key={when} aria-labelledby={when}>
          <h2 id={when}>{title}</h2>
          <dl className="facts">{content.safetyTips.filter((t) => t.when === when).map((t) => <div key={t.title}><dt>{t.title}</dt><dd>{t.body}</dd></div>)}</dl>
        </section>
      ))}
    </main>
  );
}
