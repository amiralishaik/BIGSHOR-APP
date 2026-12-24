-- Links Firebase accounts to people. Run it after the migrations, and again after any migration that adds a table.

create table if not exists private.firebase_accounts (
  firebase_uid text primary key check (length(firebase_uid) between 1 and 128),
  person_id uuid not null unique references auth.users (id) on delete cascade,
  created_at timestamptz not null default now()
);
revoke all on private.firebase_accounts from public, anon, authenticated;

-- Returns the person for a verified Firebase account, creating the link on first sign-in.
-- Accounts carried over from Supabase keep their UUID as the Firebase uid, so they reconnect to their own data.
-- Email and phone are never used to match people: that could hand one person's tickets to another.
create or replace function private.person_for_firebase(p_uid text, p_email text, p_phone text)
returns uuid language plpgsql security definer set search_path = '' as $$
declare
  v_person uuid;
begin
  select person_id into v_person from private.firebase_accounts where firebase_uid = p_uid;
  if found then return v_person; end if;

  -- One first sign-in at a time per account, so two requests cannot create two people.
  perform pg_advisory_xact_lock(hashtextextended(p_uid, 0));
  select person_id into v_person from private.firebase_accounts where firebase_uid = p_uid;
  if found then return v_person; end if;

  if p_uid ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' then
    select id into v_person from auth.users where id = p_uid::uuid;
  end if;
  if v_person is null then
    insert into auth.users (email, phone) values (p_email, p_phone) returning id into v_person;
  end if;
  insert into private.firebase_accounts (firebase_uid, person_id) values (p_uid, v_person);
  return v_person;
end $$;
revoke all on function private.person_for_firebase(text, text, text) from public, anon, authenticated;
grant usage on schema private to service_role;
grant execute on function private.person_for_firebase(text, text, text) to service_role;

-- Supabase's service role skips row-level security. Cloud SQL logins cannot be relied on to grant that,
-- so the server role gets an explicit policy on every protected table instead.
do $$ declare t record; begin
  for t in select c.oid::regclass as name, c.oid from pg_class c join pg_namespace n on n.oid = c.relnamespace
           where n.nspname = 'public' and c.relkind in ('r', 'p') and c.relrowsecurity loop
    if not exists (select 1 from pg_policy where polrelid = t.oid and polname = 'server role') then
      execute format('create policy "server role" on %s for all to service_role using (true) with check (true)', t.name);
    end if;
  end loop;
end $$;
