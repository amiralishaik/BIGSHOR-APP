import { cache } from "react";
import { CARD_COLUMNS, DETAIL_COLUMNS, supabase, type EventCard, type EventDetail } from "./supabase";
import { isUuid, searchQuery } from "./events";

export type Filters = { q?: string; city?: string; category?: string };
export type Category = { id: number; name: string; slug: string };

// Errors are thrown, so a visitor sees "couldn't load" and never a false "no events".
export async function upcomingEvents({ q, city, category }: Filters): Promise<EventCard[]> {
  if (!supabase) return [];
  let query = supabase
    .from("events")
    .select(category ? `${CARD_COLUMNS}, categories!inner(slug)` : CARD_COLUMNS)
    .eq("status", "published")
    .gt("ends_at", new Date().toISOString());
  const text = q ? searchQuery(q) : null;
  if (text) query = query.textSearch("search", text, { config: "simple" });
  if (city) query = query.eq("city", city);
  if (category) query = query.eq("categories.slug", category);
  const { data, error } = await query.order("starts_at").limit(48).returns<EventCard[]>();
  if (error) throw new Error(`events: ${error.message}`);
  return data ?? [];
}

export async function filterChoices(): Promise<{ categories: Category[]; cities: string[] }> {
  if (!supabase) return { categories: [], cities: [] };
  const [categories, cities] = await Promise.all([
    supabase.from("categories").select("id, name, slug").is("parent_id", null).order("sort").returns<Category[]>(),
    supabase.from("events").select("city").eq("status", "published").gt("ends_at", new Date().toISOString()).not("city", "is", null)
      .limit(500).returns<{ city: string }[]>(),
  ]);
  return { categories: categories.data ?? [], cities: [...new Set((cities.data ?? []).map((c) => c.city))].sort() };
}

// cache(): the page and its metadata share one request.
export const eventById = cache(async (id: string): Promise<EventDetail | null> => {
  if (!supabase || !isUuid(id)) return null;
  const { data, error } = await supabase.from("events").select(DETAIL_COLUMNS).eq("id", id)
    .in("status", ["published", "ended", "cancelled"]).maybeSingle<EventDetail>();
  if (error) throw new Error(`event: ${error.message}`);
  return data;
});
