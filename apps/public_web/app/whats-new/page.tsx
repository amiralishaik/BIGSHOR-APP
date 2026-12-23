import type { Metadata } from "next";
import { content } from "@/lib/content";

export const metadata: Metadata = { title: "What's new", description: "What changed in each version of the BIGSHOR app.", alternates: { canonical: "/whats-new" } };

export default function WhatsNew() {
  return (
    <main className="reading">
      <h1>What&apos;s new</h1>
      {[...new Set(content.whatsNew.map((w) => w.version))].map((v) => (
        <section key={v} aria-labelledby={`v${v}`}>
          <h2 id={`v${v}`}>Version {v}</h2>
          <dl className="facts">{content.whatsNew.filter((w) => w.version === v).map((w) => <div key={w.title}><dt>{w.title}</dt><dd>{w.body}</dd></div>)}</dl>
        </section>
      ))}
    </main>
  );
}
