"use client";
import { useState } from "react";
import { clockAt } from "@/lib/discover";

type Sheet = { id: string; name: string; minutes: number[]; steps: string[] };

export function RunSheets({ sheets }: { sheets: Sheet[] }) {
  const [id, setId] = useState(sheets[0].id);
  const [start, setStart] = useState("19:00");
  const sheet = sheets.find((s) => s.id === id)!;
  return (
    <div className="notice">
      <div className="fields">
        <label>Kind of event<select value={id} onChange={(e) => setId(e.target.value)}>{sheets.map((s) => <option key={s.id} value={s.id}>{s.name}</option>)}</select></label>
        <label>It starts at<input type="time" value={start} onChange={(e) => setStart(e.target.value)} /></label>
      </div>
      <ol className="tiers">{sheet.steps.map((s, i) => <li key={s}><span>{s}</span><strong className="nowrap">{clockAt(start, sheet.minutes[i])}</strong></li>)}</ol>
    </div>
  );
}
