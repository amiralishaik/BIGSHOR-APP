// GET ?ticket_id=... -> the signed QR payload for one of the caller's own tickets.
// The app caches it so tickets work offline at the venue.
import { corsHeaders, isUuid, json } from "../_shared/http.ts";
import { userClient } from "../_shared/supabase.ts";
import { makeTicketQr } from "../_shared/qr.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  const ticketId = new URL(req.url).searchParams.get("ticket_id");
  if (!isUuid(ticketId)) return json({ error: "ticket_id_required" }, 400);

  // Row-level security only returns tickets the caller holds (or staffs).
  const { data: auth } = await userClient(req).auth.getUser();
  const { data: ticket, error } = await userClient(req)
    .from("tickets").select("id, event_id, holder_id, status").eq("id", ticketId).maybeSingle();
  if (error || !ticket || ticket.holder_id !== auth.user?.id) return json({ error: "not_found" }, 404);
  if (ticket.status === "cancelled") return json({ error: "ticket_cancelled" }, 410);

  return json({ qr: await makeTicketQr(ticket.id, ticket.event_id), status: ticket.status });
});
