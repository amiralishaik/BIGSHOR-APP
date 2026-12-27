import { cache } from "react";
import { CARD_COLUMNS, DETAIL_COLUMNS, supabase, type EventCard, type EventDetail } from "./supabase";
import { dateRange, type When } from "./discover";
import { isUuid, searchQuery } from "./events";

export type Filters = { q?: string; city?: string; category?: string; when?: When; free?: boolean; online?: boolean };
export type Category = { id: number; name: string; slug: string };
export const PAGE_SIZE = 24;

/** One page of upcoming events, and whether there are more. */
// Errors are thrown, so a visitor sees "couldn't load" and never a false "no events".
export async function upcomingEvents({ q, city, category, when, free, online }: Filters, page = 1): Promise<{ events: EventCard[]; more: boolean }> {
  if (!supabase) return { events: [], more: false };
  let columns = free ? CARD_COLUMNS.replace("ticket_tiers(", "ticket_tiers!inner(") : CARD_COLUMNS;
  if (category) columns += ", categories!inner(slug)";
  let query = supabase.from("events").select(columns).eq("status", "published").gt("ends_at", new Date().toISOString());
  const text = q ? searchQuery(q) : null;
  if (text) query = query.textSearch("search", text, { config: "simple" });
  if (city) query = query.eq("city", city);
  if (category) query = query.eq("categories.slug", category);
  if (free) query = query.eq("ticket_tiers.price_paise", 0);
  if (online) query = query.in("mode", ["online", "hybrid"]);
  if (when) {
    const { from, to } = dateRange(when);
    query = query.gte("starts_at", from).lt("starts_at", to);
  }
  const first = (page - 1) * PAGE_SIZE;
  const { data, error } = await query.order("starts_at").order("id").range(first, first + PAGE_SIZE).returns<EventCard[]>();
  if (error) throw new Error(`events: ${error.message}`);
  return { events: (data ?? []).slice(0, PAGE_SIZE), more: (data ?? []).length > PAGE_SIZE };
}

export async function pastEvents(): Promise<EventCard[]> {
  if (!supabase) return [];
  const { data, error } = await supabase.from("events").select(CARD_COLUMNS).in("status", ["published", "ended"]).lte("ends_at", new Date().toISOString())
    .order("starts_at", { ascending: false }).limit(PAGE_SIZE).returns<EventCard[]>();
  if (error) throw new Error(`past events: ${error.message}`);
  return data ?? [];
}

/** Up to three upcoming events from the same organizer or category. Extra reading, so a failure shows nothing. */
export async function moreEvents(by: "organizer_id" | "categories.slug", value: string | undefined, except: string): Promise<EventCard[]> {
  if (!supabase || !value) return [];
  const columns = by === "categories.slug" ? `${CARD_COLUMNS}, categories!inner(slug)` : CARD_COLUMNS;
  const { data } = await supabase.from("events").select(columns).eq("status", "published").gt("ends_at", new Date().toISOString())
    .eq(by, value).neq("id", except).order("starts_at").limit(3).returns<EventCard[]>();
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

export type EventExtras = {
  details: { languages: string[] | null; min_age: number | null; doors_open_minutes: number | null; what_to_bring: string | null; dress_code: string | null; food: string | null; parking: string | null; getting_there: string | null; accessibility: string | null; house_rules: string | null } | null;
  faqs: { question: string; answer: string }[];
  reviews: { id: string; name: string; rating: number; body: string | null; created_at: string; reply: string | null }[];
  questions: { id: string; body: string; asked_by: string; answer: string | null }[];
};

/** Everything the organizer and guests added. Extra reading, so whatever fails is left out. */
export async function eventExtras(id: string): Promise<EventExtras> {
  if (!supabase) return { details: null, faqs: [], reviews: [], questions: [] };
  const [details, faqs, reviews, questions] = await Promise.all([
    supabase.from("event_details").select("languages, min_age, doors_open_minutes, what_to_bring, dress_code, food, parking, getting_there, accessibility, house_rules").eq("event_id", id).maybeSingle<EventExtras["details"]>(),
    supabase.from("event_faqs").select("question, answer").eq("event_id", id).order("sort").limit(50).returns<EventExtras["faqs"]>(),
    supabase.rpc("event_reviews", { p_event: id }).returns<EventExtras["reviews"]>(),
    supabase.rpc("event_questions_list", { p_event: id }).returns<EventExtras["questions"]>(),
  ]);
  const list = <T,>(v: unknown) => (Array.isArray(v) ? (v as T[]) : []);
  return {
    details: (details.data as EventExtras["details"]) ?? null,
    faqs: list(faqs.data),
    reviews: list(reviews.data),
    questions: list<EventExtras["questions"][number]>(questions.data).filter((q) => q.answer),
  };
}

export type OrganizerPage = { id: string; name: string; slug: string; description: string | null; logo_url: string | null; verified: boolean; since: string; followers: number; events_held: number; rating: number | null; reviews: number };

export const organizerPage = cache(async (key: string): Promise<OrganizerPage | null> => {
  if (!supabase || !/^[\w-]{1,80}$/.test(key)) return null;
  const { data, error } = await supabase.rpc("organizer_page", { p_key: key });
  if (error) throw new Error(`organizer: ${error.message}`);
  return data as OrganizerPage | null;
});

export async function organizerEvents(id: string): Promise<{ next: EventCard[]; past: EventCard[] }> {
  if (!supabase) return { next: [], past: [] };
  const now = new Date().toISOString();
  const [next, past] = await Promise.all([
    supabase.from("events").select(CARD_COLUMNS).eq("organizer_id", id).eq("status", "published").gt("ends_at", now).order("starts_at").limit(PAGE_SIZE).returns<EventCard[]>(),
    supabase.from("events").select(CARD_COLUMNS).eq("organizer_id", id).in("status", ["published", "ended"]).lte("ends_at", now).order("starts_at", { ascending: false }).limit(12).returns<EventCard[]>(),
  ]);
  if (next.error) throw new Error(`organizer events: ${next.error.message}`);
  return { next: next.data ?? [], past: past.data ?? [] };
}
