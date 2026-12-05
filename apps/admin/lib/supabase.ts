"use client";
import { createClient, type SupabaseClient } from "@supabase/supabase-js";

const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
const key = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

// The admin dashboard signs in as a normal user. What it can see and do is decided by
// row-level security and the admin_users table, never by this code.
export const supabase: SupabaseClient | null = url && key ? createClient(url, key) : null;

export function inr(paise: number): string {
  return new Intl.NumberFormat("en-IN", { style: "currency", currency: "INR", maximumFractionDigits: 0 }).format(paise / 100);
}

export function when(iso: string): string {
  return new Intl.DateTimeFormat("en-IN", { dateStyle: "medium", timeStyle: "short", timeZone: "Asia/Kolkata" }).format(new Date(iso));
}

export function errorText(e: unknown): string {
  const m = (e as { message?: string })?.message ?? String(e);
  return (
    {
      not_allowed: "Your account isn't a moderator.",
      reason_required: "Add a note so the organizer knows what to change.",
      not_in_review: "Someone already reviewed this event.",
      not_found_or_resolved: "Someone already resolved this report.",
    }[m] ?? m
  );
}
