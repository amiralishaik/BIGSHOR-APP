-- What the schema needs from its host, for Cloud SQL or any plain PostgreSQL 16. Run it before the migrations.
-- Supabase provides these itself, so never run this file on the Supabase project.
-- Works for a login with CREATEROLE and CREATEDB only: Cloud SQL's postgres user is not a superuser.
do $$ declare r text; begin
  foreach r in array array['anon', 'authenticated', 'service_role'] loop
    if not exists (select 1 from pg_roles where rolname = r) then execute format('create role %I nologin', r); end if;
  end loop;
  -- The server's own login. NOINHERIT means a query that forgets to choose a role can read nothing.
  if not exists (select 1 from pg_roles where rolname = 'bigshor_api') then create role bigshor_api login noinherit; end if;
end $$;
grant anon, authenticated, service_role to bigshor_api with inherit false, set true;

create schema if not exists auth;
create schema if not exists extensions;
-- Put these where the migrations end up wanting them. A later migration moves them there itself,
-- which only a superuser may do, so on Cloud SQL they have to start in the right place.
create extension if not exists citext with schema extensions;
create extension if not exists pg_trgm with schema extensions;
do $$ begin execute format('alter database %I set search_path = public, extensions', current_database()); end $$;
create table if not exists auth.users (
  id uuid primary key default gen_random_uuid(),
  email text,
  phone text,
  created_at timestamptz not null default now()
);
create or replace function auth.uid() returns uuid language sql stable as $$
  select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid;
$$;
grant usage on schema auth, public to anon, authenticated, service_role;
grant execute on function auth.uid() to anon, authenticated, service_role;

-- Same starting grants as the schema was written and tested against. The migrations narrow them.
alter default privileges in schema public grant all on tables to anon, authenticated, service_role;
alter default privileges in schema public grant all on sequences to anon, authenticated, service_role;
alter default privileges in schema public grant execute on functions to anon, authenticated, service_role;

-- The migrations add tables to this publication. Nothing on Google Cloud listens to it.
do $$ begin
  if not exists (select 1 from pg_publication where pubname = 'supabase_realtime') then create publication supabase_realtime; end if;
end $$;
