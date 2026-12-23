import type { Metadata } from "next";
import Link from "next/link";
import { EventGrid } from "@/components/event-grid";
import { isWhen, WHEN, type When } from "@/lib/discover";
import { safeJson } from "@/lib/events";
import { filterChoices, upcomingEvents, type Filters } from "@/lib/queries";
import { SITE_URL, supabase } from "@/lib/supabase";

export const revalidate = 60;

type Raw = Record<string, string | string[] | undefined>;
type Props = { searchParams: Promise<Raw> };

const one = (v: string | string[] | undefined) => (Array.isArray(v) ? v[0] : v)?.trim().slice(0, 80) || undefined;

function read(raw: Raw): { filters: Filters; page: number } {
  const when = one(raw.when);
  return {
    filters: { q: one(raw.q), city: one(raw.city), category: one(raw.category), when: isWhen(when) ? when : undefined, free: one(raw.free) === "1" || undefined, online: one(raw.online) === "1" || undefined },
    page: Math.min(50, Math.max(1, Math.floor(Number(one(raw.page))) || 1)),
  };
}

function href(f: Filters, page = 1): string {
  const params = new URLSearchParams();
  for (const [k, v] of Object.entries(f)) if (v) params.set(k, v === true ? "1" : String(v));
  if (page > 1) params.set("page", String(page));
  return params.size ? `/?${params}` : "/";
}

// Filtered lists are for people, not for search engines.
export async function generateMetadata({ searchParams }: Props): Promise<Metadata> {
  const { filters, page } = read(await searchParams);
  const plain = !Object.values(filters).some(Boolean) && page === 1;
  return { alternates: { canonical: "/" }, robots: plain ? undefined : { index: false, follow: true } };
}

const site = {
  "@context": "https://schema.org", "@type": "WebSite", name: "BIGSHOR", url: SITE_URL,
  potentialAction: { "@type": "SearchAction", target: { "@type": "EntryPoint", urlTemplate: `${SITE_URL}/?q={search_term_string}` }, "query-input": "required name=search_term_string" },
};

export default async function Home({ searchParams }: Props) {
  const { filters, page } = read(await searchParams);
  if (!supabase) {
    return <main><p className="notice">Set NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_ANON_KEY to load events.</p></main>;
  }
  const [{ events, more }, { categories, cities }] = await Promise.all([upcomingEvents(filters, page), filterChoices()]);
  const category = categories.find((c) => c.slug === filters.category);
  const chosen: [string, Filters][] = [
    ...(filters.q ? [[`“${filters.q}”`, { ...filters, q: undefined }] as [string, Filters]] : []),
    ...(filters.city ? [[filters.city, { ...filters, city: undefined }] as [string, Filters]] : []),
    ...(category ? [[category.name, { ...filters, category: undefined }] as [string, Filters]] : []),
    ...(filters.when ? [[WHEN[filters.when], { ...filters, when: undefined }] as [string, Filters]] : []),
    ...(filters.free ? [["Free", { ...filters, free: undefined }] as [string, Filters]] : []),
    ...(filters.online ? [["Online", { ...filters, online: undefined }] as [string, Filters]] : []),
  ];

  return (
    <main>
      <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: safeJson(site) }} />
      <h1>{chosen.length ? "Events for you" : "Happening soon"}</h1>
      <form className="search" role="search" action="/">
        <label htmlFor="q" className="sr-only">Search events</label>
        <input id="q" name="q" type="search" placeholder="Search events" maxLength={80} defaultValue={filters.q} />
        <label htmlFor="city" className="sr-only">City</label>
        <select id="city" name="city" defaultValue={filters.city ?? ""}>
          <option value="">All cities</option>
          {cities.map((c) => <option key={c}>{c}</option>)}
        </select>
        <label htmlFor="when" className="sr-only">Date</label>
        <select id="when" name="when" defaultValue={filters.when ?? ""}>
          <option value="">Any date</option>
          {(Object.keys(WHEN) as When[]).map((w) => <option key={w} value={w}>{WHEN[w]}</option>)}
        </select>
        <label className="check"><input type="checkbox" name="free" value="1" defaultChecked={filters.free} /> Free</label>
        <label className="check"><input type="checkbox" name="online" value="1" defaultChecked={filters.online} /> Online</label>
        {filters.category && <input type="hidden" name="category" value={filters.category} />}
        <button className="button" type="submit">Search</button>
      </form>
      {categories.length > 0 && (
        <nav className="chips" aria-label="Categories">
          <Link href={href({ ...filters, category: undefined })} aria-current={filters.category ? undefined : "true"}>All</Link>
          {categories.map((c) => (
            <Link key={c.id} href={href({ ...filters, category: c.slug })} aria-current={filters.category === c.slug ? "true" : undefined}>{c.name}</Link>
          ))}
        </nav>
      )}
      {chosen.length > 0 && (
        <p className="chosen">
          <span className="muted">Showing:</span>
          {chosen.map(([label, without]) => <Link key={label} href={href(without)} aria-label={`Remove ${label}`}>{label} <span aria-hidden="true">×</span></Link>)}
          {chosen.length > 1 && <Link href="/">Clear all</Link>}
        </p>
      )}
      {events.length === 0 && (
        <div className="notice">
          {page > 1 ? <p>That was the last page. <Link href={href(filters)}>Back to the first</Link></p>
            : chosen.length ? <p>No events match. Try fewer filters, or <Link href="/">show all events</Link>.</p>
            : <p>No upcoming events yet. New events are added as organizers publish them.</p>}
        </div>
      )}
      <EventGrid events={events} />
      {(page > 1 || more) && (
        <nav className="pager" aria-label="Pages">
          {page > 1 ? <Link className="quiet" rel="prev" href={href(filters, page - 1)}>Earlier dates</Link> : <span />}
          <span className="muted">Page {page}</span>
          {more ? <Link className="quiet" rel="next" href={href(filters, page + 1)}>Later dates</Link> : <span />}
        </nav>
      )}
      <p><Link href="/past">See events that already happened</Link></p>
    </main>
  );
}
