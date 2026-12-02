import { createClient, type SupabaseClient } from "@supabase/supabase-js";

// Public pages read with the publishable key; row-level security only returns published events.
const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
const key = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

export const supabase: SupabaseClient | null = url && key ? createClient(url, key, { auth: { persistSession: false } }) : null;

export type Tier = { id: string; name: string; price_paise: number; quantity: number; sold: number };
export type EventRow = {
  id: string;
  title: string;
  summary: string | null;
  description: string | null;
  cover_url: string | null;
  starts_at: string;
  ends_at: string;
  status: string;
  mode: string;
  city: string | null;
  venues: { name: string; address: string | null } | null;
  organizers: { name: string } | null;
  ticket_tiers: Tier[];
};

export const EVENT_COLUMNS =
  "id, title, summary, description, cover_url, starts_at, ends_at, status, mode, city, venues(name, address), organizers(name), ticket_tiers(id, name, price_paise, quantity, sold)";

export function formatPaise(paise: number): string {
  if (paise === 0) return "Free";
  return new Intl.NumberFormat("en-IN", {
    style: "currency",
    currency: "INR",
    maximumFractionDigits: paise % 100 === 0 ? 0 : 2,
  }).format(paise / 100);
}

export function formatDate(iso: string): string {
  return new Intl.DateTimeFormat("en-IN", {
    weekday: "short",
    day: "numeric",
    month: "short",
    hour: "numeric",
    minute: "2-digit",
    timeZone: "Asia/Kolkata",
  }).format(new Date(iso));
}

export function fromPrice(tiers: Tier[]): number | null {
  const onSale = tiers.filter((t) => t.sold < t.quantity).map((t) => t.price_paise);
  return onSale.length ? Math.min(...onSale) : null;
}
