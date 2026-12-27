import { formatDate, formatTime, saleState } from "./events.ts";
import type { EventCard, Tier } from "./supabase";

// Pure helpers for browsing, sharing and calendars. Tested in discover.test.ts.

const DAY = 86_400_000;
const IST_OFFSET = 5.5 * 3_600_000; // India has no daylight saving time.

/** The number of the day in India, counted from 1970. */
const istDay = (ms: number) => Math.floor((ms + IST_OFFSET) / DAY);
const startOfIstDay = (day: number) => day * DAY - IST_OFFSET;

export const WHEN = { today: "Today", tomorrow: "Tomorrow", weekend: "This weekend", week: "Next 7 days", month: "Next 30 days" } as const;
export type When = keyof typeof WHEN;
export const isWhen = (v: string | undefined): v is When => !!v && Object.hasOwn(WHEN, v);

/** The time a date filter covers, in Indian days. The weekend is Saturday and Sunday, and still counts on Sunday. */
export function dateRange(when: When, now = Date.now()): { from: string; to: string } {
  const today = istDay(now);
  const weekday = (today + 4) % 7; // 1 January 1970 was a Thursday. 0 is Sunday.
  const saturday = weekday === 0 ? today - 1 : today + (6 - weekday);
  const [first, days] = { today: [today, 1], tomorrow: [today + 1, 1], weekend: [saturday, 2], week: [today, 7], month: [today, 30] }[when] as [number, number];
  return { from: new Date(startOfIstDay(first)).toISOString(), to: new Date(startOfIstDay(first + days)).toISOString() };
}

/** "Today", "Tomorrow", "In 5 days", "On now" or null when it is far off or over. */
export function soon(start: string, end: string, now = Date.now()): string | null {
  const s = Date.parse(start);
  if (Date.parse(end) <= now) return null;
  if (s <= now) return "On now";
  const days = istDay(s) - istDay(now);
  return days === 0 ? "Today" : days === 1 ? "Tomorrow" : days <= 14 ? `In ${days} days` : null;
}

export function duration(start: string, end: string): string {
  const minutes = Math.round((Date.parse(end) - Date.parse(start)) / 60_000);
  if (minutes >= 36 * 60) return `${Math.ceil(minutes / 1440)} days`;
  const h = Math.floor(minutes / 60), m = minutes % 60;
  return [h && `${h} h`, m && `${m} min`].filter(Boolean).join(" ");
}

/** "Only 4 left" when ten tickets or fewer are on sale. Never invented: it comes from the real count. */
export function fewLeft(tiers: Pick<Tier, "quantity" | "sold" | "sales_start" | "sales_end">[], now = Date.now()): string | null {
  const left = tiers.filter((t) => saleState(t, now) === "on_sale").reduce((n, t) => n + t.quantity - t.sold, 0);
  return left > 0 && left <= 10 ? `Only ${left} left` : null;
}

