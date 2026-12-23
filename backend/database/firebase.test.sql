begin;
do $$
declare a uuid; b uuid; old uuid := '00000000-0000-4000-8000-0000000000aa'; missing int;
begin
  set local role service_role;
  a := private.person_for_firebase('firebaseUidOne', 'one@example.com', null);
  assert a = private.person_for_firebase('firebaseUidOne', 'changed@example.com', null), 'same account, same person';
  b := private.person_for_firebase('firebaseUidTwo', 'one@example.com', null);
  assert a <> b, 'a shared email must not join two accounts';
  raise notice 'ok firebase accounts map to one person each';

  reset role;
  insert into auth.users (id) values (old);
  set local role service_role;
  assert private.person_for_firebase(old::text, null, null) = old, 'a carried-over account keeps its person';
  raise notice 'ok carried-over accounts keep their data';

  set local role authenticated;
  begin
    perform private.person_for_firebase('firebaseUidOne', null, null);
    raise exception 'an app user could look up accounts';
  exception when insufficient_privilege then null; end;
  raise notice 'ok app users cannot look up accounts';

  reset role;
  select count(*) into missing from pg_class c join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public' and c.relkind in ('r', 'p')
      and (not c.relrowsecurity or not exists (select 1 from pg_policy p where p.polrelid = c.oid and p.polname = 'server role'))
      and not exists (select 1 from pg_depend d where d.objid = c.oid and d.deptype = 'e');
  assert missing = 0, format('%s tables lack row security or the server policy', missing);
  raise notice 'ok every table is protected and open to the server role';

  assert (select count(*) from events_near(17.4, 78.4, 20000)) > 0, 'nearby search finds the seed event';
  raise notice 'ok nearby search works with PostGIS';
end $$;
rollback;
