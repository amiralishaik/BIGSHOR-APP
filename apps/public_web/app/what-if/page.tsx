import type { Metadata } from "next";
import { content } from "@/lib/content";

export const metadata: Metadata = { title: "If something goes wrong", description: "What to do if you lose your phone, your friends or your way at an event.", alternates: { canonical: "/what-if" } };

export default function WhatIf() {
  return (
    <main className="reading">
      <h1>If something goes wrong</h1>
      <p className="notice">In danger, call <a href="tel:112">112</a> first. It works on every phone in India.</p>
      <nav className="chips wrap no-print" aria-label="On this page">{content.whatIf.map((w) => <a key={w.id} href={`#${w.id}`}>{w.title}</a>)}</nav>
      {content.whatIf.map((w) => (
        <section key={w.id} id={w.id} aria-labelledby={`t-${w.id}`}><h2 id={`t-${w.id}`}>{w.title}</h2><ol>{w.steps.map((s) => <li key={s}>{s}</li>)}</ol></section>
      ))}
    </main>
  );
}
