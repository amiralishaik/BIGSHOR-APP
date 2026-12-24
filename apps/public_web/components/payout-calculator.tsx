"use client";
import { useState } from "react";
import { payout } from "@/lib/discover";
import { formatPaise } from "@/lib/events";

export function PayoutCalculator() {
  const [price, setPrice] = useState("499");
  const [tickets, setTickets] = useState("100");
  const paise = Math.round(Number(price) * 100), count = Math.floor(Number(tickets));
  const ok = price !== "" && tickets !== "" && paise >= 0 && count >= 0 && paise <= 10_000_000 && count <= 1_000_000;
  const p = ok ? payout(paise, count) : null;
  const money = (n: number) => (n === 0 ? "₹0" : formatPaise(n));
  return (
    <div className="notice">
      <div className="fields">
        <label>Ticket price in rupees<input type="number" inputMode="decimal" min={0} max={100000} step="any" value={price} onChange={(e) => setPrice(e.target.value)} /></label>
        <label>Tickets sold<input type="number" inputMode="numeric" min={0} max={1000000} value={tickets} onChange={(e) => setTickets(e.target.value)} /></label>
      </div>
      <div aria-live="polite">
        {p ? (
          <dl className="sums">
            <div><dt>Ticket sales</dt><dd>{money(p.gross)}</dd></div>
            <div><dt>BIGSHOR fee (8%)</dt><dd>−{money(p.commission)}</dd></div>
            <div><dt>Tax deducted at source (0.1%)</dt><dd>−{money(p.tds)}</dd></div>
            <div className="total"><dt>You receive</dt><dd>{money(p.net)}</dd></div>
            <div><dt>Each buyer pays, with the booking fee</dt><dd>{money(p.buyerPays)}</dd></div>
          </dl>
        ) : <p>Enter a price and a number of tickets.</p>}
      </div>
      <p className="muted">An estimate. Refunds and promo codes lower it, and fees or taxes can change.</p>
    </div>
  );
}
