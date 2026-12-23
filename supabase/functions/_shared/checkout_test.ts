import { assertEquals } from "jsr:@std/assert@1";
import { parseCheckout } from "./checkout.ts";

const id = "00000000-0000-0000-0000-00000000e101";

Deno.test("accepts and trims a good request", () => {
  assertEquals(parseCheckout({ event_id: id, items: [{ tier_id: id, quantity: 2, extra: 1 }], promo_code: " GALA " }), {
    event_id: id,
    items: [{ tier_id: id, quantity: 2 }],
    promo_code: "GALA",
  });
});

Deno.test("rejects bad shapes before they reach the database", () => {
  for (
    const bad of [
      null,
      "x",
      { event_id: "1", items: [{ tier_id: id, quantity: 1 }] },
      { event_id: id, items: [] },
      { event_id: id, items: [null] },
      { event_id: id, items: [{ tier_id: id, quantity: 1.5 }] },
      { event_id: id, items: [{ tier_id: id, quantity: -1 }] },
      { event_id: id, items: [{ tier_id: id, quantity: "2" }] },
      { event_id: id, items: [{ tier_id: id, quantity: 1 }], promo_code: 7 },
    ]
  ) assertEquals(parseCheckout(bad), null);
});
