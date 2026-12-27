"use client";
import { useState } from "react";

export function CopyButton({ text, children }: { text: string; children: string }) {
  const [done, setDone] = useState(false);
  return (
    <button className="quiet" onClick={() => navigator.clipboard.writeText(text).then(() => { setDone(true); setTimeout(() => setDone(false), 2000); }, () => {})}>
      <span aria-live="polite">{done ? "Copied" : children}</span>
    </button>
  );
}
