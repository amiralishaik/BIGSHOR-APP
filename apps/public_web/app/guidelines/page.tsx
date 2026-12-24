import type { Metadata } from "next";
import Link from "next/link";
import { content } from "@/lib/content";

export const metadata: Metadata = { title: "Community guidelines", description: "The rules that keep BIGSHOR a good place to meet people.", alternates: { canonical: "/guidelines" } };

export default function Guidelines() {
  return (
    <main className="reading">
      <h1>Community guidelines</h1>
      <p className="lead">BIGSHOR works because people feel fine about meeting each other. These rules apply everywhere: profiles, chats, feeds, reviews and at events.</p>
      <ol className="rules">{content.guidelines.map((g) => <li key={g.id} id={g.id}><h2>{g.title}</h2><p>{g.body}</p></li>)}</ol>
      <p>Seen something that breaks a rule? Open it in the app and choose Report. <Link href="/safety">Read how to stay safe</Link>.</p>
    </main>
  );
}
