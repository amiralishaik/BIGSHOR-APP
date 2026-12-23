import { assertEquals } from "jsr:@std/assert@1";
import { parseWebhook } from "./webhook.ts";
import { isFinalRejection, RazorpayError } from "./razorpay.ts";

Deno.test("reads a captured payment", () => {
  const e = parseWebhook(JSON.stringify({ event: "payment.captured", payload: { payment: { entity: { id: "pay_1", order_id: "order_1", amount: 100 } } } }));
  assertEquals(e?.kind === "payment" && e.payment.order_id, "order_1");
});
Deno.test("reads refunds", () => {
  const e = parseWebhook(JSON.stringify({ event: "refund.failed", payload: { refund: { entity: { id: "rfnd_1" } } } }));
  assertEquals(e, { kind: "refund", refundId: "rfnd_1", status: "failed" });
});
Deno.test("ignores broken bodies, other events and payments without an order", () => {
  for (
    const raw of [
      "not json",
      "null",
      '{"event":"payment.captured"}',
      '{"event":"payment.captured","payload":{"payment":{"entity":{"id":"p","order_id":null,"amount":1}}}}',
      '{"event":"order.paid"}',
    ]
  ) assertEquals(parseWebhook(raw), null);
});
Deno.test("only a clear no is final", () => {
  assertEquals(isFinalRejection(new RazorpayError("bad", 400)), true);
  for (const s of [408, 409, 429, 500, 503]) assertEquals(isFinalRejection(new RazorpayError("later", s)), false);
  assertEquals(isFinalRejection(new DOMException("timed out", "TimeoutError")), false);
});
