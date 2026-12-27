// Pure helpers for the tables: filtering, exporting and spotting problems. Tested in tools.test.ts.

/** Every word typed has to appear somewhere in the row. */
export function matches(text: string, ...fields: (string | null | undefined)[]): boolean {
  const all = fields.filter(Boolean).join(" ").toLowerCase();
  return text.toLowerCase().split(/\s+/).every((w) => all.includes(w));
}

/** A spreadsheet file. Cells that a spreadsheet would run as a formula are kept as text. */
export function csv(head: string[], rows: (string | number | null | undefined)[][]): string {
  const cell = (v: string | number | null | undefined) => {
    let s = String(v ?? "");
    if (typeof v !== "number" && /^[=+\-@\t\r]/.test(s)) s = `'${s}`;
    return /[",\r\n]/.test(s) ? `"${s.replaceAll('"', '""')}"` : s;
  };
  return "\uFEFF" + [head, ...rows].map((r) => r.map(cell).join(",")).join("\r\n") + "\r\n";
}

/** Rupees with paise for a spreadsheet: 104950 is 1049.50. */
export const rupees = (paise: number) => (paise / 100).toFixed(2);

/** "3 days", "5 h" or "just now", for how long something has waited. */
export function waited(iso: string, now = Date.now()): string {
  const h = Math.floor((now - Date.parse(iso)) / 3_600_000);
  return h < 1 ? "just now" : h < 48 ? `${h} h` : `${Math.floor(h / 24)} days`;
}

export function until(iso: string, now = Date.now()): string {
  const h = Math.ceil((Date.parse(iso) - now) / 3_600_000);
  return h <= 0 ? "already started" : h < 48 ? `starts in ${h} h` : `starts in ${Math.ceil(h / 24)} days`;
}

type Reviewable = {
  title: string; summary: string | null; description: string | null; cover_url: string | null; starts_at: string; ends_at: string; mode: string;
  venues: unknown; categories: unknown; ticket_tiers: { price_paise: number; quantity: number }[];
};

/** What a reviewer should look at before publishing. These are hints; a person still decides. */
export function flags(e: Reviewable, now = Date.now()): string[] {
  const text = `${e.title}\n${e.summary ?? ""}\n${e.description ?? ""}`;
  const start = Date.parse(e.starts_at), end = Date.parse(e.ends_at);
  const letters = e.title.replace(/[^A-Za-z]/g, "");
  return [
    start <= now && "The start time has passed.",
    start > now && start - now < 48 * 3_600_000 && "Starts within two days. Review this one first.",
    end - start > 7 * 86_400_000 && "Runs for more than a week. Check the end date.",
    end - start < 15 * 60_000 && "Lasts under 15 minutes. Check the end time.",
    (e.description ?? "").trim().length < 100 && "The description is very short.",
    /\[[^\]\n]{2,60}\]/.test(text) && "Some template text in [brackets] was never filled in.",
    /(?:\+?91[\s-]?)?\b[6-9]\d{4}[\s-]?\d{5}\b/.test(text) && "Has a phone number. Check it isn't used to sell outside BIGSHOR.",
    /\b[\w.-]{2,}@(?:ok\w+|ybl|ibl|axl|paytm|upi|apl)\b/i.test(text) && "Has a UPI ID. Payments must go through BIGSHOR.",
    /\b(?:guaranteed returns?|double your money|casino|betting|escort)\b/i.test(text) && "Uses words that are often in scams or banned events.",
    letters.length > 8 && letters === letters.toUpperCase() && "The title is all in capitals.",
    !e.cover_url && "No cover picture. The app draws one.",
    !e.categories && "No category, so it can't be found by browsing.",
    e.mode !== "online" && !e.venues && "In person, but no venue.",
    e.ticket_tiers.some((t) => t.price_paise >= 2_500_000) && "A ticket costs ₹25,000 or more. Check the price.",
    e.ticket_tiers.some((t) => t.price_paise > 0 && t.price_paise < 1000) && "A ticket costs under ₹10. Rupees and paise may be mixed up.",
    e.ticket_tiers.reduce((n, t) => n + t.quantity, 0) > 20_000 && "More than 20,000 tickets. Check the venue's size.",
  ].filter((f): f is string => !!f);
}

/** Notes reviewers write most often. */
export const REVIEW_NOTES = [
  "Please add more to the description: what happens, who it's for and what to bring.",
  "Please replace the parts still in [brackets].",
  "Please remove phone numbers and UPI IDs. Tickets are sold in BIGSHOR.",
  "Please check the date, time and ticket prices, then send it again.",
  "The cover picture has someone else's logo or text we can't read. Please use another.",
];
export const KYC_NOTES = ["The PAN doesn't match the name on the page.", "The bank account is in another name.", "The GSTIN isn't active.", "We couldn't read the document. Please send a clearer copy."];
export const ACCOUNT_REASONS = ["Pretending to be someone else", "Harassing other people", "Selling fake tickets", "Spam", "Asked for in an appeal"];

/** Answers the help desk writes most often. The parts in [brackets] have to be filled in before sending. */
export const SUPPORT_REPLIES = [
  "Thanks for writing. We're looking into it and will answer here by [day].",
  "Your refund was started on [date]. Banks usually take 5 to 7 working days to show it.",
  "Your ticket is under Tickets in the app. Pull down to refresh if you don't see it.",
  "Thanks for telling us. We've looked at the account you reported and taken action. You won't see it any more.",
  "We couldn't find that booking. Please send the order number from the receipt.",
  "The organizer decides on this one. Open the event and use Ask a question to reach them.",
];

export const hasBlanks = (text: string) => /\[[^\]\n]{1,80}\]/.test(text);

/** Days added up, for the line above the chart. */
export const total = <K extends string>(rows: Record<K, number>[], key: K) => rows.reduce((n, r) => n + Number(r[key]), 0);

/** How much the second half of the days differs from the first, as a percentage. Null when there is nothing to compare with. */
export function change<K extends string>(rows: Record<K, number>[], key: K): number | null {
  const half = Math.floor(rows.length / 2);
  const before = total(rows.slice(rows.length - 2 * half, rows.length - half), key);
  return before === 0 ? null : Math.round(((total(rows.slice(rows.length - half), key) - before) / before) * 100);
}

/** The app opens its own pages (/help) and secure websites, nothing else. */
export function bannerProblem(b: { active: boolean; title: string; body: string; link: string }): string | null {
  if (b.active && !`${b.title}${b.body}`.trim()) return "Write a title or a message before you turn it on.";
  if (b.link && !/^\/(?!\/)\S*$/.test(b.link) && !/^https:\/\/[^\s/]+\.[^\s/]+\S*$/.test(b.link)) return "The link has to start with https:// or, for a page in the app, with /.";
  return null;
}
