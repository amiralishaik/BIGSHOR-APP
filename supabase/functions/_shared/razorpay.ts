// Minimal Razorpay REST client. Docs: https://razorpay.com/docs/api/
import { fetchWithTimeout, requireEnv, timingSafeEqual } from "./http.ts";

const BASE = "https://api.razorpay.com/v1";

export class RazorpayError extends Error {
  constructor(message: string, readonly status: number) {
    super(message);
  }
}

/** True when Razorpay clearly said no. A timeout or 5xx means "unknown", so the job tries again later. */
export function isFinalRejection(e: unknown): boolean {
  return e instanceof RazorpayError && e.status >= 400 && e.status < 500 && e.status !== 408 && e.status !== 409 && e.status !== 429;
}

async function call<T>(path: string, body: Record<string, unknown>, idempotencyKey?: string): Promise<T> {
  const auth = btoa(`${requireEnv("RAZORPAY_KEY_ID")}:${requireEnv("RAZORPAY_KEY_SECRET")}`);
  const headers: Record<string, string> = { Authorization: `Basic ${auth}`, "Content-Type": "application/json" };
  if (idempotencyKey) headers["X-Razorpay-Idempotency-Key"] = idempotencyKey;
  const res = await fetchWithTimeout(`${BASE}${path}`, { method: "POST", headers, body: JSON.stringify(body) });
  const text = await res.text(); // an outage page is HTML, not JSON
  if (!res.ok) throw new RazorpayError(`Razorpay ${path} failed: ${res.status} ${text.slice(0, 500)}`, res.status);
  const data = JSON.parse(text);
  return data as T;
}

export interface RazorpayOrder {
  id: string;
  amount: number;
  currency: string;
  receipt: string;
}

export function createOrder(amountPaise: number, receipt: string, notes: Record<string, string>) {
  return call<RazorpayOrder>("/orders", { amount: amountPaise, currency: "INR", receipt, notes });
}

export function refundPayment(paymentId: string, amountPaise: number, refundId: string) {
  return call<{ id: string; status: string }>(
    `/payments/${paymentId}/refund`,
    { amount: amountPaise, speed: "normal", notes: { bigshor_refund_id: refundId }, receipt: refundId },
    refundId,
  );
}

/** Route: move money from the platform balance to an organizer's linked account. */
export function transferToLinkedAccount(accountId: string, amountPaise: number, payoutId: string) {
  return call<{ id: string }>(
    "/transfers",
    { account: accountId, amount: amountPaise, currency: "INR", notes: { bigshor_payout_id: payoutId } },
    payoutId,
  );
}

/** Webhook signature = hex HMAC-SHA256 of the raw request body, keyed with the webhook secret. */
export async function verifyWebhook(rawBody: string, signature: string | null): Promise<boolean> {
  if (!signature) return false;
  const key = await crypto.subtle.importKey(
    "raw",
    new TextEncoder().encode(requireEnv("RAZORPAY_WEBHOOK_SECRET")),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const mac = new Uint8Array(await crypto.subtle.sign("HMAC", key, new TextEncoder().encode(rawBody)));
  const hex = Array.from(mac, (b) => b.toString(16).padStart(2, "0")).join("");
  return timingSafeEqual(hex, signature);
}
