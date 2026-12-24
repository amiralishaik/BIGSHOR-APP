import assert from "node:assert/strict";
import test from "node:test";
import { csv, flags, matches, rupees, until, waited } from "./tools.ts";

const now = Date.parse("2027-01-01T00:00:00Z");
const event = {
  title: "Jazz in the park", summary: "An evening of jazz", description: "Bring a blanket and friends. ".repeat(6), cover_url: "https://x.in/a.jpg",
  starts_at: "2027-01-20T12:00:00Z", ends_at: "2027-01-20T15:00:00Z", mode: "offline", venues: {}, categories: {}, ticket_tiers: [{ price_paise: 49900, quantity: 100 }],
};

test("filter needs every word, in any order", () => {
  assert.ok(matches("rao asha", "Asha Rao", null));
  assert.ok(matches("", "Asha"));
  assert.ok(!matches("asha kumar", "Asha Rao"));
});

test("exports quote text and never contain live formulas", () => {
  assert.equal(csv(["a", "b"], [['say "hi", ok', -5], ["=HYPERLINK(1)", null]]), '\uFEFFa,b\r\n"say ""hi"", ok",-5\r\n\'=HYPERLINK(1),\r\n');
  assert.equal(rupees(104950), "1049.50");
});

test("waiting times", () => {
  assert.equal(waited("2026-12-31T23:30:00Z", now), "just now");
  assert.equal(waited("2026-12-31T00:00:00Z", now), "24 h");
  assert.equal(waited("2026-12-20T00:00:00Z", now), "12 days");
  assert.equal(until("2027-01-01T05:00:00Z", now), "starts in 5 h");
  assert.equal(until("2026-12-31T00:00:00Z", now), "already started");
});

test("a normal event has no flags", () => assert.deepEqual(flags(event, now), []));

test("problems are flagged", () => {
  const has = (o: object, word: RegExp) => assert.ok(flags({ ...event, ...o }, now).some((f) => word.test(f)), String(word));
  has({ description: `${event.description} Call 98765 43210` }, /phone/);
  has({ description: `${event.description} Pay asha@okicici` }, /UPI/);
  has({ summary: "With [artist name]" }, /brackets/);
  has({ title: "BIGGEST PARTY EVER" }, /capitals/);
  has({ starts_at: "2027-01-02T00:00:00Z" }, /two days/);
  has({ ticket_tiers: [{ price_paise: 499, quantity: 1 }] }, /paise/);
  has({ venues: null }, /venue/);
});

test("ordinary text isn't flagged", () => {
  const text = `${event.description} Write to hello@bigshor.com. Since 2019, 1500 people came.`;
  assert.deepEqual(flags({ ...event, description: text }, now), []);
});
