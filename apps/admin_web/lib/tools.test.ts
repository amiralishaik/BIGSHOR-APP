import assert from "node:assert/strict";
import test from "node:test";
import { bannerProblem, change, csv, flags, hasBlanks, matches, rupees, SUPPORT_REPLIES, total, until, waited } from "./tools.ts";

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

test("growth compares the later half of the days with the earlier half", () => {
  const rows = [1, 1, 2, 2].map((tickets) => ({ tickets }));
  assert.equal(total(rows, "tickets"), 6);
  assert.equal(change(rows, "tickets"), 100);
  assert.equal(change([{ tickets: 9 }, ...rows], "tickets"), 100, "an odd first day is left out");
  assert.equal(change([{ tickets: 0 }, { tickets: 5 }], "tickets"), null);
});

test("a banner needs words and a safe link", () => {
  const b = { active: true, title: "Hello", body: "", link: "" };
  assert.equal(bannerProblem(b), null);
  assert.ok(bannerProblem({ ...b, title: " " }));
  assert.equal(bannerProblem({ ...b, active: false, title: "" }), null);
  for (const link of ["/help", "https://bigshor.com/help"]) assert.equal(bannerProblem({ ...b, link }), null, link);
  for (const link of ["javascript:alert(1)", "http://x.in", "//evil.com", "https://", "help"]) assert.ok(bannerProblem({ ...b, link }), link);
});

test("reply templates with blanks can't go out as they are", () => {
  assert.ok(hasBlanks(SUPPORT_REPLIES[0]));
  assert.ok(!hasBlanks("Your refund was started on 3 January."));
});
