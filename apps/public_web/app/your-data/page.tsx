import type { Metadata } from "next";
import { content } from "@/lib/content";

export const metadata: Metadata = { title: "Your information", description: "What BIGSHOR keeps about you, who can see it and how to delete it.", alternates: { canonical: "/your-data" } };

export default function YourData() {
  return (
    <main className="reading">
      <h1>Your information</h1>
      <p className="lead">A plain summary of what the app does. The privacy policy is the legal text.</p>
      <dl className="facts">{content.yourData.map((d) => <div key={d.title}><dt>{d.title}</dt><dd>{d.body}</dd></div>)}</dl>
      <p><a href="https://bigshor.com/privacy">Privacy policy</a></p>
    </main>
  );
}
