// Scheduled daily. Creates payout rows for finished events (the database decides the amounts),
// then sends each payout whose hold period has passed to the organizer's Razorpay Route account.
import { fromDbError, isCron, json } from "../_shared/http.ts";
import { adminClient } from "../_shared/supabase.ts";
import { isFinalRejection, transferToLinkedAccount } from "../_shared/razorpay.ts";

Deno.serve(async (req) => {
  if (!isCron(req)) return json({ error: "forbidden" }, 403);
  const db = adminClient();

  const { error: computeError } = await db.rpc("compute_due_payouts");
  if (computeError) return fromDbError(computeError);

  const { data: due, error } = await db
    .from("payouts")
    .select("id, net_paise, organizers(razorpay_account_id, kyc_status)")
    .eq("status", "scheduled")
    .lte("release_after", new Date().toISOString())
    .limit(100);
  if (error) return fromDbError(error);

  let paid = 0;
  for (const payout of due ?? []) {
    // deno-lint-ignore no-explicit-any
    const org = (payout as any).organizers as { razorpay_account_id: string | null; kyc_status: string };
    if (!org?.razorpay_account_id || org.kyc_status !== "verified") {
      await db.from("payouts").update({ status: "on_hold" }).eq("id", payout.id);
      continue;
    }
    const { data: claimed } = await db.from("payouts")
      .update({ status: "processing" }).eq("id", payout.id).eq("status", "scheduled").select("id");
    if (!claimed?.length) continue;
    try {
      const t = await transferToLinkedAccount(org.razorpay_account_id, payout.net_paise, payout.id);
      const { error: saveError } = await db.from("payouts").update({ status: "paid", razorpay_transfer_id: t.id }).eq("id", payout.id);
      if (saveError) throw saveError;
      paid++;
    } catch (e) {
      console.error("payout failed", payout.id, e);
      // Unknown outcome (timeout, outage): try again tomorrow. The payout id is the idempotency key, so it is never sent twice.
      await db.from("payouts").update({ status: isFinalRejection(e) ? "failed" : "scheduled" }).eq("id", payout.id);
    }
  }
  return json({ paid });
});
