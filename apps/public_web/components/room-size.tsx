"use client";
import { useState } from "react";
import { roomCapacity } from "@/lib/discover";

export function RoomSize({ layouts }: { layouts: { id: string; name: string; metres: number }[] }) {
  const [length, setLength] = useState("12");
  const [width, setWidth] = useState("8");
  const [free, setFree] = useState("80");
  return (
    <div className="notice">
      <div className="fields">
        <label>Length in metres<input type="number" inputMode="decimal" min={0} max={500} step="any" value={length} onChange={(e) => setLength(e.target.value)} /></label>
        <label>Width in metres<input type="number" inputMode="decimal" min={0} max={500} step="any" value={width} onChange={(e) => setWidth(e.target.value)} /></label>
        <label>Floor free for guests, %<input type="number" inputMode="numeric" min={10} max={100} value={free} onChange={(e) => setFree(e.target.value)} /></label>
      </div>
      <dl className="sums" aria-live="polite">
        {layouts.map((l) => <div key={l.id}><dt>{l.name}</dt><dd>{roomCapacity(Number(length), Number(width), l.metres, Number(free) / 100).toLocaleString("en-IN")}</dd></div>)}
      </dl>
      <p className="muted">A first guess only. The venue&apos;s licence and exits decide, and the number may be lower.</p>
    </div>
  );
}
