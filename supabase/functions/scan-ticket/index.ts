// POST { qr, event_id } from the organizer's scanner screen.
// Verifies the QR signature, then checks the ticket in as the signed-in staff member.
import { corsHeaders, fromDbError, isUuid, json } from "../_shared/http.ts";
import { userClient } from "../_shared/supabase.ts";
import { readTicketQr } from "../_shared/qr.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const { qr, event_id } = (await req.json().catch(() => null)) ?? {};
  if (typeof qr !== "string" || qr.length > 300 || !isUuid(event_id)) return json({ error: "qr_and_event_id_required" }, 400);

  const parsed = await readTicketQr(qr);
  if (!parsed) return json({ result: "invalid_qr" });
  if (parsed.eventId !== event_id) return json({ result: "wrong_event" });

  const { data, error } = await userClient(req).rpc("check_in_ticket", {
    p_ticket: parsed.ticketId,
    p_event: event_id,
  });
  if (error) return fromDbError(error);
  return json(data);
});
