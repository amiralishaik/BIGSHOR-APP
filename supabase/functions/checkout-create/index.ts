// POST { event_id, items: [{ tier_id, quantity }], promo_code? }
// Reserves tickets (as the signed-in user) and creates the matching Razorpay order.
import { corsHeaders, fromDbError, json, requireEnv } from "../_shared/http.ts";
import { adminClient, userClient } from "../_shared/supabase.ts";
import { createOrder } from "../_shared/razorpay.ts";
import { parseCheckout } from "../_shared/checkout.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const body = parseCheckout(await req.json().catch(() => null));
  if (!body) return json({ error: "bad_request" }, 400);

  const db = userClient(req);
  const { data: order, error } = await db.rpc("create_order_with_hold", {
    p_event: body.event_id,
    p_items: body.items,
    p_promo: body.promo_code,
  });
  if (error) return fromDbError(error);

  // Free tickets are confirmed straight away by the database function.
  if (order.status === "paid") return json({ order_id: order.id, status: "paid" });

  try {
    const rzp = await createOrder(order.total_paise, order.id, { order_id: order.id, event_id: body.event_id });
    const { error: saveError } = await adminClient()
      .from("orders").update({ razorpay_order_id: rzp.id }).eq("id", order.id);
    if (saveError) throw saveError;

    return json({
      order_id: order.id,
      status: "pending",
      razorpay_order_id: rzp.id,
      razorpay_key_id: requireEnv("RAZORPAY_KEY_ID"),
      amount_paise: order.total_paise,
      currency: order.currency,
      hold_expires_at: order.hold_expires_at,
      breakdown: {
        subtotal: order.subtotal_paise,
        discount: order.discount_paise,
        convenience_fee: order.convenience_fee_paise,
        fee_tax: order.fee_tax_paise,
      },
    });
  } catch (e) {
    console.error("checkout-create failed", e);
    // Free the seats now. If this fails too, the hold still expires on its own within minutes.
    const { error: releaseError } = await db.rpc("release_my_hold", { p_order: order.id });
    if (releaseError) console.error("release_my_hold failed", releaseError);
    return json({ error: "payment_provider_unavailable" }, 502);
  }
});
