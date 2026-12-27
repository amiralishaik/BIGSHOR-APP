import assert from "node:assert/strict";
import test from "node:test";
import { byDay, clockAt, dateRange, duration, eventResult, fewLeft, googleCalendar, ics, isWhen, payout, roomCapacity, rss, searchHelp, shareText, soon } from "./discover.ts";

// Wednesday 23 December 2026, 00:30 in India. It is still Tuesday in UTC.
const now = Date.parse("2026-12-22T19:00:00Z");
const event = { id: "7b0c0f53-6a77-4c0f-9d0e-0a1b2c3d4e5f", title: "Jazz, late; and loud", summary: "Two sets\nOne room", starts_at: "2027-01-09T12:30:00Z", ends_at: "2027-01-09T15:00:00Z", city: "Pune", mode: "offline" };

test("date filters follow Indian days", () => {
  assert.deepEqual(dateRange("today", now), { from: "2026-12-22T18:30:00.000Z", to: "2026-12-23T18:30:00.000Z" });
  assert.equal(dateRange("tomorrow", now).from, "2026-12-23T18:30:00.000Z");
  assert.deepEqual(dateRange("weekend", now), { from: "2026-12-25T18:30:00.000Z", to: "2026-12-27T18:30:00.000Z" });
  const sunday = Date.parse("2026-12-27T06:00:00Z");
  assert.deepEqual(dateRange("weekend", sunday), dateRange("weekend", now));
  assert.equal(dateRange("week", now).to, "2026-12-29T18:30:00.000Z");
});

test("only known date filters are used", () => {
  assert.ok(isWhen("weekend"));
  for (const bad of [undefined, "", "toString", "__proto__", "yesterday"]) assert.ok(!isWhen(bad));
});

test("how soon", () => {
  const at = (h: number) => new Date(now + h * 3_600_000).toISOString();
  assert.equal(soon(at(-1), at(1), now), "On now");
  assert.equal(soon(at(-3), at(-1), now), null);
  assert.equal(soon(at(5), at(6), now), "Today");
  assert.equal(soon(at(24), at(25), now), "Tomorrow");
  assert.equal(soon(at(24 * 5), at(24 * 5 + 1), now), "In 5 days");
  assert.equal(soon(at(24 * 40), at(24 * 40 + 1), now), null);
});

test("how long", () => {
  assert.equal(duration(event.starts_at, event.ends_at), "2 h 30 min");
  assert.equal(duration("2027-01-09T00:00:00Z", "2027-01-11T10:00:00Z"), "3 days");
});

test("few left counts only tickets on sale", () => {
  const t = (quantity: number, sold: number, o = {}) => ({ quantity, sold, sales_start: null, sales_end: null, ...o });
  assert.equal(fewLeft([t(100, 96)], now), "Only 4 left");
  assert.equal(fewLeft([t(100, 100)], now), null);
  assert.equal(fewLeft([t(100, 50)], now), null);
  assert.equal(fewLeft([t(5, 0, { sales_end: "2026-01-01T00:00:00Z" })], now), null);
});

test("calendar file is escaped, in UTC and folded", () => {
  const file = ics({ ...event, title: "Jazz, late; ".repeat(12) }, "Blue Room, Pune", "https://bigshor.com", now);
  assert.match(file, /DTSTART:20270109T123000Z\r\n/);
  assert.match(file, /LOCATION:Blue Room\\, Pune/);
  assert.match(file, /Two sets\\nOne room/);
  for (const line of file.split("\r\n")) assert.ok(Buffer.byteLength(line) <= 75, line);
  assert.match(ics({ ...event, status: "cancelled" }, "", "https://bigshor.com", now), /STATUS:CANCELLED/);
});

test("feed and links can't be broken by a title", () => {
  const feed = rss([{ ...event, title: "<b>Rock & roll</b>" }], "https://bigshor.com");
  assert.match(feed, /&lt;b&gt;Rock &amp; roll&lt;\/b&gt;/);
  assert.equal(new URL(googleCalendar(event, "A & B", "https://bigshor.com")).searchParams.get("location"), "A & B");
  assert.match(shareText(event, "Pune", "https://bigshor.com"), /Pune\nhttps:\/\/bigshor\.com\/e\/7b0c/);
});

test("help search puts matching questions first", () => {
  const list = [{ question: "What is a hold?", answer: ["A refund is not needed."] }, { question: "How long does a refund take?", answer: ["Days."] }];
  assert.deepEqual(searchHelp(list, "refu").map((a) => a.question), ["How long does a refund take?", "What is a hold?"]);
  assert.deepEqual(searchHelp(list, " !? "), []);
  assert.deepEqual(searchHelp(list, "zebra"), []);
});

test("agenda is grouped by Indian day", () => {
  const days = byDay([{ starts_at: "2027-01-09T19:00:00Z" }, { starts_at: "2027-01-09T12:00:00Z" }]);
  assert.equal(days.length, 2);
  assert.match(days[0].day, /9 January/);
});

test("payout matches the server's whole-paisa sums", () => {
  assert.deepEqual(payout(49900, 100), { gross: 4990000, commission: 399200, tds: 4990, net: 4585810, buyerPays: 51371 });
});

test("run sheet times wrap around midnight", () => {
  assert.equal(clockAt("19:00", -60), "6:00 pm");
  assert.equal(clockAt("23:30", 45), "12:15 am");
  assert.equal(clockAt("00:15", -30), "11:45 pm");
  assert.equal(clockAt("", 5), "–");
});

test("room size never promises more than the floor", () => {
  assert.equal(roomCapacity(12, 8, 1), 76);
  assert.equal(roomCapacity(10, 10, 1, 5), 100);
  for (const [l, w, m] of [[0, 8, 1], [-3, 8, 1], [NaN, 8, 1], [5, 5, 0]]) assert.equal(roomCapacity(l, w, m), 0);
});

test("break-even tickets", () => {
  assert.deepEqual(eventResult({ fixed: 6_000_000, perGuest: 15_000, income: 0, ticket: 45_900, guests: 100 }), { profit: -2_910_000, breakEven: 195 });
  assert.equal(eventResult({ fixed: 100, perGuest: 50, income: 0, ticket: 50, guests: 9 }).breakEven, null);
  assert.equal(eventResult({ fixed: 100, perGuest: 0, income: 100, ticket: 0, guests: 0 }).breakEven, 0);
});
