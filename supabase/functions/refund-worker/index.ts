// Scheduled every 5 minutes. Turns flagged orders into refund requests, then sends
// each requested refund to Razorpay. Razorpay's webhook later marks it processed.
import { fromDbError, isCron, json } from "../_shared/http.ts";
import { adminClient } from "../_shared/supabase.ts";
import { isFinalRejection, refundPayment } from "../_shared/razorpay.ts";

Deno.serve(async (req) => {
  if (!isCron(req)) return json({ error: "forbidden" }, 403);
  const db = adminClient();

  const { error: queueError } = await db.rpc("queue_full_refunds");
  if (queueError) return fromDbError(queueError);
  const { error: requeueError } = await db.rpc("requeue_stuck_refunds");
  if (requeueError) return fromDbError(requeueError);

  const { data: refunds, error } = await db
    .from("refunds")
    .select("id, amount_paise, order_id, payment_id, orders!inner(payments(id, razorpay_payment_id, status))")
    .eq("status", "requested")
    .limit(50);
  if (error) return fromDbError(error);

  let sent = 0;
  for (const refund of refunds ?? []) {
    // deno-lint-ignore no-explicit-any
    const payments: { id: string; razorpay_payment_id: string; status: string }[] = (refund as any).orders?.payments ?? [];
    // A refund names its payment; older rows without one use the order's only payment.
    const payment = refund.payment_id ? payments.find((p) => p.id === refund.payment_id) : payments.find((p) => p.status === "captured");
    if (!payment) {
      await db.from("refunds").update({ status: "failed" }).eq("id", refund.id);
      continue;
    }
    // Claim the row first so two overlapping runs never refund twice.
    const { data: claimed } = await db.from("refunds")
      .update({ status: "processing" }).eq("id", refund.id).eq("status", "requested").select("id");
    if (!claimed?.length) continue;
    try {
      const r = await refundPayment(payment.razorpay_payment_id, refund.amount_paise, refund.id);
      const { error: saveError } = await db.from("refunds").update({ razorpay_refund_id: r.id }).eq("id", refund.id);
      if (saveError) throw saveError;
      sent++;
    } catch (e) {
      console.error("refund failed", refund.id, e);
      // Unknown outcome (timeout, outage) goes back in the queue; the refund id stops Razorpay paying it twice.
      await db.from("refunds").update({ status: isFinalRejection(e) ? "failed" : "requested" }).eq("id", refund.id);
    }
  }
  return json({ sent });
});
