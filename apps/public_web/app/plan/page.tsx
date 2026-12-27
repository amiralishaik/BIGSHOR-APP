import type { Metadata } from "next";
import Link from "next/link";
import { CopyButton } from "@/components/copy-button";
import { EventBudget } from "@/components/event-budget";
import { RoomSize } from "@/components/room-size";
import { RunSheets } from "@/components/run-sheets";
import { content } from "@/lib/content";

export const metadata: Metadata = { title: "Plan an event", description: "Run sheets, a budget, room sizes, safety checks, team roles and letters for people who host events.", alternates: { canonical: "/plan" } };

export default function Plan() {
  return (
    <main className="reading">
      <h1>Plan an event</h1>
      <p className="lead">Free tools for hosts. The same ones are in the app, where they remember your answers.</p>
      <nav className="chips wrap no-print" aria-label="On this page">
        <a href="#run-sheet">Run sheet</a><a href="#budget">Budget</a><a href="#room">Room size</a><a href="#checks">Safety and access</a><a href="#roles">Who does what</a><a href="#letters">Letters</a><a href="#ask">Questions guests ask</a>
      </nav>
      <h2 id="run-sheet">Run sheet</h2>
      <RunSheets sheets={content.runSheets} />
      <h2 id="budget">Budget</h2>
      <EventBudget />
      <h2 id="room">Room size</h2>
      <RoomSize layouts={content.roomLayouts} />
      <h2 id="checks">Safety, access and welcome</h2>
      {Object.entries(content.hostChecks).map(([group, lines]) => (
        <details key={group}><summary>{group}, {lines.length} checks</summary><ul className="boxes">{lines.map((l) => <li key={l}><label className="check"><input type="checkbox" /> {l}</label></li>)}</ul></details>
      ))}
      <h2 id="roles">Who does what</h2>
      {content.teamRoles.map((r) => <details key={r.id}><summary>{r.name}</summary><ul>{r.duties.map((d) => <li key={d}>{d}</li>)}</ul></details>)}
      <h2 id="letters">Letters and messages</h2>
      <p>Copy one, then fill in the parts in [brackets].</p>
      {content.letters.map((l) => <details key={l.id}><summary>{l.name}</summary><p className="prose">{l.body}</p><p><CopyButton text={l.body}>Copy the letter</CopyButton></p></details>)}
      <h2 id="ask">Questions guests ask</h2>
      <p>Answer these on your event page before anyone has to ask.</p>
      {content.faqIdeas.map((f) => <details key={f.question}><summary>{f.question}</summary><p>{f.answer}</p></details>)}
      <p><Link href="/organizers">What you earn, guides and the checklist</Link></p>
    </main>
  );
}
