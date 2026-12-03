-- Hardening found on the first hosted deploy (Supabase security advisor).
--
-- 1. The access helpers used inside row-level security policies (has_ticket, are_connected,
--    is_blocked, ...) were in the public schema, so anyone could call them through the API and ask
--    questions such as "does this person hold a ticket for this event?" or "are these two people
--    connected?". They move to a private schema that the API does not expose. Policies keep working
--    because they point at the functions themselves, not at their names.
--    is_admin stays public: the admin dashboard calls it, and it only answers about the caller.
-- 2. citext and pg_trgm move out of public into the extensions schema.
-- 3. Every function of ours gets a fixed search_path that can find all three schemas.

create schema if not exists private;
create schema if not exists extensions;
grant usage on schema private to anon, authenticated, service_role;
grant usage on schema extensions to anon, authenticated, service_role;

alter function has_ticket(uuid, uuid) set schema private;
alter function are_connected(uuid, uuid) set schema private;
alter function is_blocked(uuid, uuid) set schema private;
alter function share_open_event(uuid, uuid) set schema private;
alter function can_see(uuid, visibility_level) set schema private;
alter function setting_int(text) set schema private;
alter function is_event_staff(uuid, org_role[]) set schema private;
alter function is_org_member(uuid, org_role[]) set schema private;
alter function is_conversation_member(uuid) set schema private;

alter extension citext set schema extensions;
alter extension pg_trgm set schema extensions;

do $$
declare f record;
begin
  for f in
    select p.oid::regprocedure as sig from pg_proc p join pg_namespace n on n.oid = p.pronamespace
    where n.nspname in ('public', 'private')
      and not exists (select 1 from pg_depend d where d.objid = p.oid and d.deptype = 'e')
  loop
    execute format('alter function %s set search_path = public, private, extensions', f.sig);
  end loop;
end $$;

-- The grant loop in 20261202000300 also removed the geo search grant from 20261202000200.
-- Put it back where that function exists (it needs PostGIS, so plain-Postgres test runs skip it).
do $$
begin
  if to_regprocedure('public.events_near(double precision, double precision, integer, text, integer, integer)') is not null then
    execute 'grant execute on function public.events_near(double precision, double precision, integer, text, integer, integer) to anon, authenticated';
  end if;
end $$;
