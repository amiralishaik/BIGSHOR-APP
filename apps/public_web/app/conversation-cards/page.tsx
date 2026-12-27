import type { Metadata } from "next";
import { PrintButton } from "@/components/print-button";
import { content } from "@/lib/content";

export const metadata: Metadata = { title: "Conversation cards", description: "Questions that start a good conversation with people you just met.", alternates: { canonical: "/conversation-cards" } };

export default function Cards() {
  return (
    <main>
      <h1>Conversation cards</h1>
      <p className="lead">Pick one, ask it, and listen. Print them for a meetup table.</p>
      <p className="no-print"><PrintButton>Print the cards</PrintButton></p>
      {Object.entries(content.conversationCards).map(([kind, cards]) => (
        <section key={kind} aria-label={kind}><h2>{kind}</h2><ul className="deck">{cards.map((c) => <li key={c}>{c}</li>)}</ul></section>
      ))}
    </main>
  );
}
