"use client";
import { createClient, type SupabaseClient } from "@supabase/supabase-js";

const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
const key = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

// The admin dashboard signs in as a normal user. What it can see and do is decided by
// row-level security and the admin_users table, never by this code.
export const supabase: SupabaseClient | null = url && key ? createClient(url, key) : null;

/** Exact rupees and paise: payouts have to match the bank statement. */
export function inr(paise: number): string {
  return new Intl.NumberFormat("en-IN", { style: "currency", currency: "INR" }).format(paise / 100);
}

export function when(iso: string): string {
  return new Intl.DateTimeFormat("en-IN", { dateStyle: "medium", timeStyle: "short", timeZone: "Asia/Kolkata" }).format(new Date(iso));
}

/** "in_review" to "In review". */
export function words(s: string): string {
  const t = s.replaceAll("_", " ").toLowerCase();
  return t.charAt(0).toUpperCase() + t.slice(1);
}

export function errorText(e: unknown): string {
  const { message, code } = (e ?? {}) as { message?: string; code?: string };
  if (code === "PGRST202") return "The server doesn't have this feature yet. Apply the latest database migration first.";
  if (message && /failed to fetch|networkerror|load failed/i.test(message)) return "Couldn't reach the server. Check your connection and try again.";
  return (
    {
      not_allowed: "Your admin role can't do this.",
      reason_required: "Write a reason first.",
      not_in_review: "Someone already reviewed this event.",
      not_found: "That item no longer exists. Refresh the list.",
      not_found_or_resolved: "Someone already resolved this report.",
      cannot_change_admin: "You can't change your own account or another admin's.",
      cannot_hide: "This kind of item can't be hidden from here.",
    }[message ?? ""] ?? message ?? "Something went wrong. Try again."
  );
}
