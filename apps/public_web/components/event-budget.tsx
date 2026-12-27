"use client";
import { useState } from "react";
import { eventResult } from "@/lib/discover";
import { formatPaise } from "@/lib/events";

const FIELDS = [["fixed", "Venue, sound, artists, staff", "60000"], ["perGuest", "Food and gifts per guest", "150"], ["income", "Sponsors and stalls", "0"], ["ticket", "What you keep per ticket", "459"], ["guests", "Guests who pay", "100"]] as const;

export function EventBudget() {
  const [v, setV] = useState<Record<string, string>>(Object.fromEntries(FIELDS.map(([id, , start]) => [id, start])));
  const n = (id: string) => Math.max(0, Math.min(1e9, Number(v[id]) || 0));
  const r = eventResult({ fixed: Math.round(n("fixed") * 100), perGuest: Math.round(n("perGuest") * 100), income: Math.round(n("income") * 100), ticket: Math.round(n("ticket") * 100), guests: Math.floor(n("guests")) });
  return (
    <div className="notice">
      <div className="fields">
        {FIELDS.map(([id, label]) => <label key={id}>{label}{id === "guests" ? "" : ", in rupees"}<input type="number" inputMode="decimal" min={0} step="any" value={v[id]} onChange={(e) => setV({ ...v, [id]: e.target.value })} /></label>)}
      </div>
      <dl className="sums" aria-live="polite">
        <div className="total"><dt>{r.profit < 0 ? "You lose" : "You keep"}</dt><dd>{r.profit === 0 ? "₹0" : formatPaise(Math.abs(r.profit))}</dd></div>
        <div><dt>Tickets that cover your costs</dt><dd>{r.breakEven === null ? "No number of tickets does" : r.breakEven.toLocaleString("en-IN")}</dd></div>
      </dl>
      <p className="muted">Leaves out taxes. Work out what you keep per ticket on the <a href="/organizers#earn">organizer page</a>.</p>
    </div>
  );
}
