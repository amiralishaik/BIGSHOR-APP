import { createClient, type SupabaseClient } from "@supabase/supabase-js";

// Public pages read with the publishable key; row-level security only returns published events.
const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
const key = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

export const supabase: SupabaseClient | null = url && key ? createClient(url, key, { auth: { persistSession: false } }) : null;

export const SITE_URL = (process.env.NEXT_PUBLIC_SITE_URL ?? "https://bigshor.com").replace(/\/$/, "");

export type Tier = {
  id: string;
  name: string;
  description: string | null;
  price_paise: number;
  quantity: number;
  sold: number;
  sales_start: string | null;
  sales_end: string | null;
  sort: number;
};

/** What a list of events needs. */
export type EventCard = {
  id: string;
  title: string;
  summary: string | null;
  cover_url: string | null;
  starts_at: string;
  ends_at: string;
  mode: string;
  city: string | null;
  venues: { name: string } | null;
  ticket_tiers: Omit<Tier, "description" | "name">[];
};

/** What the event page needs. */
export type EventDetail = Omit<EventCard, "venues" | "ticket_tiers"> & {
  description: string | null;
  status: string;
  cancelled_reason: string | null;
  refund_policy: { windows?: { hours_before: number; percent: number }[] } | null;
  venues: { name: string; address: string | null } | null;
  organizers: { id: string; name: string; description: string | null; kyc_status: string } | null;
  categories: { name: string; slug: string } | null;
  ticket_tiers: Tier[];
  event_sessions: { id: string; title: string; description: string | null; starts_at: string; ends_at: string; location: string | null }[];
  speakers: { id: string; name: string; title: string | null; bio: string | null; photo_url: string | null }[];
};

export const CARD_COLUMNS =
  "id, title, summary, cover_url, starts_at, ends_at, mode, city, venues(name), ticket_tiers(id, price_paise, quantity, sold, sales_start, sales_end, sort)";

export const DETAIL_COLUMNS =
  "id, title, summary, description, cover_url, starts_at, ends_at, status, mode, city, cancelled_reason, refund_policy, " +
  "venues(name, address), organizers(id, name, description, kyc_status), categories(name, slug), " +
  "ticket_tiers(id, name, description, price_paise, quantity, sold, sales_start, sales_end, sort), " +
  "event_sessions(id, title, description, starts_at, ends_at, location), speakers(id, name, title, bio, photo_url)";
