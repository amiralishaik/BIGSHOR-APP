// Razorpay calls this for payment and refund events. It is the source of truth for "paid",
// never the app. Every handler is safe to run twice, because Razorpay retries deliveries.
// Configure in Razorpay Dashboard > Webhooks: events payment.captured, refund.processed, refund.failed.
import { json } from "../_shared/http.ts";
import { adminClient } from "../_shared/supabase.ts";
import { verifyWebhook } from "../_shared/razorpay.ts";

interface Payment {
  id: string;
  order_id: string;
  amount: number;
  method: string;
}
interface Refund {
  id: string;
  status: string;
}

Deno.serve(async (req) => {
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const raw = await req.text();
  if (!(await verifyWebhook(raw, req.headers.get("x-razorpay-signature")))) {
    return json({ error: "bad_signature" }, 401);
  }

  const event = JSON.parse(raw) as {
    event: string;
    payload: { payment?: { entity: Payment }; refund?: { entity: Refund } };
  };
  const db = adminClient();

  switch (event.event) {
    case "payment.captured": {
      const p = event.payload.payment!.entity;
      const { data, error } = await db.rpc("settle_payment", {
        p_razorpay_order: p.order_id,
        p_payment_id: p.id,
        p_amount: p.amount,
        p_method: p.method,
        p_raw: event,
      });
      // A 500 makes Razorpay retry later, which is what we want for database problems.
      if (error) {
        console.error("settle_payment failed", error);
        return json({ error: "retry" }, 500);
      }
      return json({ ok: true, status: data });
    }
    case "refund.processed":
    case "refund.failed": {
      const r = event.payload.refund!.entity;
      const status = event.event === "refund.processed" ? "processed" : "failed";
      const { error } = await db.from("refunds").update({ status }).eq("razorpay_refund_id", r.id);
      if (error) return json({ error: "retry" }, 500);
      return json({ ok: true });
    }
    default:
      return json({ ok: true, ignored: event.event });
  }
});
