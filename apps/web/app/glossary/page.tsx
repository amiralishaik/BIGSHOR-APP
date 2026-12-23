import type { Metadata } from "next";
import { content } from "@/lib/content";

export const metadata: Metadata = { title: "Words we use", description: "What the words in BIGSHOR mean, from attendee list to waitlist.", alternates: { canonical: "/glossary" } };

export default function Glossary() {
  return (
    <main className="reading">
      <h1>Words we use</h1>
      <dl className="facts">{content.glossary.map((g) => <div key={g.term}><dt>{g.term}</dt><dd>{g.meaning}</dd></div>)}</dl>
    </main>
  );
}
