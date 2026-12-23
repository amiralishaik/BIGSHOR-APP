import { ics } from "@/lib/discover";
import { eventById } from "@/lib/queries";
import { SITE_URL } from "@/lib/supabase";
import { placeOf } from "@/lib/place";

export async function GET(_: Request, { params }: { params: Promise<{ id: string }> }) {
  const event = await eventById((await params).id);
  if (!event) return new Response("Event not found", { status: 404 });
  return new Response(ics(event, placeOf(event), SITE_URL), {
    headers: { "Content-Type": "text/calendar; charset=utf-8", "Content-Disposition": `attachment; filename="bigshor-${event.id.slice(0, 8)}.ics"` },
  });
}
