// POST { event_id, items: [{ tier_id, quantity }], promo_code? }
// Reserves tickets (as the signed-in user) and creates the matching Razorpay order.
import { corsHeaders, fromDbError, json, requireEnv } from "../_shared/http.ts";
import { adminClient, userClient } from "../_shared/supabase.ts";
import { createOrder } from "../_shared/razorpay.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  let body: { event_id?: string; items?: { tier_id: string; quantity: number }[]; promo_code?: string };
  try {
    body = await req.json();
  } catch {
    return json({ error: "invalid_json" }, 400);
  }
  if (!body.event_id || !Array.isArray(body.items) || body.items.length === 0) {
    return json({ error: "event_id_and_items_required" }, 400);
  }

  const { data: order, error } = await userClient(req).rpc("create_order_with_hold", {
    p_event: body.event_id,
    p_items: body.items,
    p_promo: body.promo_code ?? null,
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
    // The hold expires on its own within minutes, so stock is not lost.
    console.error("checkout-create failed", e);
    return json({ error: "payment_provider_unavailable" }, 502);
  }
});
