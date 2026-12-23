// Razorpay calls this for payment and refund events. It is the source of truth for "paid",
// never the app. Every handler is safe to run twice, because Razorpay retries deliveries.
// Configure in Razorpay Dashboard > Webhooks: events payment.captured, refund.processed, refund.failed.
import { json } from "../_shared/http.ts";
import { adminClient } from "../_shared/supabase.ts";
import { verifyWebhook } from "../_shared/razorpay.ts";
import { parseWebhook } from "../_shared/webhook.ts";

Deno.serve(async (req) => {
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const raw = await req.text();
  if (!(await verifyWebhook(raw, req.headers.get("x-razorpay-signature")))) {
    return json({ error: "bad_signature" }, 401);
  }

  const event = parseWebhook(raw);
  // Signed but not something we handle, or not one of our orders. A 200 stops Razorpay retrying it for a day.
  if (!event) return json({ ok: true, ignored: true });
  const db = adminClient();

  if (event.kind === "payment") {
    const p = event.payment;
    const { data, error } = await db.rpc("settle_payment", {
      p_razorpay_order: p.order_id,
      p_payment_id: p.id,
      p_amount: p.amount,
      p_method: p.method ?? null,
      p_raw: event.raw,
    });
    if (error?.message === "order_not_found") {
      console.error("payment for an unknown order", p.id, p.order_id);
      return json({ ok: true, ignored: true });
    }
    // A 500 makes Razorpay retry later, which is what we want for database problems.
    if (error) {
      console.error("settle_payment failed", error);
      return json({ error: "retry" }, 500);
    }
    return json({ ok: true, status: data });
  }

  const { error } = await db.from("refunds").update({ status: event.status }).eq("razorpay_refund_id", event.refundId);
  if (error) return json({ error: "retry" }, 500);
  return json({ ok: true });
});
