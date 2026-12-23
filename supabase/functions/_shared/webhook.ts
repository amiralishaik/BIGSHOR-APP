// Reads the Razorpay webhook bodies we act on. Anything else returns null.
export interface WebhookPayment {
  id: string;
  order_id: string;
  amount: number;
  method?: string;
}
export type WebhookEvent =
  | { kind: "payment"; payment: WebhookPayment; raw: unknown }
  | { kind: "refund"; refundId: string; status: "processed" | "failed" };

export function parseWebhook(rawBody: string): WebhookEvent | null {
  // deno-lint-ignore no-explicit-any
  let body: any;
  try {
    body = JSON.parse(rawBody);
  } catch {
    return null;
  }
  if (body?.event === "payment.captured") {
    const p = body.payload?.payment?.entity;
    // Payments made outside our checkout (payment links, the dashboard) have no order.
    if (typeof p?.id !== "string" || typeof p?.order_id !== "string" || !Number.isInteger(p?.amount)) return null;
    return { kind: "payment", payment: p, raw: body };
  }
  if (body?.event === "refund.processed" || body?.event === "refund.failed") {
    const id = body.payload?.refund?.entity?.id;
    if (typeof id !== "string") return null;
    return { kind: "refund", refundId: id, status: body.event === "refund.processed" ? "processed" : "failed" };
  }
  return null;
}
