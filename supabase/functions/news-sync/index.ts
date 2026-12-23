// Scheduled every 15 minutes. Copies the latest BIGSHOR News posts into news_articles.
// ASSUMPTION: news.bigshor.com runs WordPress, so posts come from its REST API.
// If it runs on something else, only fetchLatest() needs to change.
import { fetchWithTimeout, isCron, json, requireEnv } from "../_shared/http.ts";
import { adminClient } from "../_shared/supabase.ts";
import { clip, htmlToText, httpsUrl } from "../_shared/html.ts";

interface WpPost {
  id: number;
  link: string;
  date_gmt: string;
  title: { rendered: string };
  excerpt: { rendered: string };
  _embedded?: {
    "wp:featuredmedia"?: { source_url?: string }[];
    "wp:term"?: { name: string }[][];
  };
}

async function fetchLatest(): Promise<WpPost[]> {
  const base = requireEnv("NEWS_WP_URL"); // e.g. https://news.bigshor.com
  const res = await fetchWithTimeout(`${base}/wp-json/wp/v2/posts?per_page=30&_embed=wp:featuredmedia,wp:term`);
  if (!res.ok) throw new Error(`News feed returned ${res.status}`);
  return await res.json();
}

Deno.serve(async (req) => {
  if (!isCron(req)) return json({ error: "forbidden" }, 403);
  try {
    const posts = await fetchLatest();
    const rows = posts.flatMap((p) => {
      const url = httpsUrl(p.link);
      const title = htmlToText(p.title.rendered);
      if (!url || !title) return []; // one broken post must not stop the rest
      return [{
        external_id: `wp-${p.id}`,
        title,
        summary: clip(htmlToText(p.excerpt.rendered), 400),
        url,
        image_url: httpsUrl(p._embedded?.["wp:featuredmedia"]?.[0]?.source_url),
        tags: (p._embedded?.["wp:term"] ?? []).flat().map((t) => htmlToText(t.name).toLowerCase()).slice(0, 10),
        published_at: `${p.date_gmt}Z`,
      }];
    });
    const { error } = await adminClient().from("news_articles").upsert(rows, { onConflict: "external_id" });
    if (error) throw error;
    return json({ synced: rows.length });
  } catch (e) {
    console.error("news-sync failed", e);
    return json({ error: "sync_failed" }, 502);
  }
});
