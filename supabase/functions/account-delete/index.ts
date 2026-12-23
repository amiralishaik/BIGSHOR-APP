// POST from Profile > Delete account. Wipes the person's details, then removes their sign-in.
// Bookings and payments stay, without a name, because tax law needs them.
import { corsHeaders, fromDbError, json } from "../_shared/http.ts";
import { adminClient, userClient } from "../_shared/supabase.ts";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const db = userClient(req);
  const { data: auth } = await db.auth.getUser((req.headers.get("Authorization") ?? "").replace(/^Bearer /i, ""));
  if (!auth.user) return json({ error: "not_signed_in" }, 401);

  const { error } = await db.rpc("close_my_account");
  if (error) return fromDbError(error);

  // Soft delete keeps the row the bookings point at, but scrambles the email and phone and ends every session.
  const { error: authError } = await adminClient().auth.admin.deleteUser(auth.user.id, true);
  if (authError) {
    console.error("deleteUser failed", auth.user.id, authError);
    return json({ error: "server_error" }, 500);
  }
  return json({ ok: true });
});
