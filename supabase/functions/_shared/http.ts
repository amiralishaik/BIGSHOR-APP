// Small helpers shared by every Edge Function.

export const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
};

export function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

const USER_ERRORS = new Set([
  "sold_out", "over_order_limit", "invalid_promo", "event_not_on_sale", "event_ended",
  "sales_not_started", "sales_ended", "bad_quantity", "no_items", "tier_not_found",
  "not_refundable_now", "not_cancellable", "already_used", "nothing_to_refund", "event_started",
  "too_many_holds", "order_too_large", "has_upcoming_tickets", "owns_organizer", "admin_account",
]);

/** Maps errors raised by our SQL functions to HTTP responses the app understands. */
export function fromDbError(error: { message: string; code?: string }): Response {
  if (USER_ERRORS.has(error.message)) return json({ error: error.message }, 409);
  if (error.message === "account_not_active") return json({ error: "account_not_active" }, 403);
  if (error.code === "42501" || error.message === "not_event_staff") return json({ error: "forbidden" }, 403);
  if (error.code === "28000") return json({ error: "not_signed_in" }, 401);
  console.error("database error", error);
  return json({ error: "server_error" }, 500);
}

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
export const isUuid = (v: unknown): v is string => typeof v === "string" && UUID.test(v);

/** fetch that gives up, so a slow provider cannot hold a function open until the platform kills it. */
export async function fetchWithTimeout(url: string, init: RequestInit = {}, ms = 15_000): Promise<Response> {
  return await fetch(url, { ...init, signal: AbortSignal.timeout(ms) });
}

export function requireEnv(name: string): string {
  const value = Deno.env.get(name);
  if (!value) throw new Error(`Missing environment variable ${name}`);
  return value;
}

/** Scheduled jobs call functions with a shared secret header instead of a user token. */
export function isCron(req: Request): boolean {
  const expected = Deno.env.get("CRON_SECRET");
  const got = req.headers.get("x-cron-secret");
  return !!expected && !!got && timingSafeEqual(expected, got);
}

export function timingSafeEqual(a: string, b: string): boolean {
  const ea = new TextEncoder().encode(a);
  const eb = new TextEncoder().encode(b);
  if (ea.length !== eb.length) return false;
  let diff = 0;
  for (let i = 0; i < ea.length; i++) diff |= ea[i] ^ eb[i];
  return diff === 0;
}
