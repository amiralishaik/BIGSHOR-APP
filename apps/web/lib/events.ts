import type { Tier } from "./supabase";

// Pure helpers: no network, no environment. Tested in events.test.ts.

export function formatPaise(paise: number): string {
  if (paise === 0) return "Free";
  return new Intl.NumberFormat("en-IN", {
    style: "currency",
    currency: "INR",
    minimumFractionDigits: paise % 100 === 0 ? 0 : 2,
    maximumFractionDigits: paise % 100 === 0 ? 0 : 2,
  }).format(paise / 100);
}

const IST = "Asia/Kolkata";

export function formatDate(iso: string): string {
  return new Intl.DateTimeFormat("en-IN", {
    weekday: "short", day: "numeric", month: "short", hour: "numeric", minute: "2-digit", timeZone: IST,
  }).format(new Date(iso));
}

export function formatTime(iso: string): string {
  return new Intl.DateTimeFormat("en-IN", { hour: "numeric", minute: "2-digit", timeZone: IST }).format(new Date(iso));
}

function dayOf(iso: string): string {
  return new Intl.DateTimeFormat("en-CA", { timeZone: IST }).format(new Date(iso));
}

/** "Sat, 9 Jan, 6:00 pm to 9:00 pm IST", with the second date only when the event ends on another day. */
export function formatRange(start: string, end: string): string {
  return `${formatDate(start)} to ${dayOf(start) === dayOf(end) ? formatTime(end) : formatDate(end)} IST`;
}

type Sale = Pick<Tier, "quantity" | "sold" | "sales_start" | "sales_end">;
export type SaleState = "on_sale" | "sold_out" | "not_started" | "closed";

export function saleState(t: Sale, now = Date.now()): SaleState {
  if (t.sales_end && Date.parse(t.sales_end) <= now) return "closed";
  if (t.sold >= t.quantity) return "sold_out";
  if (t.sales_start && Date.parse(t.sales_start) > now) return "not_started";
  return "on_sale";
}

export function sortTiers<T extends { sort: number; price_paise: number }>(tiers: T[]): T[] {
  return [...tiers].sort((a, b) => a.sort - b.sort || a.price_paise - b.price_paise);
}

/** One line for a card: the lowest price on sale, or why nothing can be bought. */
export function priceLabel(tiers: (Sale & { price_paise: number })[], now = Date.now()): string {
  const prices = tiers.filter((t) => saleState(t, now) === "on_sale").map((t) => t.price_paise);
  if (prices.length) {
    const low = Math.min(...prices);
    return prices.some((p) => p !== low) ? `From ${formatPaise(low)}` : formatPaise(low);
  }
  const states = tiers.map((t) => saleState(t, now));
  if (states.includes("not_started")) return "Coming soon";
  if (states.includes("sold_out")) return "Sold out";
  return tiers.length ? "Sales closed" : "Tickets soon";
}

export function tierLabel(t: Tier, now = Date.now()): string {
  switch (saleState(t, now)) {
    case "sold_out": return "Sold out";
    case "closed": return "Sales closed";
    case "not_started": return `On sale ${formatDate(t.sales_start!)}`;
    default: return formatPaise(t.price_paise);
  }
}

export function refundLines(policy: { windows?: { hours_before: number; percent: number }[] } | null): string[] {
  const windows = [...(policy?.windows ?? [])].filter((w) => w.percent > 0).sort((a, b) => b.hours_before - a.hours_before);
  if (!windows.length) return ["Tickets can't be refunded unless the event is cancelled."];
  const span = (h: number) => (h % 24 === 0 && h >= 24 ? `${h / 24} ${h === 24 ? "day" : "days"}` : `${h} hours`);
  return [
    ...windows.map((w) => `${w.percent}% of the ticket price back if you cancel at least ${span(w.hours_before)} before the start.`),
    "Everyone gets a full refund if the event is cancelled.",
  ];
}

/** Turns what someone typed into a safe prefix search ("jaz del" finds "Jazz in Delhi"). */
export function searchQuery(text: string): string | null {
  const words = text.toLowerCase().match(/[\p{L}\p{N}\p{M}]+/gu)?.slice(0, 6) ?? [];
  return words.length ? words.map((w) => `${w}:*`).join(" & ") : null;
}

const isUuid = (id: string) => /^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i.test(id);
export { isUuid };

/** JSON inside a script tag must not be able to close the tag. */
export function safeJson(value: unknown): string {
  return JSON.stringify(value).replace(/</g, "\\u003c");
}
