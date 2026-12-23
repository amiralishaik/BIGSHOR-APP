// Checks a checkout request before it reaches the database.
import { isUuid } from "./http.ts";

export interface CheckoutRequest {
  event_id: string;
  items: { tier_id: string; quantity: number }[];
  promo_code: string | null;
}

/** Returns the cleaned request, or null when something in it is missing or the wrong shape. */
export function parseCheckout(body: unknown): CheckoutRequest | null {
  if (typeof body !== "object" || body === null) return null;
  const { event_id, items, promo_code } = body as Record<string, unknown>;
  if (!isUuid(event_id) || !Array.isArray(items) || items.length === 0 || items.length > 20) return null;
  const clean: CheckoutRequest["items"] = [];
  for (const item of items) {
    const { tier_id, quantity } = (item ?? {}) as Record<string, unknown>;
    if (!isUuid(tier_id) || !Number.isInteger(quantity) || (quantity as number) < 1 || (quantity as number) > 50) return null;
    clean.push({ tier_id, quantity: quantity as number });
  }
  if (promo_code != null && (typeof promo_code !== "string" || promo_code.length > 40)) return null;
  return { event_id, items: clean, promo_code: (promo_code as string | undefined)?.trim() || null };
}
