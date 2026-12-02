-- Location search. Needs PostGIS (enabled by default on Supabase as an available extension).
create extension if not exists postgis with schema extensions;

alter table venues add column location extensions.geography(Point, 4326)
  generated always as (
    case when latitude is not null and longitude is not null
      then extensions.st_setsrid(extensions.st_makepoint(longitude, latitude), 4326)::extensions.geography end
  ) stored;
create index venues_location_idx on venues using gist (location);

-- Published upcoming events within p_km of a point, nearest first, optionally filtered by text and category.
create or replace function events_near(p_lat double precision, p_lng double precision, p_km int default 25,
                                       p_query text default null, p_category int default null, p_limit int default 50)
returns table (event_id uuid, distance_km double precision)
language sql stable security definer set search_path = public, extensions as $$
  select e.id, st_distance(v.location, st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography) / 1000.0
  from events e
  join venues v on v.id = e.venue_id
  where e.status = 'published' and e.ends_at > now()
    and st_dwithin(v.location, st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography, p_km * 1000)
    and (p_category is null or e.category_id = p_category)
    and (p_query is null or e.search @@ websearch_to_tsquery('simple', p_query) or e.title % p_query)
  order by 2
  limit least(p_limit, 100);
$$;
grant execute on function events_near(double precision, double precision, int, text, int, int) to anon, authenticated;
