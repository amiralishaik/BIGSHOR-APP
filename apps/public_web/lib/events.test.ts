import assert from "node:assert/strict";
import test from "node:test";
import { formatPaise, formatRange, isUuid, priceLabel, refundLines, safeJson, saleState, searchQuery, sortTiers } from "./events.ts";

const now = Date.parse("2027-01-01T00:00:00Z");
const tier = (o = {}) => ({ price_paise: 50000, quantity: 10, sold: 0, sales_start: null, sales_end: null, ...o });

test("money keeps the paise", () => {
  assert.equal(formatPaise(0), "Free");
  assert.equal(formatPaise(150000), "₹1,500");
  assert.equal(formatPaise(150050), "₹1,500.50");
});

test("sale windows decide what can be bought", () => {
  assert.equal(saleState(tier(), now), "on_sale");
  assert.equal(saleState(tier({ sold: 10 }), now), "sold_out");
  assert.equal(saleState(tier({ sales_start: "2027-02-01T00:00:00Z" }), now), "not_started");
  assert.equal(saleState(tier({ sales_end: "2026-12-31T00:00:00Z" }), now), "closed");
});

test("card price", () => {
  assert.equal(priceLabel([tier()], now), "₹500");
  assert.equal(priceLabel([tier(), tier({ price_paise: 20000 })], now), "From ₹200");
  assert.equal(priceLabel([tier({ price_paise: 20000, sold: 10 }), tier()], now), "₹500");
  assert.equal(priceLabel([tier({ sold: 10 })], now), "Sold out");
  assert.equal(priceLabel([tier({ sales_end: "2026-12-31T00:00:00Z" })], now), "Sales closed");
  assert.equal(priceLabel([], now), "Tickets soon");
});

test("dates are shown in Indian time", () => {
  const one = formatRange("2027-01-09T12:30:00Z", "2027-01-09T15:30:00Z");
  assert.match(one, /6:00/);
  assert.equal(one.match(/Jan/g)?.length, 1);
  // 19:00 UTC is already the next day in India.
  assert.equal(formatRange("2027-01-09T12:30:00Z", "2027-01-09T19:00:00Z").match(/Jan/g)?.length, 2);
});

test("refund policy in words", () => {
  const lines = refundLines({ windows: [{ hours_before: 24, percent: 50 }, { hours_before: 168, percent: 100 }] });
  assert.match(lines[0], /100%.*7 days/);
  assert.match(lines[1], /50%.*1 day /);
  assert.equal(refundLines(null).length, 1);
});

test("search text can't break the query", () => {
  assert.equal(searchQuery("  Jaz del "), "jaz:* & del:*");
  assert.equal(searchQuery("a' | !b:("), "a:* & b:*");
  assert.equal(searchQuery("!!"), null);
});

test("other helpers", () => {
  assert.ok(isUuid("7b0c0f53-6a77-4c0f-9d0e-0a1b2c3d4e5f"));
  assert.ok(!isUuid("-".repeat(36)));
  assert.ok(!safeJson({ a: "</script>" }).includes("</script>"));
  assert.deepEqual(sortTiers([{ sort: 1, price_paise: 1 }, { sort: 0, price_paise: 9 }]).map((t) => t.sort), [0, 1]);
});
