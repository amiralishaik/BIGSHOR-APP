import { rss } from "@/lib/discover";
import { upcomingEvents } from "@/lib/queries";
import { SITE_URL } from "@/lib/supabase";

export const revalidate = 900;

export async function GET() {
  const { events } = await upcomingEvents({});
  return new Response(rss(events, SITE_URL), { headers: { "Content-Type": "application/rss+xml; charset=utf-8" } });
}
