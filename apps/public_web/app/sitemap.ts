import type { MetadataRoute } from "next";
import { content } from "@/lib/content";
import { SITE_URL, supabase } from "@/lib/supabase";

export const revalidate = 3600;

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  const pages: MetadataRoute.Sitemap = [
    { url: SITE_URL, changeFrequency: "daily" },
    ...["guides", "packing", "what-if", "conversation-cards", "plan", "city", "help", "guidelines", "safety", "organizers", "glossary", "your-data", "whats-new", "past"].map((p) => ({ url: `${SITE_URL}/${p}` })),
    ...content.help.map((a) => ({ url: `${SITE_URL}/help/${a.id}` })),
    ...content.guides.map((g) => ({ url: `${SITE_URL}/guides/${g.id}` })),
    ...content.packingLists.map((p) => ({ url: `${SITE_URL}/packing/${p.slug}` })),
    ...content.cityGuides.map((c) => ({ url: `${SITE_URL}/city/${c.slug}`, changeFrequency: "daily" as const })),
    ...content.categoryGuides.map((c) => ({ url: `${SITE_URL}/c/${c.slug}`, changeFrequency: "daily" as const })),
  ];
  if (!supabase) return pages;
  const { data, error } = await supabase
    .from("events").select("id, updated_at").eq("status", "published").gt("ends_at", new Date().toISOString())
    .order("starts_at").limit(5000).returns<{ id: string; updated_at: string }[]>();
  if (error) throw new Error(`sitemap: ${error.message}`);
  return [...pages, ...(data ?? []).map((e) => ({ url: `${SITE_URL}/e/${e.id}`, lastModified: e.updated_at }))];
}