const escapeXml = (s: string) => s.replace(/[<>&'"]/g, (c) => ({ "<": "&lt;", ">": "&gt;", "&": "&amp;", "'": "&apos;", '"': "&quot;" })[c]!);

export function rss(events: Pick<EventCard, "id" | "title" | "summary" | "starts_at" | "city" | "mode">[], site: string): string {
  const items = events.map((e) => {
    const link = `${site}/e/${e.id}`;
    const line = [formatDate(e.starts_at), e.mode === "online" ? "Online" : e.city, e.summary].filter(Boolean).join(". ");
    return `<item><title>${escapeXml(e.title)}</title><link>${link}</link><guid>${link}</guid><description>${escapeXml(line)}</description></item>`;
  });
  return `<?xml version="1.0" encoding="UTF-8"?>\n<rss version="2.0"><channel><title>BIGSHOR events</title><link>${site}</link><description>Upcoming events on BIGSHOR</description><language>en-in</language>${items.join("")}</channel></rss>\n`;
}

const icsTime = (iso: string) => new Date(iso).toISOString().replace(/[-:]|\.\d{3}/g, "");
const icsText = (s: string) => s.replace(/\\/g, "\\\\").replace(/\r?\n/g, "\\n").replace(/([,;])/g, "\\$1");

/** Calendar lines may be 75 bytes long. Longer ones continue after a line break and a space. */
function fold(line: string): string {
  const parts: string[] = [];
  let part = "", size = 0;
  for (const c of line) {
    const bytes = new TextEncoder().encode(c).length;
    if (size + bytes > 73) { parts.push(part); part = ""; size = 0; }
    part += c;
    size += bytes;
  }
  return [...parts, part].join("\r\n ");
}

type Dated = { id: string; title: string; starts_at: string; ends_at: string; summary: string | null; status?: string };

export function ics(e: Dated, place: string, site: string, now = Date.now()): string {
  return [
    "BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//BIGSHOR//Events//EN", "METHOD:PUBLISH", "BEGIN:VEVENT",
    `UID:${e.id}@bigshor.com`, `DTSTAMP:${icsTime(new Date(now).toISOString())}`, `DTSTART:${icsTime(e.starts_at)}`, `DTEND:${icsTime(e.ends_at)}`,
    `SUMMARY:${icsText(e.title)}`, `LOCATION:${icsText(place)}`, `DESCRIPTION:${icsText([e.summary, `${site}/e/${e.id}`].filter(Boolean).join("\n"))}`,
    `URL:${site}/e/${e.id}`, `STATUS:${e.status === "cancelled" ? "CANCELLED" : "CONFIRMED"}`, "END:VEVENT", "END:VCALENDAR",
  ].map(fold).join("\r\n") + "\r\n";
}

export function googleCalendar(e: Dated, place: string, site: string): string {
  const p = new URLSearchParams({ action: "TEMPLATE", text: e.title, dates: `${icsTime(e.starts_at)}/${icsTime(e.ends_at)}`, location: place, details: `${site}/e/${e.id}` });
  return `https://calendar.google.com/calendar/render?${p}`;
}

/** What gets sent when someone shares an event. */
export function shareText(e: Dated, place: string, site: string): string {
  return `${e.title}\n${formatDate(e.starts_at)}${place ? `, ${place}` : ""}\n${site}/e/${e.id}`;
}

type Findable = { question: string; answer: string[] };

/** Articles where every word typed starts a word. Matches in the question come first. */
export function searchHelp<T extends Findable>(articles: T[], text: string): T[] {
  const split = (s: string) => s.toLowerCase().match(/[\p{L}\p{N}\p{M}]+/gu) ?? [];
  const wanted = split(text);
  if (!wanted.length) return [];
  const hits = (s: string) => { const words = split(s); return wanted.every((w) => words.some((x) => x.startsWith(w))); };
  const inQuestion = articles.filter((a) => hits(a.question));
  return [...inQuestion, ...articles.filter((a) => !inQuestion.includes(a) && hits(`${a.question} ${a.answer.join(" ")}`))];
}

/** Sessions under one heading for each Indian day. One-day events get a single group. */
export function byDay<T extends { starts_at: string }>(sessions: T[]): { day: string; items: T[] }[] {
  const name = new Intl.DateTimeFormat("en-IN", { weekday: "long", day: "numeric", month: "long", timeZone: "Asia/Kolkata" });
  const groups: { day: string; items: T[] }[] = [];
  for (const s of [...sessions].sort((a, b) => a.starts_at.localeCompare(b.starts_at))) {
    const day = name.format(new Date(s.starts_at));
    if (groups.at(-1)?.day === day) groups.at(-1)!.items.push(s);
    else groups.push({ day, items: [s] });
  }
  return groups;
}

export const timeSpan = (start: string, end: string | null) => (end ? `${formatTime(start)} to ${formatTime(end)}` : formatTime(start));

/** The organizer's share after BIGSHOR's 8% and 0.1% tax deducted at source. The same sums as the payout job. */
export function payout(pricePaise: number, tickets: number) {
  const gross = pricePaise * tickets;
  const commission = Math.floor((gross * 800) / 10_000);
  const tds = Math.floor((gross * 10) / 10_000);
  const fee = Math.floor((pricePaise * 250) / 10_000);
  return { gross, commission, tds, net: gross - commission - tds, buyerPays: pricePaise + fee + Math.floor((fee * 1800) / 10_000) };
}

/** "19:00" and -60 is "6:00 pm". */
export function clockAt(start: string, minutes: number): string {
  const m = /^(\d{1,2}):(\d{2})/.exec(start);
  if (!m) return "–";
  const at = (((Number(m[1]) * 60 + Number(m[2]) + minutes) % 1440) + 1440) % 1440;
  const h = Math.floor(at / 60);
  return `${h % 12 || 12}:${String(at % 60).padStart(2, "0")} ${h < 12 ? "am" : "pm"}`;
}

/** The same sum as the app's room tool. */
export const roomCapacity = (length: number, width: number, metresEach: number, usable = 0.8) =>
  length > 0 && width > 0 && metresEach > 0 && usable > 0 ? Math.floor((length * width * Math.min(usable, 1)) / metresEach) : 0;

/** Profit in paise, and the tickets that cover the fixed costs. Null when no number of tickets does. */
export function eventResult({ fixed, perGuest, income, ticket, guests }: { fixed: number; perGuest: number; income: number; ticket: number; guests: number }) {
  const each = ticket - perGuest, gap = fixed - income;
  return { profit: income + guests * each - fixed, breakEven: gap <= 0 ? 0 : each <= 0 ? null : Math.ceil(gap / each) };
}
