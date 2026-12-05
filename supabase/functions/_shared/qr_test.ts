import { assert, assertEquals } from "jsr:@std/assert@1";
import { makeTicketQr, readTicketQr } from "./qr.ts";
import { timingSafeEqual } from "./http.ts";

const secret = "test-secret";
const ticket = "6f1c2c1e-0000-4000-8000-000000000001";
const event = "6f1c2c1e-0000-4000-8000-000000000002";

Deno.test("a signed QR reads back to the same ticket and event", async () => {
  const qr = await makeTicketQr(ticket, event, secret);
  assert(qr.startsWith("BSH1."));
  assertEquals(await readTicketQr(qr, secret), { ticketId: ticket, eventId: event });
});

Deno.test("a QR with a changed ticket id is rejected", async () => {
  const qr = await makeTicketQr(ticket, event, secret);
  const forged = qr.replace(ticket, "6f1c2c1e-0000-4000-8000-000000000999");
  assertEquals(await readTicketQr(forged, secret), null);
});

Deno.test("a QR signed with another key is rejected", async () => {
  const qr = await makeTicketQr(ticket, event, "other-secret");
  assertEquals(await readTicketQr(qr, secret), null);
});

Deno.test("garbage input is rejected", async () => {
  assertEquals(await readTicketQr("hello", secret), null);
  assertEquals(await readTicketQr("BSH1.a.b", secret), null);
});

Deno.test("timingSafeEqual compares exactly", () => {
  assert(timingSafeEqual("abc", "abc"));
  assert(!timingSafeEqual("abc", "abd"));
  assert(!timingSafeEqual("abc", "abcd"));
});
