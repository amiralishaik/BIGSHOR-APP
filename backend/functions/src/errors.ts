/** An error the app can act on. `code` is stable; the app turns it into words. */
export class ApiError extends Error {
  constructor(readonly status: number, readonly code: string) {
    super(code);
  }
}

// Raised by our own SQL functions and shown to the person as a plain message.
const USER_ERRORS = new Set([
  "sold_out", "over_order_limit", "invalid_promo", "event_not_on_sale", "event_ended",
  "sales_not_started", "sales_ended", "bad_quantity", "no_items", "tier_not_found",
  "not_refundable_now", "not_cancellable", "already_used", "nothing_to_refund", "event_started",
  "too_many_holds", "order_too_large", "has_upcoming_tickets", "owns_organizer", "admin_account",
]);

/** Maps anything thrown to an ApiError, or null when it is a fault of ours that must be logged. */
export function toApiError(error: unknown): ApiError | null {
  if (error instanceof ApiError) return error;
  if (!(error instanceof Error)) return null;
  const { message } = error;
  const code = "code" in error ? error.code : undefined;
  if (USER_ERRORS.has(message)) return new ApiError(409, message);
  if (message === "account_not_active") return new ApiError(403, message);
  if (code === "42501" || message === "not_event_staff") return new ApiError(403, "forbidden");
  if (code === "28000") return new ApiError(401, "not_signed_in");
  // From Express's body reader: the request itself was malformed or too big.
  if ("type" in error && error.type === "entity.parse.failed") return new ApiError(400, "bad_request");
  if ("type" in error && error.type === "entity.too.large") return new ApiError(413, "too_large");
  return null;
}
