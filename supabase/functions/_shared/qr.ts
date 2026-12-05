// Ticket QR payload: BSH1.<ticketId>.<eventId>.<signature>
// The signature stops anyone from producing a valid-looking QR by guessing a ticket id.
import { requireEnv, timingSafeEqual } from "./http.ts";

const PREFIX = "BSH1";

async function sign(message: string, secret: string): Promise<string> {
  const key = await crypto.subtle.importKey(
    "raw",
    new TextEncoder().encode(secret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const mac = new Uint8Array(await crypto.subtle.sign("HMAC", key, new TextEncoder().encode(message)));
  return btoa(String.fromCharCode(...mac)).replaceAll("+", "-").replaceAll("/", "_").replace(/=+$/, "").slice(0, 22);
}

export async function makeTicketQr(ticketId: string, eventId: string, secret = requireEnv("TICKET_QR_SECRET")) {
  return `${PREFIX}.${ticketId}.${eventId}.${await sign(`${ticketId}.${eventId}`, secret)}`;
}

export async function readTicketQr(
  payload: string,
  secret = requireEnv("TICKET_QR_SECRET"),
): Promise<{ ticketId: string; eventId: string } | null> {
  const parts = payload.trim().split(".");
  if (parts.length !== 4 || parts[0] !== PREFIX) return null;
  const [, ticketId, eventId, sig] = parts;
  const expected = await sign(`${ticketId}.${eventId}`, secret);
  return timingSafeEqual(expected, sig) ? { ticketId, eventId } : null;
}
