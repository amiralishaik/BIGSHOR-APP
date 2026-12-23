import Link from "next/link";
import { formatDate, priceLabel } from "@/lib/events";
import { filterChoices, upcomingEvents, type Filters } from "@/lib/queries";
import { supabase } from "@/lib/supabase";

export const revalidate = 60;

type Props = { searchParams: Promise<Record<string, string | string[] | undefined>> };

const one = (v: string | string[] | undefined) => (Array.isArray(v) ? v[0] : v)?.trim().slice(0, 80) || undefined;

function href(f: Filters): string {
  const params = new URLSearchParams(Object.entries(f).filter((e): e is [string, string] => !!e[1]));
  return params.size ? `/?${params}` : "/";
}

export default async function Home({ searchParams }: Props) {
  const raw = await searchParams;
  const filters: Filters = { q: one(raw.q), city: one(raw.city), category: one(raw.category) };
  if (!supabase) {
    return <main><p className="notice">Set NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_ANON_KEY to load events.</p></main>;
  }
  const [events, { categories, cities }] = await Promise.all([upcomingEvents(filters), filterChoices()]);
  const filtered = Object.values(filters).some(Boolean);

  return (
    <main>
      <h1>{filtered ? "Events for you" : "Happening soon"}</h1>
      <form className="search" role="search" action="/">
        <label htmlFor="q" className="sr-only">Search events</label>
        <input id="q" name="q" type="search" placeholder="Search events" defaultValue={filters.q} />
        <label htmlFor="city" className="sr-only">City</label>
        <select id="city" name="city" defaultValue={filters.city ?? ""}>
          <option value="">All cities</option>
          {cities.map((c) => <option key={c}>{c}</option>)}
        </select>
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
      {events.length === 0 && (
        <div className="notice">
          {filtered ? <p>No events match. <Link href="/">Show all events</Link></p> : <p>No upcoming events yet. New events are added as organizers publish them.</p>}
        </div>
      )}
      <ul className="grid">
        {events.map((e) => (
          <li key={e.id}>
            <Link href={`/e/${e.id}`} className="card">
              {e.cover_url ? <img src={e.cover_url} alt="" loading="lazy" decoding="async" width={640} height={360} /> : <div className="cover" aria-hidden="true">{e.title.slice(0, 1)}</div>}
              <div className="body">
                <h2>{e.title}</h2>
                <div className="muted">{formatDate(e.starts_at)}</div>
                <div className="muted">{e.mode === "online" ? "Online" : e.venues?.name ?? e.city}</div>
                <div className="price">{priceLabel(e.ticket_tiers)}</div>
              </div>
            </Link>
          </li>
        ))}
      </ul>
    </main>
  );
}
