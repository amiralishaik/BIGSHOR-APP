import type { MetadataRoute } from "next";
import { SITE_URL, supabase } from "@/lib/supabase";

export const revalidate = 3600;

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  const home = { url: SITE_URL, changeFrequency: "daily" as const };
  if (!supabase) return [home];
  const { data, error } = await supabase
    .from("events").select("id, updated_at").eq("status", "published").gt("ends_at", new Date().toISOString())
    .order("starts_at").limit(5000).returns<{ id: string; updated_at: string }[]>();
  if (error) throw new Error(`sitemap: ${error.message}`);
  return [home, ...(data ?? []).map((e) => ({ url: `${SITE_URL}/e/${e.id}`, lastModified: e.updated_at }))];
}
