import type { EventDetail } from "./supabase";

export const placeOf = (e: Pick<EventDetail, "mode" | "venues" | "city">) =>
  e.mode === "online" ? "Online" : [e.venues?.name, e.venues?.address, e.city].filter((v, i, all) => v && !all.slice(0, i).some((x) => x?.includes(v))).join(", ");
