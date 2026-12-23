-- Questions, polls, comments, following, waitlists, reminders, help requests and organizer tools.
-- Every item is listed in docs/500-improvements.md.
--
-- Same habits as 20261223000700: policies choose rows, column grants choose fields, and anything that
-- counts, or reads other people's data, goes through a SECURITY DEFINER function. New tables start
-- with no write access at all; what the app may write is granted column by column.

-- ---------------------------------------------------------------------------
-- 1. Shared helpers
-- ---------------------------------------------------------------------------

create or replace function private.is_organizer_editor(evt uuid) returns boolean
language sql stable security definer set search_path = public, private, extensions as $$
  select is_event_staff(evt, array['owner', 'manager']::org_role[]);
$$;

-- Can the caller open this event? Published, or their own draft.
create or replace function private.event_visible(evt uuid) returns boolean
language sql stable security definer set search_path = public, private, extensions as $$
  select exists (select 1 from events e where e.id = evt
    and (e.status in ('published', 'ended', 'cancelled') or is_org_member(e.organizer_id) or is_admin()));
$$;

create or replace function private.in_event_community(evt uuid) returns boolean
language sql stable security definer set search_path = public, private, extensions as $$
  select has_ticket(evt) or is_event_staff(evt);
$$;

create or replace function private.require_active() returns void
language plpgsql stable security definer set search_path = public, private, extensions as $$
begin
  if auth.uid() is null then raise exception 'not_signed_in' using errcode = '28000'; end if;
  if not is_active_account() then raise exception 'account_not_active' using errcode = '42501'; end if;
end $$;

-- At most N rows by one person in a period: private.limit_rows('author_id', '10', '10 minutes')
create or replace function private.limit_rows() returns trigger
language plpgsql security definer set search_path = public, private, extensions as $$
declare v_n int;
begin
  execute format('select count(*) from public.%I where %I = $1 and created_at > now() - $2::interval', tg_table_name, tg_argv[0])
    into v_n using auth.uid(), tg_argv[2];
  if v_n >= tg_argv[1]::int then raise exception 'slow_down' using errcode = 'P0001'; end if;
  return new;
end $$;

-- ---------------------------------------------------------------------------
-- 2. More about an event: practical details and frequent questions
-- ---------------------------------------------------------------------------
create table event_details (
  event_id uuid primary key references events (id) on delete cascade,
  languages text[] not null default '{}',
  min_age int check (min_age between 0 and 99),
  doors_open_minutes int check (doors_open_minutes between 0 and 600), -- before the start
  what_to_bring text check (char_length(what_to_bring) <= 500),
  dress_code text check (char_length(dress_code) <= 200),
  food text check (char_length(food) <= 300),
  parking text check (char_length(parking) <= 300),
  getting_there text check (char_length(getting_there) <= 500),
  accessibility text check (char_length(accessibility) <= 500),
  house_rules text check (char_length(house_rules) <= 1000),
  updated_at timestamptz not null default now()
);
create trigger event_details_updated before update on event_details for each row execute function set_updated_at();

create table event_faqs (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references events (id) on delete cascade,
  question text not null check (char_length(question) between 3 and 200),
  answer text not null check (char_length(answer) between 1 and 1000),
  sort int not null default 0
);
create index on event_faqs (event_id, sort);

-- ---------------------------------------------------------------------------
-- 3. Questions to the organizer. Anyone signed in may ask, also before booking.
-- ---------------------------------------------------------------------------
create table event_questions (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references events (id) on delete cascade,
  author_id uuid not null references profiles (id) on delete cascade,
  body text not null check (char_length(trim(body)) between 3 and 500),
  answer text check (char_length(answer) <= 1000),
  answered_by uuid references profiles (id) on delete set null,
  answered_at timestamptz,
  is_hidden boolean not null default false,
  created_at timestamptz not null default now()
);
create index on event_questions (event_id, created_at desc);
create index on event_questions (author_id);
create index on event_questions (answered_by) where answered_by is not null;

create table question_votes (
  question_id uuid references event_questions (id) on delete cascade,
  profile_id uuid references profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (question_id, profile_id)
);
create index on question_votes (profile_id);

-- ---------------------------------------------------------------------------
-- 4. Polls, comments, likes and reactions for people who are going
-- ---------------------------------------------------------------------------
create table polls (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references events (id) on delete cascade,
  created_by uuid not null references profiles (id),
  question text not null check (char_length(question) between 3 and 200),
  closes_at timestamptz,
  created_at timestamptz not null default now()
);
create index on polls (event_id, created_at desc);
create index on polls (created_by);
create table poll_options (
  id uuid primary key default gen_random_uuid(),
  poll_id uuid not null references polls (id) on delete cascade,
  label text not null check (char_length(label) between 1 and 80),
  sort int not null default 0
);
create index on poll_options (poll_id, sort);
create table poll_votes (
  poll_id uuid references polls (id) on delete cascade,
  profile_id uuid references profiles (id) on delete cascade,
  option_id uuid not null references poll_options (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (poll_id, profile_id)
);
create index on poll_votes (option_id);
create index on poll_votes (profile_id);

alter table posts add column pinned_at timestamptz;

create table post_likes (
  post_id uuid references posts (id) on delete cascade,
  profile_id uuid references profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (post_id, profile_id)
);
create index on post_likes (profile_id);

create table post_comments (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references posts (id) on delete cascade,
  author_id uuid not null references profiles (id) on delete cascade,
  body text not null check (char_length(trim(body)) between 1 and 1000),
  is_hidden boolean not null default false,
  created_at timestamptz not null default now()
);
create index on post_comments (post_id, created_at);
create index on post_comments (author_id);

create table message_reactions (
  message_id uuid references messages (id) on delete cascade,
  profile_id uuid references profiles (id) on delete cascade,
  emoji text not null check (emoji in ('👍', '❤️', '😂', '🎉', '😮', '🙏')),
  created_at timestamptz not null default now(),
  primary key (message_id, profile_id)
);
create index on message_reactions (profile_id);

-- A quiet chat still collects messages; it just stops counting towards the badge.
-- (conversation_members.muted is something else: a moderator stopping someone from writing.)
alter table conversation_members add column silenced boolean not null default false;

-- ---------------------------------------------------------------------------
-- 5. Following organizers, waitlists, reminders and notification choices
-- ---------------------------------------------------------------------------
create table organizer_follows (
  organizer_id uuid references organizers (id) on delete cascade,
  profile_id uuid references profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (organizer_id, profile_id)
);
create index on organizer_follows (profile_id);

create table waitlist_entries (
  event_id uuid references events (id) on delete cascade,
  profile_id uuid references profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  notified_at timestamptz,
  primary key (event_id, profile_id)
);
create index on waitlist_entries (profile_id);
create index on waitlist_entries (event_id, created_at) where notified_at is null;

create table reminders_sent (
  event_id uuid references events (id) on delete cascade,
  profile_id uuid references profiles (id) on delete cascade,
  kind text not null check (kind in ('day_before', 'soon', 'saved', 'review')),
  starts_at timestamptz not null, -- a moved event is worth reminding about again
  primary key (event_id, profile_id, kind, starts_at)
);
create index on reminders_sent (profile_id);

create table notification_preferences (
  profile_id uuid primary key references profiles (id) on delete cascade,
  announcements boolean not null default true,
  reminders boolean not null default true,
  social boolean not null default true,      -- comments, answers, connection requests
  organizers boolean not null default true,  -- new events by organizers you follow
  waitlist boolean not null default true,
  updated_at timestamptz not null default now()
);
create trigger notification_preferences_updated before update on notification_preferences for each row execute function set_updated_at();

-- ---------------------------------------------------------------------------
-- 6. More to say about yourself, and private notes about people you met
-- ---------------------------------------------------------------------------
create table profile_extras (
  profile_id uuid primary key references profiles (id) on delete cascade,
  pronouns text check (char_length(pronouns) <= 30),
  languages text check (char_length(languages) <= 120),
  ask_me_about text check (char_length(ask_me_about) <= 160),
  looking_for text check (char_length(looking_for) <= 160),
  can_help_with text check (char_length(can_help_with) <= 160),
  website text check (website ~ '^https://[^\s]{3,200}$'),
  linkedin text check (linkedin ~ '^[A-Za-z0-9_-]{3,100}$'),
  instagram text check (instagram ~ '^[A-Za-z0-9_.]{1,30}$'),
  updated_at timestamptz not null default now()
);
create trigger profile_extras_updated before update on profile_extras for each row execute function set_updated_at();

create table contact_notes (
  owner_id uuid references profiles (id) on delete cascade,
  other_id uuid references profiles (id) on delete cascade,
  body text not null check (char_length(body) between 1 and 1000),
  updated_at timestamptz not null default now(),
  primary key (owner_id, other_id),
  check (owner_id <> other_id)
);
create index on contact_notes (other_id);
create trigger contact_notes_updated before update on contact_notes for each row execute function set_updated_at();

-- ---------------------------------------------------------------------------
-- 7. Help requests, private feedback, review replies and page views
-- ---------------------------------------------------------------------------
create table support_requests (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references profiles (id) on delete cascade,
  topic text not null check (topic in ('booking', 'refund', 'account', 'safety', 'organizer', 'bug', 'other')),
  body text not null check (char_length(trim(body)) between 10 and 2000),
  order_id uuid references orders (id),
  app_version text check (char_length(app_version) <= 40),
  status text not null default 'open' check (status in ('open', 'answered', 'closed')),
  reply text check (char_length(reply) <= 2000),
  replied_by uuid references profiles (id),
  replied_at timestamptz,
  created_at timestamptz not null default now()
);
create index on support_requests (profile_id, created_at desc);
create index on support_requests (status, created_at);
create index on support_requests (order_id) where order_id is not null;
create index on support_requests (replied_by) where replied_by is not null;

create table event_feedback (
  event_id uuid references events (id) on delete cascade,
  profile_id uuid references profiles (id) on delete cascade,
  score int not null check (score between 0 and 10), -- would you recommend it?
  best text check (char_length(best) <= 500),
  improve text check (char_length(improve) <= 500),
  created_at timestamptz not null default now(),
  primary key (event_id, profile_id)
);
create index on event_feedback (profile_id);

create table review_replies (
  review_id uuid primary key references reviews (id) on delete cascade,
  author_id uuid not null references profiles (id),
  body text not null check (char_length(trim(body)) between 1 and 1000),
  created_at timestamptz not null default now()
);
create index on review_replies (author_id);

create table event_views (
  event_id uuid references events (id) on delete cascade,
  day date not null default (now() at time zone 'Asia/Kolkata')::date,
  views int not null default 0,
  primary key (event_id, day)
);

create table interest_categories (
  interest_id int references interests (id) on delete cascade,
  category_id int references categories (id) on delete cascade,
  primary key (interest_id, category_id)
);
create index on interest_categories (category_id);

alter type report_target add value if not exists 'question';
alter type report_target add value if not exists 'comment';

insert into platform_settings (key, value) values
  ('home_banner', '{"active":false,"title":"","body":"","link":""}'),
  ('support_hours', '"Monday to Saturday, 10 AM to 7 PM IST"')
on conflict (key) do nothing;

-- ---------------------------------------------------------------------------
-- 8. Row-level security
-- ---------------------------------------------------------------------------
do $$
declare t text;
begin
  foreach t in array array['event_details', 'event_faqs', 'event_questions', 'question_votes', 'polls', 'poll_options', 'poll_votes',
    'post_likes', 'post_comments', 'message_reactions', 'organizer_follows', 'waitlist_entries', 'reminders_sent',
    'notification_preferences', 'profile_extras', 'contact_notes', 'support_requests', 'event_feedback', 'review_replies',
    'event_views', 'interest_categories']
  loop
    execute format('alter table %I enable row level security', t);
    execute format('revoke all on %I from anon, authenticated', t);
  end loop;
end $$;

create policy details_read on event_details for select using (private.event_visible(event_id));
create policy details_write on event_details for all to authenticated
  using (private.is_organizer_editor(event_id)) with check (private.is_organizer_editor(event_id));
create policy faqs_read on event_faqs for select using (private.event_visible(event_id));
create policy faqs_write on event_faqs for all to authenticated
  using (private.is_organizer_editor(event_id)) with check (private.is_organizer_editor(event_id));
grant select on event_details, event_faqs to anon, authenticated;
grant insert (event_id, languages, min_age, doors_open_minutes, what_to_bring, dress_code, food, parking, getting_there, accessibility, house_rules),
      update (event_id, languages, min_age, doors_open_minutes, what_to_bring, dress_code, food, parking, getting_there, accessibility, house_rules)
  on event_details to authenticated;
grant insert (event_id, question, answer, sort), update (question, answer, sort), delete on event_faqs to authenticated;

-- Questions are listed by event_questions_list(), which never shows who asked beyond a first name.
create policy questions_own on event_questions for select using (author_id = (select auth.uid()) or private.is_event_staff(event_id) or is_admin());
create policy questions_delete on event_questions for delete using (author_id = (select auth.uid()));
grant select, delete on event_questions to authenticated;

create policy polls_read on polls for select using (private.in_event_community(event_id));
create policy polls_delete on polls for delete using (private.is_organizer_editor(event_id));
grant select, delete on polls to authenticated;

create policy comments_delete on post_comments for delete using (author_id = (select auth.uid()));
create policy comments_read_own on post_comments for select using (author_id = (select auth.uid()));
grant select, delete on post_comments to authenticated;

create policy reactions_read on message_reactions for select using (exists (select 1 from messages m where m.id = message_id));
create policy reactions_write on message_reactions for insert with check (
  profile_id = (select auth.uid()) and private.is_active_account() and exists (select 1 from messages m where m.id = message_id and m.deleted_at is null));
create policy reactions_change on message_reactions for update using (profile_id = (select auth.uid())) with check (profile_id = (select auth.uid()));
create policy reactions_remove on message_reactions for delete using (profile_id = (select auth.uid()));
grant select, delete, insert (message_id, profile_id, emoji), update (emoji, message_id, profile_id) on message_reactions to authenticated;

create policy follows_own on organizer_follows for all using (profile_id = (select auth.uid())) with check (profile_id = (select auth.uid()));
grant select, delete, insert (organizer_id, profile_id) on organizer_follows to authenticated;

create policy waitlist_own on waitlist_entries for select using (profile_id = (select auth.uid()));
create policy waitlist_leave on waitlist_entries for delete using (profile_id = (select auth.uid()));
grant select, delete on waitlist_entries to authenticated;

create policy notification_preferences_own on notification_preferences for all
  using (profile_id = (select auth.uid())) with check (profile_id = (select auth.uid()));
grant select, insert (profile_id, announcements, reminders, social, organizers, waitlist),
      update (profile_id, announcements, reminders, social, organizers, waitlist) on notification_preferences to authenticated;

-- Whoever may open a profile may read its extras.
create policy extras_read on profile_extras for select to authenticated using (exists (select 1 from profiles p where p.id = profile_id));
create policy extras_write on profile_extras for all to authenticated
  using (profile_id = (select auth.uid())) with check (profile_id = (select auth.uid()) and private.is_active_account());
grant select, insert (profile_id, pronouns, languages, ask_me_about, looking_for, can_help_with, website, linkedin, instagram),
      update (profile_id, pronouns, languages, ask_me_about, looking_for, can_help_with, website, linkedin, instagram) on profile_extras to authenticated;

create policy contact_notes_own on contact_notes for all using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));
grant select, delete, insert (owner_id, other_id, body), update (owner_id, other_id, body) on contact_notes to authenticated;

create policy support_read on support_requests for select using (profile_id = (select auth.uid()) or is_admin(array['super_admin', 'support', 'moderator', 'finance']::admin_role[]));
create policy support_create on support_requests for insert with check (
  profile_id = (select auth.uid()) and (order_id is null or exists (select 1 from orders o where o.id = order_id and o.buyer_id = (select auth.uid()))));
grant select, insert (profile_id, topic, body, order_id, app_version) on support_requests to authenticated;

create policy feedback_own on event_feedback for select using (profile_id = (select auth.uid()));
create policy feedback_write on event_feedback for insert with check (
  profile_id = (select auth.uid())
  and exists (select 1 from events e where e.id = event_id and e.ends_at < now())
  and exists (select 1 from tickets t where t.event_id = event_feedback.event_id and t.holder_id = (select auth.uid()) and t.status = 'checked_in'));
grant select, insert (event_id, profile_id, score, best, improve) on event_feedback to authenticated;

create policy review_replies_read on review_replies for select using (exists (select 1 from reviews r where r.id = review_id));
create policy review_replies_write on review_replies for insert with check (
  author_id = (select auth.uid()) and exists (select 1 from reviews r where r.id = review_id and private.is_organizer_editor(r.event_id)));
create policy review_replies_delete on review_replies for delete using (
  exists (select 1 from reviews r where r.id = review_id and private.is_organizer_editor(r.event_id)));
grant select on review_replies to anon, authenticated;
grant insert (review_id, author_id, body), delete on review_replies to authenticated;

create policy interest_categories_read on interest_categories for select using (true);
create policy interest_categories_admin on interest_categories for all using (is_admin(array['super_admin']::admin_role[]));
grant select on interest_categories to anon, authenticated;
grant insert, delete on interest_categories to authenticated;

create trigger event_questions_limit before insert on event_questions for each row execute function private.limit_rows('author_id', '10', '1 day');
create trigger post_comments_limit before insert on post_comments for each row execute function private.limit_rows('author_id', '20', '10 minutes');
create trigger support_requests_limit before insert on support_requests for each row execute function private.limit_rows('profile_id', '5', '1 day');

create policy notifications_delete on notifications for delete using (recipient_id = (select auth.uid()));

-- ---------------------------------------------------------------------------
-- 9. Functions: finding events
-- ---------------------------------------------------------------------------

-- Counts for the event page. Numbers only, never names.
create or replace function event_social(p_event uuid) returns jsonb
language sql stable security definer set search_path = public, private, extensions as $$
  select jsonb_build_object(
    'going', (select count(distinct t.holder_id) from tickets t where t.event_id = e.id and t.status <> 'cancelled'),
    'saved', (select count(*) from saved_items s where s.item_type = 'event' and s.item_id = e.id),
    'followers', (select count(*) from organizer_follows f where f.organizer_id = e.organizer_id),
    'following', exists (select 1 from organizer_follows f where f.organizer_id = e.organizer_id and f.profile_id = auth.uid()),
    'waitlisted', exists (select 1 from waitlist_entries w where w.event_id = e.id and w.profile_id = auth.uid()),
    'organizer_events', (select count(*) from events o where o.organizer_id = e.organizer_id and o.status in ('published', 'ended')),
    'organizer_rating', (select round(avg(r.rating), 1) from reviews r join events o on o.id = r.event_id
                          where o.organizer_id = e.organizer_id and not r.is_hidden))
    from events e where e.id = p_event and event_visible(e.id);
$$;

-- One row per event and day, so organizers see interest without us tracking who looked.
create or replace function log_event_view(p_event uuid) returns void
language sql security definer set search_path = public, private, extensions as $$
  insert into event_views (event_id, views)
  select e.id, 1 from events e where e.id = p_event and e.status = 'published'
     and not (auth.uid() is not null and is_event_staff(e.id))
  on conflict (event_id, day) do update set views = event_views.views + 1;
$$;

-- How many upcoming events each city and category has.
create or replace function discover_counts() returns jsonb
language sql stable security definer set search_path = public, private, extensions as $$
  with live as (select city, category_id from events where status = 'published' and ends_at > now())
  select jsonb_build_object(
    'cities', coalesce((select jsonb_agg(jsonb_build_object('name', city, 'count', n) order by n desc, city)
                          from (select city, count(*) n from live where city is not null group by city) c), '[]'::jsonb),
    'categories', coalesce((select jsonb_object_agg(category_id, n)
                          from (select category_id, count(*) n from live where category_id is not null group by category_id) k), '{}'::jsonb));
$$;

-- Suggestions from what you told us and did yourself, with the reason spelled out.
create or replace function recommended_events(p_limit int default 10) returns table (event_id uuid, reason text)
language sql stable security definer set search_path = public, private, extensions as $$
  with me as (select id, city from profiles where id = auth.uid()),
  mine as (
    select category_id, max(w) w from (
      select ic.category_id, 3 w from profile_interests pi join interest_categories ic on ic.interest_id = pi.interest_id where pi.profile_id = auth.uid()
      union all
      select e.category_id, 2 from saved_items s join events e on e.id = s.item_id where s.item_type = 'event' and s.profile_id = auth.uid()
      union all
      select e.category_id, 2 from tickets t join events e on e.id = t.event_id where t.holder_id = auth.uid() and t.status <> 'cancelled') x
    where category_id is not null group by category_id)
  select e.id,
         case when f.organizer_id is not null then 'You follow ' || o.name
              when m.w = 3 then 'Matches your interests'
              when m.w is not null then 'Like events you chose before'
              else 'Popular in ' || e.city end
    from events e
    join me on true
    join organizers o on o.id = e.organizer_id
    left join mine m on m.category_id = e.category_id
    left join organizer_follows f on f.organizer_id = e.organizer_id and f.profile_id = auth.uid()
   where e.status = 'published' and e.starts_at > now()
     and not has_ticket(e.id, auth.uid())
     and (f.organizer_id is not null or m.w is not null or e.city = me.city)
   order by (f.organizer_id is not null)::int * 4 + coalesce(m.w, 0) + (e.city is not distinct from me.city)::int * 2 desc, e.starts_at
   limit least(greatest(p_limit, 1), 30);
$$;

-- An organizer's public page, by id or by the short name in the link.
create or replace function organizer_page(p_key text) returns jsonb
language sql stable security definer set search_path = public, private, extensions as $$
  select jsonb_build_object(
    'id', o.id, 'name', o.name, 'slug', o.slug, 'kind', o.kind, 'description', o.description, 'logo_url', o.logo_url,
    'verified', o.kyc_status = 'verified', 'since', o.created_at,
    'followers', (select count(*) from organizer_follows f where f.organizer_id = o.id),
    'following', exists (select 1 from organizer_follows f where f.organizer_id = o.id and f.profile_id = auth.uid()),
    'events_held', (select count(*) from events e where e.organizer_id = o.id and e.status in ('published', 'ended') and e.ends_at < now()),
    'rating', (select round(avg(r.rating), 1) from reviews r join events e on e.id = r.event_id where e.organizer_id = o.id and not r.is_hidden),
    'reviews', (select count(*) from reviews r join events e on e.id = r.event_id where e.organizer_id = o.id and not r.is_hidden))
    from organizers o where o.slug = p_key::citext or o.id::text = p_key;
$$;

create or replace function my_followed_organizers() returns table (id uuid, name text, slug text, upcoming bigint)
language sql stable security definer set search_path = public, private, extensions as $$
  select o.id, o.name, o.slug::text,
         (select count(*) from events e where e.organizer_id = o.id and e.status = 'published' and e.ends_at > now())
    from organizer_follows f join organizers o on o.id = f.organizer_id
   where f.profile_id = auth.uid() order by o.name;
$$;

-- ---------------------------------------------------------------------------
-- 10. Functions: questions, polls, feed
-- ---------------------------------------------------------------------------
create or replace function event_questions_list(p_event uuid)
returns table (id uuid, body text, asked_by text, is_mine boolean, answer text, answered_at timestamptz, votes bigint, voted boolean, created_at timestamptz)
language sql stable security definer set search_path = public, private, extensions as $$
  select q.id, q.body, case when p.status = 'active' then split_part(p.full_name, ' ', 1) else 'A member' end,
         q.author_id = auth.uid(), q.answer, q.answered_at,
         (select count(*) from question_votes v where v.question_id = q.id),
         exists (select 1 from question_votes v where v.question_id = q.id and v.profile_id = auth.uid()),
         q.created_at
    from event_questions q join profiles p on p.id = q.author_id
   where q.event_id = p_event and event_visible(p_event) and not q.is_hidden
     and (auth.uid() is null or not is_blocked(auth.uid(), q.author_id))
   order by (select count(*) from question_votes v where v.question_id = q.id) desc, q.created_at desc
   limit 200;
$$;

create or replace function ask_question(p_event uuid, p_body text) returns uuid
language plpgsql security definer set search_path = public, private, extensions as $$
declare v_id uuid;
begin
  perform require_active();
  if not exists (select 1 from events where id = p_event and status = 'published' and ends_at > now()) then
    raise exception 'event_ended' using errcode = 'P0001';
  end if;
  insert into event_questions (event_id, author_id, body) values (p_event, auth.uid(), trim(p_body)) returning id into v_id;
  insert into notifications (recipient_id, kind, payload)
  select m.profile_id, 'question_asked', jsonb_build_object('event_id', p_event, 'title', e.title, 'body', left(trim(p_body), 200))
    from events e join organizer_members m on m.organizer_id = e.organizer_id and m.role in ('owner', 'manager')
   where e.id = p_event and m.profile_id <> auth.uid();
  return v_id;
end $$;

create or replace function toggle_question_vote(p_question uuid) returns boolean
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  perform require_active();
  if not exists (select 1 from event_questions q where q.id = p_question and not q.is_hidden and event_visible(q.event_id)) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  delete from question_votes where question_id = p_question and profile_id = auth.uid();
  if found then return false; end if;
  insert into question_votes (question_id, profile_id) values (p_question, auth.uid()) on conflict do nothing;
  return true;
end $$;

create or replace function answer_question(p_question uuid, p_answer text) returns void
language plpgsql security definer set search_path = public, private, extensions as $$
declare
  v_q event_questions;
  v_answer text := nullif(trim(p_answer), '');
begin
  select * into v_q from event_questions where id = p_question for update;
  if not found or not is_organizer_editor(v_q.event_id) then raise exception 'not_allowed' using errcode = '42501'; end if;
  update event_questions set answer = v_answer, answered_by = case when v_answer is null then null else auth.uid() end,
         answered_at = case when v_answer is null then null else now() end where id = p_question;
  if v_answer is not null and v_q.answer is null and v_q.author_id <> auth.uid() then
    insert into notifications (recipient_id, kind, payload)
    select v_q.author_id, 'question_answered', jsonb_build_object('event_id', v_q.event_id, 'title', e.title, 'body', left(v_answer, 200))
      from events e where e.id = v_q.event_id;
  end if;
end $$;

create or replace function hide_question(p_question uuid) returns void
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  update event_questions set is_hidden = true where id = p_question and is_organizer_editor(event_id);
  if not found then raise exception 'not_allowed' using errcode = '42501'; end if;
end $$;

create or replace function create_poll(p_event uuid, p_question text, p_options text[], p_closes_at timestamptz default null) returns uuid
language plpgsql security definer set search_path = public, private, extensions as $$
declare
  v_id uuid;
  v_options text[] := (select array_agg(distinct_label order by first_at) from (
    select trim(o) distinct_label, min(ord) first_at from unnest(p_options) with ordinality u(o, ord) where trim(o) <> '' group by trim(o)) x);
begin
  perform require_active();
  if not is_organizer_editor(p_event) then raise exception 'not_allowed' using errcode = '42501'; end if;
  if coalesce(cardinality(v_options), 0) not between 2 and 6 then raise exception 'poll_needs_options' using errcode = 'P0001'; end if;
  insert into polls (event_id, created_by, question, closes_at) values (p_event, auth.uid(), trim(p_question), p_closes_at) returning id into v_id;
  insert into poll_options (poll_id, label, sort) select v_id, o, ord from unnest(v_options) with ordinality u(o, ord);
  return v_id;
end $$;

-- Counts stay hidden until you have voted, so early votes don't steer the rest.
create or replace function event_polls(p_event uuid) returns jsonb
language sql stable security definer set search_path = public, private, extensions as $$
  select case when in_event_community(p_event) then coalesce(jsonb_agg(jsonb_build_object(
      'id', p.id, 'question', p.question, 'closes_at', p.closes_at, 'closed', coalesce(p.closes_at <= now(), false),
      'my_option', s.my_option, 'total', s.total,
      'options', (select jsonb_agg(jsonb_build_object('id', o.id, 'label', o.label,
                    'votes', case when s.my_option is not null or p.closes_at <= now() or is_event_staff(p_event)
                                  then (select count(*) from poll_votes v where v.option_id = o.id) end) order by o.sort)
                    from poll_options o where o.poll_id = p.id)) order by p.created_at desc), '[]'::jsonb) end
    from polls p
    cross join lateral (select (select option_id from poll_votes v where v.poll_id = p.id and v.profile_id = auth.uid()) my_option,
                               (select count(*) from poll_votes v where v.poll_id = p.id) total) s
   where p.event_id = p_event;
$$;

create or replace function vote_poll(p_option uuid) returns void
language plpgsql security definer set search_path = public, private, extensions as $$
declare v_poll polls;
begin
  perform require_active();
  select p.* into v_poll from polls p join poll_options o on o.poll_id = p.id where o.id = p_option;
  if not found or not in_event_community(v_poll.event_id) then raise exception 'not_allowed' using errcode = '42501'; end if;
  if v_poll.closes_at <= now() then raise exception 'poll_closed' using errcode = 'P0001'; end if;
  insert into poll_votes (poll_id, profile_id, option_id) values (v_poll.id, auth.uid(), p_option)
  on conflict (poll_id, profile_id) do update set option_id = excluded.option_id;
end $$;

create or replace function close_poll(p_poll uuid) returns void
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  update polls set closes_at = now() where id = p_poll and is_organizer_editor(event_id);
  if not found then raise exception 'not_allowed' using errcode = '42501'; end if;
end $$;

create or replace function event_feed(p_event uuid)
returns table (id uuid, author_id uuid, author_name text, is_organizer boolean, body text, created_at timestamptz, pinned boolean, likes bigint, liked boolean, comments bigint)
language sql stable security definer set search_path = public, private, extensions as $$
  select p.id, p.author_id, a.full_name,
         exists (select 1 from events e join organizer_members m on m.organizer_id = e.organizer_id where e.id = p.event_id and m.profile_id = p.author_id),
         p.body, p.created_at, p.pinned_at is not null,
         (select count(*) from post_likes l where l.post_id = p.id),
         exists (select 1 from post_likes l where l.post_id = p.id and l.profile_id = auth.uid()),
         (select count(*) from post_comments c where c.post_id = p.id and not c.is_hidden)
    from posts p join profiles a on a.id = p.author_id
   where p.event_id = p_event and (in_event_community(p_event) or is_admin()) and not p.is_hidden and not is_blocked(auth.uid(), p.author_id)
   order by p.pinned_at desc nulls last, p.created_at desc limit 100;
$$;

create or replace function private.require_post_access(p_post uuid) returns uuid
language plpgsql stable security definer set search_path = public, private, extensions as $$
declare v_post posts;
begin
  perform require_active();
  select * into v_post from posts where id = p_post and not is_hidden;
  if not found or not in_event_community(v_post.event_id) or is_blocked(auth.uid(), v_post.author_id) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  return v_post.author_id;
end $$;

create or replace function toggle_post_like(p_post uuid) returns boolean
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  perform require_post_access(p_post);
  delete from post_likes where post_id = p_post and profile_id = auth.uid();
  if found then return false; end if;
  insert into post_likes (post_id, profile_id) values (p_post, auth.uid()) on conflict do nothing;
  return true;
end $$;

create or replace function add_comment(p_post uuid, p_body text) returns uuid
language plpgsql security definer set search_path = public, private, extensions as $$
declare
  v_author uuid := require_post_access(p_post);
  v_id uuid;
begin
  insert into post_comments (post_id, author_id, body) values (p_post, auth.uid(), trim(p_body)) returning id into v_id;
  if v_author <> auth.uid() then
    insert into notifications (recipient_id, kind, payload)
    select v_author, 'post_comment', jsonb_build_object('event_id', p.event_id, 'name', a.full_name, 'body', left(trim(p_body), 200))
      from posts p, profiles a where p.id = p_post and a.id = auth.uid();
  end if;
  return v_id;
end $$;

create or replace function post_comments_list(p_post uuid) returns table (id uuid, author_id uuid, author_name text, body text, created_at timestamptz)
language plpgsql stable security definer set search_path = public, private, extensions as $$
begin
  perform require_post_access(p_post);
  return query select c.id, c.author_id, a.full_name, c.body, c.created_at
    from post_comments c join profiles a on a.id = c.author_id
   where c.post_id = p_post and not c.is_hidden and not is_blocked(auth.uid(), c.author_id)
   order by c.created_at limit 300;
end $$;

create or replace function pin_post(p_post uuid, p_pinned boolean) returns void
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  update posts set pinned_at = case when p_pinned then now() end where id = p_post and is_organizer_editor(event_id);
  if not found then raise exception 'not_allowed' using errcode = '42501'; end if;
end $$;

create or replace function set_conversation_silenced(p_conversation uuid, p_silenced boolean) returns void
language sql security definer set search_path = public, private, extensions as $$
  update conversation_members set silenced = p_silenced where conversation_id = p_conversation and profile_id = auth.uid();
$$;

-- ---------------------------------------------------------------------------
-- 11. Functions: waitlist, reminders and automatic notifications
-- ---------------------------------------------------------------------------
create or replace function join_waitlist(p_event uuid) returns void
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  perform require_active();
  if not exists (select 1 from events where id = p_event and status = 'published' and starts_at > now()) then
    raise exception 'event_not_on_sale' using errcode = 'P0001';
  end if;
  if exists (select 1 from ticket_tiers where event_id = p_event and sold < quantity
              and coalesce(sales_start, now()) <= now() and coalesce(sales_end, 'infinity') > now()) then
    raise exception 'seats_available' using errcode = 'P0001';
  end if;
  insert into waitlist_entries (event_id, profile_id) values (p_event, auth.uid())
  on conflict (event_id, profile_id) do update set notified_at = null, created_at = now() where waitlist_entries.notified_at is not null;
end $$;

-- A sold-out ticket type has seats again: tell the people who have waited longest, three per seat.
create or replace function private.notify_waitlist() returns trigger
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  with next_up as (
    select w.event_id, w.profile_id from waitlist_entries w join events e on e.id = w.event_id
     where w.event_id = new.event_id and w.notified_at is null and e.status = 'published' and e.starts_at > now()
     order by w.created_at limit (new.quantity - new.sold) * 3 for update of w skip locked),
  marked as (
    update waitlist_entries w set notified_at = now() from next_up n
     where w.event_id = n.event_id and w.profile_id = n.profile_id returning w.profile_id)
  insert into notifications (recipient_id, kind, payload)
  select m.profile_id, 'waitlist_open', jsonb_build_object('event_id', new.event_id, 'title', (select title from events where id = new.event_id), 'tier', new.name)
    from marked m;
  return new;
end $$;
create trigger ticket_tiers_waitlist after update on ticket_tiers for each row
  when (old.sold >= old.quantity and new.sold < new.quantity) execute function private.notify_waitlist();

create or replace function private.leave_waitlist_on_booking() returns trigger
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  delete from waitlist_entries where event_id = new.event_id and profile_id = new.holder_id;
  return new;
end $$;
create trigger tickets_leave_waitlist after insert on tickets for each row execute function private.leave_waitlist_on_booking();

create or replace function private.notify_followers() returns trigger
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  insert into notifications (recipient_id, kind, payload)
  select f.profile_id, 'organizer_new_event', jsonb_build_object('event_id', new.id, 'title', new.title, 'starts_at', new.starts_at,
         'organizer', (select name from organizers where id = new.organizer_id))
    from organizer_follows f where f.organizer_id = new.organizer_id;
  return new;
end $$;
create trigger events_notify_followers after update on events for each row
  when (new.status = 'published' and old.status <> 'published' and new.starts_at > now()) execute function private.notify_followers();

-- Run every 10 minutes. reminders_sent makes it safe to run twice.
create or replace function send_event_reminders() returns int
language plpgsql security definer set search_path = public, private, extensions as $$
declare v_n int;
begin
  with due as (
    select distinct e.id event_id, t.holder_id profile_id, 'day_before' kind, e.starts_at, e.title
      from events e join tickets t on t.event_id = e.id and t.status = 'valid'
     where e.status = 'published' and e.starts_at between now() + interval '3 hours' and now() + interval '24 hours'
    union
    select e.id, t.holder_id, 'soon', e.starts_at, e.title
      from events e join tickets t on t.event_id = e.id and t.status = 'valid'
     where e.status = 'published' and e.starts_at between now() and now() + interval '2 hours'
    union
    select e.id, s.profile_id, 'saved', e.starts_at, e.title
      from events e join saved_items s on s.item_type = 'event' and s.item_id = e.id
     where e.status = 'published' and e.starts_at between now() + interval '24 hours' and now() + interval '48 hours'
       and not has_ticket(e.id, s.profile_id)
    union
    select e.id, t.holder_id, 'review', e.starts_at, e.title
      from events e join tickets t on t.event_id = e.id and t.status = 'checked_in'
     where e.status in ('published', 'ended') and e.ends_at between now() - interval '2 days' and now() - interval '2 hours'
       and not exists (select 1 from reviews r where r.event_id = e.id and r.profile_id = t.holder_id)),
  fresh as (
    insert into reminders_sent (event_id, profile_id, kind, starts_at) select event_id, profile_id, kind, starts_at from due
    on conflict do nothing returning event_id, profile_id, kind)
  insert into notifications (recipient_id, kind, payload)
  select f.profile_id, 'reminder_' || f.kind, jsonb_build_object('event_id', f.event_id, 'title', d.title, 'starts_at', d.starts_at)
    from fresh f join due d using (event_id, profile_id, kind);
  get diagnostics v_n = row_count;
  return v_n;
end $$;

-- Respect what each person switched off. Bookings, refunds and changes to an event always come through.
create or replace function private.filter_notification() returns trigger
language plpgsql security definer set search_path = public, private, extensions as $$
declare p notification_preferences;
begin
  select * into p from notification_preferences where profile_id = new.recipient_id;
  if not found then return new; end if;
  if (new.kind = 'announcement' and not p.announcements)
     or (new.kind like 'reminder\_%' and not p.reminders)
     or (new.kind in ('post_comment', 'question_answered', 'connection_request', 'connection_accepted') and not p.social)
     or (new.kind = 'organizer_new_event' and not p.organizers)
     or (new.kind = 'waitlist_open' and not p.waitlist) then
    return null;
  end if;
  return new;
end $$;
create trigger notifications_filter before insert on notifications for each row execute function private.filter_notification();

create or replace function private.notify_review_reply() returns trigger
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  insert into notifications (recipient_id, kind, payload)
  select r.profile_id, 'review_reply', jsonb_build_object('event_id', r.event_id, 'title', e.title, 'body', left(new.body, 200))
    from reviews r join events e on e.id = r.event_id where r.id = new.review_id and r.profile_id <> new.author_id;
  return new;
end $$;
create trigger review_replies_notify after insert on review_replies for each row execute function private.notify_review_reply();

-- ---------------------------------------------------------------------------
-- 12. Functions: you and the people you meet
-- ---------------------------------------------------------------------------
create or replace function my_stats() returns jsonb
language sql stable security definer set search_path = public, private, extensions as $$
  select jsonb_build_object(
    'attended', (select count(distinct event_id) from tickets where holder_id = auth.uid() and status = 'checked_in'),
    'upcoming', (select count(distinct t.event_id) from tickets t join events e on e.id = t.event_id where t.holder_id = auth.uid() and t.status = 'valid' and e.ends_at > now()),
    'connections', (select count(*) from connections where status = 'accepted' and auth.uid() in (requester_id, addressee_id)),
    'cities', (select count(distinct e.city) from tickets t join events e on e.id = t.event_id where t.holder_id = auth.uid() and t.status = 'checked_in'),
    'reviews', (select count(*) from reviews where profile_id = auth.uid()),
    'following', (select count(*) from organizer_follows where profile_id = auth.uid()));
$$;

-- What you and another person have in common. Events only show if they chose to be listed there.
create or replace function person_context(p_person uuid) returns jsonb
language sql stable security definer set search_path = public, private, extensions as $$
  select case when auth.uid() is null or is_blocked(auth.uid(), p_person) then null else jsonb_build_object(
    'events', coalesce((select jsonb_agg(jsonb_build_object('id', e.id, 'title', e.title) order by e.starts_at desc)
                 from event_attendance theirs join event_attendance mine on mine.event_id = theirs.event_id and mine.profile_id = auth.uid()
                 join events e on e.id = theirs.event_id where theirs.profile_id = p_person and theirs.visible_in_directory), '[]'::jsonb),
    'interests', coalesce((select jsonb_agg(i.name order by i.name) from profile_interests a join profile_interests b on b.interest_id = a.interest_id and b.profile_id = auth.uid()
                 join interests i on i.id = a.interest_id where a.profile_id = p_person), '[]'::jsonb),
    'mutual', case when are_connected(auth.uid(), p_person) then (select count(*) from (
        select case when requester_id = auth.uid() then addressee_id else requester_id end o from connections where status = 'accepted' and auth.uid() in (requester_id, addressee_id)
        intersect
        select case when requester_id = p_person then addressee_id else requester_id end from connections where status = 'accepted' and p_person in (requester_id, addressee_id)) x) end) end;
$$;

-- Everything we hold about you, for the "Download my data" button.
create or replace function export_my_data() returns jsonb
language plpgsql stable security definer set search_path = public, private, extensions as $$
declare me uuid := auth.uid();
begin
  if me is null then raise exception 'not_signed_in' using errcode = '28000'; end if;
  return jsonb_build_object(
    'exported_at', now(),
    'profile', (select to_jsonb(p) from profiles p where p.id = me),
    'extras', (select to_jsonb(x) from profile_extras x where x.profile_id = me),
    'sections', (select coalesce(jsonb_agg(jsonb_build_object('kind', s.kind, 'data', s.data, 'visibility', s.visibility)), '[]') from profile_sections s where s.profile_id = me),
    'interests', (select coalesce(jsonb_agg(i.name), '[]') from profile_interests pi join interests i on i.id = pi.interest_id where pi.profile_id = me),
    'orders', (select coalesce(jsonb_agg(jsonb_build_object('id', o.id, 'event', e.title, 'status', o.status, 'total_paise', o.total_paise, 'created_at', o.created_at)), '[]') from orders o join events e on e.id = o.event_id where o.buyer_id = me),
    'tickets', (select coalesce(jsonb_agg(jsonb_build_object('id', t.id, 'event', e.title, 'status', t.status, 'checked_in_at', t.checked_in_at)), '[]') from tickets t join events e on e.id = t.event_id where t.holder_id = me),
    'connections', (select coalesce(jsonb_agg(jsonb_build_object('with', p.full_name, 'status', c.status, 'note', c.note, 'created_at', c.created_at)), '[]') from connections c join profiles p on p.id = case when c.requester_id = me then c.addressee_id else c.requester_id end where me in (c.requester_id, c.addressee_id)),
    'messages_sent', (select coalesce(jsonb_agg(jsonb_build_object('body', m.body, 'created_at', m.created_at) order by m.created_at), '[]') from messages m where m.sender_id = me and m.deleted_at is null),
    'posts', (select coalesce(jsonb_agg(jsonb_build_object('body', p.body, 'created_at', p.created_at)), '[]') from posts p where p.author_id = me),
    'comments', (select coalesce(jsonb_agg(jsonb_build_object('body', c.body, 'created_at', c.created_at)), '[]') from post_comments c where c.author_id = me),
    'questions', (select coalesce(jsonb_agg(jsonb_build_object('body', q.body, 'answer', q.answer, 'created_at', q.created_at)), '[]') from event_questions q where q.author_id = me),
    'reviews', (select coalesce(jsonb_agg(jsonb_build_object('rating', r.rating, 'body', r.body, 'created_at', r.created_at)), '[]') from reviews r where r.profile_id = me),
    'notes', (select coalesce(jsonb_agg(jsonb_build_object('about', p.full_name, 'body', n.body)), '[]') from contact_notes n join profiles p on p.id = n.other_id where n.owner_id = me),
    'help_requests', (select coalesce(jsonb_agg(jsonb_build_object('topic', s.topic, 'body', s.body, 'reply', s.reply, 'created_at', s.created_at)), '[]') from support_requests s where s.profile_id = me));
end $$;

-- close_my_account() marks the profile as deleted; take the rest of the personal data with it.
create or replace function private.wipe_extra_data() returns trigger
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  delete from profile_extras where profile_id = new.id;
  delete from contact_notes where new.id in (owner_id, other_id);
  delete from event_questions where author_id = new.id;
  delete from question_votes where profile_id = new.id;
  delete from poll_votes where profile_id = new.id;
  delete from post_likes where profile_id = new.id;
  delete from post_comments where author_id = new.id;
  delete from message_reactions where profile_id = new.id;
  delete from organizer_follows where profile_id = new.id;
  delete from waitlist_entries where profile_id = new.id;
  delete from reminders_sent where profile_id = new.id;
  delete from notification_preferences where profile_id = new.id;
  delete from support_requests where profile_id = new.id;
  delete from event_feedback where profile_id = new.id;
  return new;
end $$;
create trigger profiles_wipe_extra after update on profiles for each row
  when (new.status = 'deleted' and old.status <> 'deleted') execute function private.wipe_extra_data();

-- ---------------------------------------------------------------------------
-- 13. Functions: organizer tools
-- ---------------------------------------------------------------------------
create or replace function organizer_events(p_organizer uuid)
returns table (id uuid, title text, status event_status, starts_at timestamptz, ends_at timestamptz, city text, review_note text, sold bigint, capacity bigint, revenue_paise bigint, open_questions bigint)
language plpgsql stable security definer set search_path = public, private, extensions as $$
begin
  if not is_org_member(p_organizer) then raise exception 'not_allowed' using errcode = '42501'; end if;
  return query select e.id, e.title, e.status, e.starts_at, e.ends_at, e.city, e.review_note,
      (select count(*) from tickets t where t.event_id = e.id and t.status <> 'cancelled'),
      (select coalesce(sum(tt.quantity), 0)::bigint from ticket_tiers tt where tt.event_id = e.id),
      case when is_organizer_editor(e.id) then (select coalesce(sum(o.subtotal_paise::bigint - o.discount_paise), 0)::bigint from orders o where o.event_id = e.id and o.status = 'paid') end,
      (select count(*) from event_questions q where q.event_id = e.id and q.answer is null and not q.is_hidden)
    from events e where e.organizer_id = p_organizer order by e.starts_at desc limit 200;
end $$;

create or replace function organizer_event_stats(p_event uuid) returns jsonb
language plpgsql stable security definer set search_path = public, private, extensions as $$
begin
  if not is_organizer_editor(p_event) then raise exception 'not_allowed' using errcode = '42501'; end if;
  return jsonb_build_object(
    'views', (select coalesce(sum(views), 0) from event_views where event_id = p_event),
    'saves', (select count(*) from saved_items where item_type = 'event' and item_id = p_event),
    'waitlist', (select count(*) from waitlist_entries where event_id = p_event),
    'sold', (select count(*) from tickets where event_id = p_event and status <> 'cancelled'),
    'checked_in', (select count(*) from tickets where event_id = p_event and status = 'checked_in'),
    'cancelled', (select count(*) from tickets where event_id = p_event and status = 'cancelled'),
    'sales_paise', (select coalesce(sum(subtotal_paise::bigint - discount_paise), 0) from orders where event_id = p_event and status = 'paid'),
    'discounts_paise', (select coalesce(sum(discount_paise::bigint), 0) from orders where event_id = p_event and status = 'paid'),
    'tiers', (select coalesce(jsonb_agg(jsonb_build_object('name', name, 'sold', sold, 'quantity', quantity, 'price_paise', price_paise) order by sort), '[]') from ticket_tiers where event_id = p_event),
    'daily', (select coalesce(jsonb_agg(jsonb_build_object('day', d::date, 'tickets', (select count(*) from tickets t where t.event_id = p_event and t.status <> 'cancelled'
                 and (t.created_at at time zone 'Asia/Kolkata')::date = d::date)) order by d), '[]')
                from generate_series((now() at time zone 'Asia/Kolkata')::date - 13, (now() at time zone 'Asia/Kolkata')::date, interval '1 day') d),
    'feedback', (select jsonb_build_object('count', count(*), 'average', round(avg(score), 1),
                   'comments', coalesce(jsonb_agg(jsonb_build_object('best', best, 'improve', improve)) filter (where coalesce(best, improve) is not null), '[]'))
                   from event_feedback where event_id = p_event));
end $$;

create or replace function event_guest_list(p_event uuid)
returns table (ticket_id uuid, holder text, tier text, status ticket_status, checked_in_at timestamptz, booked_at timestamptz)
language plpgsql stable security definer set search_path = public, private, extensions as $$
begin
  if not is_event_staff(p_event) then raise exception 'not_event_staff' using errcode = '42501'; end if;
  return query select t.id, p.full_name, tt.name, t.status, t.checked_in_at, t.created_at
    from tickets t join profiles p on p.id = t.holder_id join ticket_tiers tt on tt.id = t.tier_id
   where t.event_id = p_event and t.status <> 'cancelled' order by p.full_name, t.created_at;
end $$;

-- A new draft from an old event, with everything moved to the new date.
create or replace function duplicate_event(p_event uuid, p_starts_at timestamptz) returns uuid
language plpgsql security definer set search_path = public, private, extensions as $$
declare
  v_old events;
  v_id uuid := gen_random_uuid();
  v_shift interval;
begin
  perform require_active();
  if not is_organizer_editor(p_event) then raise exception 'not_allowed' using errcode = '42501'; end if;
  if p_starts_at <= now() then raise exception 'starts_in_past' using errcode = 'P0001'; end if;
  select * into v_old from events where id = p_event;
  v_shift := p_starts_at - v_old.starts_at;
  insert into events (id, organizer_id, venue_id, category_id, title, slug, summary, description, cover_url, mode, starts_at, ends_at, timezone, city, refund_policy, community_settings)
  values (v_id, v_old.organizer_id, v_old.venue_id, v_old.category_id, v_old.title, (left(v_old.slug::text, 60) || '-' || left(v_id::text, 6))::citext, v_old.summary, v_old.description,
          v_old.cover_url, v_old.mode, p_starts_at, v_old.ends_at + v_shift, v_old.timezone, v_old.city, v_old.refund_policy, v_old.community_settings);
  insert into ticket_tiers (event_id, name, description, price_paise, quantity, max_per_order, sales_start, sales_end, sort)
  select v_id, name, description, price_paise, quantity, max_per_order, sales_start + v_shift, sales_end + v_shift, sort from ticket_tiers where event_id = p_event;
  insert into event_faqs (event_id, question, answer, sort) select v_id, question, answer, sort from event_faqs where event_id = p_event;
  insert into event_details (event_id, languages, min_age, doors_open_minutes, what_to_bring, dress_code, food, parking, getting_there, accessibility, house_rules)
  select v_id, languages, min_age, doors_open_minutes, what_to_bring, dress_code, food, parking, getting_there, accessibility, house_rules from event_details where event_id = p_event;
  insert into speakers (event_id, profile_id, name, title, bio, photo_url) select v_id, profile_id, name, title, bio, photo_url from speakers where event_id = p_event;
  insert into event_sessions (event_id, title, description, starts_at, ends_at, location)
  select v_id, title, description, starts_at + v_shift, ends_at + v_shift, location from event_sessions where event_id = p_event;
  return v_id;
end $$;

create or replace function team_members(p_organizer uuid) returns table (profile_id uuid, full_name text, username text, role org_role)
language plpgsql stable security definer set search_path = public, private, extensions as $$
begin
  if not is_org_member(p_organizer) then raise exception 'not_allowed' using errcode = '42501'; end if;
  return query select p.id, p.full_name, p.username::text, m.role from organizer_members m join profiles p on p.id = m.profile_id
   where m.organizer_id = p_organizer order by m.role, p.full_name;
end $$;

create or replace function add_team_member(p_organizer uuid, p_username text, p_role org_role) returns void
language plpgsql security definer set search_path = public, private, extensions as $$
declare v_id uuid;
begin
  if not is_org_member(p_organizer, array['owner']::org_role[]) then raise exception 'not_allowed' using errcode = '42501'; end if;
  if p_role = 'owner' then raise exception 'bad_role' using errcode = '22023'; end if;
  select id into v_id from profiles where username = regexp_replace(trim(p_username), '^@', '')::citext and status = 'active';
  if v_id is null then raise exception 'no_such_member' using errcode = 'P0001'; end if;
  if exists (select 1 from organizer_members where organizer_id = p_organizer and profile_id = v_id and role = 'owner') then
    raise exception 'last_owner' using errcode = 'P0001';
  end if;
  insert into organizer_members (organizer_id, profile_id, role) values (p_organizer, v_id, p_role)
  on conflict (organizer_id, profile_id) do update set role = excluded.role;
  insert into notifications (recipient_id, kind, payload)
  values (v_id, 'team_added', jsonb_build_object('organizer', (select name from organizers where id = p_organizer), 'role', p_role));
end $$;

create or replace function remove_team_member(p_organizer uuid, p_profile uuid) returns void
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  -- owners remove others; anyone may leave
  if not is_org_member(p_organizer, array['owner']::org_role[]) and p_profile <> auth.uid() then raise exception 'not_allowed' using errcode = '42501'; end if;
  perform 1 from organizer_members where organizer_id = p_organizer for update;
  if exists (select 1 from organizer_members where organizer_id = p_organizer and profile_id = p_profile and role = 'owner')
     and (select count(*) from organizer_members where organizer_id = p_organizer and role = 'owner') = 1 then
    raise exception 'last_owner' using errcode = 'P0001';
  end if;
  delete from organizer_members where organizer_id = p_organizer and profile_id = p_profile;
end $$;

create or replace function event_reviews(p_event uuid)
returns table (id uuid, profile_id uuid, name text, rating int, body text, created_at timestamptz, reply text, reply_at timestamptz)
language sql stable security definer set search_path = public, private, extensions as $$
  select r.id, r.profile_id, case when p.status = 'active' then split_part(p.full_name, ' ', 1) else 'A member' end, r.rating, r.body, r.created_at, y.body, y.created_at
    from reviews r join profiles p on p.id = r.profile_id left join review_replies y on y.review_id = r.id
   where r.event_id = p_event and event_visible(p_event) and not r.is_hidden order by r.created_at desc limit 100;
$$;

-- ---------------------------------------------------------------------------
-- 14. Functions: help desk and admin
-- ---------------------------------------------------------------------------
create or replace function answer_support(p_request uuid, p_reply text, p_close boolean default false) returns void
language plpgsql security definer set search_path = public, private, extensions as $$
declare v_req support_requests;
begin
  if not is_admin(array['super_admin', 'support', 'moderator', 'finance']::admin_role[]) then raise exception 'not_allowed' using errcode = '42501'; end if;
  if not p_close and coalesce(trim(p_reply), '') = '' then raise exception 'reason_required' using errcode = 'P0001'; end if;
  update support_requests set reply = coalesce(nullif(trim(p_reply), ''), reply), replied_by = auth.uid(), replied_at = now(),
         status = case when p_close then 'closed' else 'answered' end
   where id = p_request returning * into v_req;
  if not found then raise exception 'not_found' using errcode = 'P0002'; end if;
  if coalesce(trim(p_reply), '') <> '' then
    insert into notifications (recipient_id, kind, payload) values (v_req.profile_id, 'support_reply', jsonb_build_object('request_id', v_req.id, 'body', left(trim(p_reply), 200)));
  end if;
  insert into audit_logs (actor_id, action, target_type, target_id) values (auth.uid(), 'ANSWER_SUPPORT', 'support_requests', p_request::text);
end $$;

create or replace function admin_support_requests(p_open_only boolean default true)
returns table (id uuid, topic text, body text, status text, reply text, order_id uuid, app_version text, created_at timestamptz, profile_id uuid, name text, username text)
language plpgsql stable security definer set search_path = public, private, extensions as $$
begin
  if not is_admin(array['super_admin', 'support', 'moderator', 'finance']::admin_role[]) then raise exception 'not_allowed' using errcode = '42501'; end if;
  return query select s.id, s.topic, s.body, s.status, s.reply, s.order_id, s.app_version, s.created_at, p.id, p.full_name, p.username::text
    from support_requests s join profiles p on p.id = s.profile_id
   where not p_open_only or s.status = 'open'
   order by (s.topic = 'safety') desc, s.created_at limit 200;
end $$;

create or replace function admin_person(p_profile uuid) returns jsonb
language plpgsql stable security definer set search_path = public, private, extensions as $$
begin
  if not is_admin(array['super_admin', 'support', 'moderator']::admin_role[]) then raise exception 'not_allowed' using errcode = '42501'; end if;
  return (select jsonb_build_object('joined', p.created_at, 'status', p.status,
    'orders', (select count(*) from orders o where o.buyer_id = p.id and o.status in ('paid', 'refunded', 'partially_refunded')),
    'tickets', (select count(*) from tickets t where t.holder_id = p.id and t.status <> 'cancelled'),
    'connections', (select count(*) from connections c where c.status = 'accepted' and p.id in (c.requester_id, c.addressee_id)),
    'reports_against', (select count(*) from reports r where (r.target_type = 'profile' and r.target_id = p.id)
        or (r.target_type = 'message' and r.target_id in (select m.id from messages m where m.sender_id = p.id))
        or (r.target_type = 'post' and r.target_id in (select x.id from posts x where x.author_id = p.id))),
    'reports_made', (select count(*) from reports r where r.reporter_id = p.id),
    'blocked_by', (select count(*) from blocks b where b.blocked_id = p.id),
    'help_requests', (select count(*) from support_requests s where s.profile_id = p.id)) from profiles p where p.id = p_profile);
end $$;

create or replace function admin_growth(p_days int default 30) returns table (day date, members bigint, tickets bigint, sales_paise bigint)
language plpgsql stable security definer set search_path = public, private, extensions as $$
declare v_today date := (now() at time zone 'Asia/Kolkata')::date;
begin
  if not is_admin() then raise exception 'not_allowed' using errcode = '42501'; end if;
  return query select d::date,
      (select count(*) from profiles p where (p.created_at at time zone 'Asia/Kolkata')::date = d::date),
      (select count(*) from tickets t where t.status <> 'cancelled' and (t.created_at at time zone 'Asia/Kolkata')::date = d::date),
      (select coalesce(sum(o.total_paise::bigint), 0)::bigint from orders o where o.status in ('paid', 'partially_refunded') and (o.paid_at at time zone 'Asia/Kolkata')::date = d::date)
    from generate_series(v_today - least(greatest(p_days, 1), 90) + 1, v_today, interval '1 day') d;
end $$;

-- Reported questions and comments can be read and hidden like posts.
create or replace function private.snapshot_report() returns trigger
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  new.snapshot := left(case new.target_type::text
    when 'message' then (select body from messages where id = new.target_id)
    when 'post' then (select body from posts where id = new.target_id)
    when 'review' then (select body from reviews where id = new.target_id)
    when 'question' then (select body from event_questions where id = new.target_id)
    when 'comment' then (select body from post_comments where id = new.target_id)
    when 'profile' then (select concat_ws(' · ', full_name, '@' || username::text, headline, bio) from profiles where id = new.target_id)
    when 'event' then (select concat_ws(' · ', title, summary) from events where id = new.target_id)
    when 'organizer' then (select name from organizers where id = new.target_id)
  end, 2000);
  return new;
end $$;

create or replace function hide_content(p_type report_target, p_id uuid) returns void
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  if not is_admin(array['super_admin', 'moderator']::admin_role[]) then raise exception 'not_allowed' using errcode = '42501'; end if;
  case p_type::text
    when 'post' then update posts set is_hidden = true where id = p_id;
    when 'review' then update reviews set is_hidden = true where id = p_id;
    when 'question' then update event_questions set is_hidden = true where id = p_id;
    when 'comment' then update post_comments set is_hidden = true where id = p_id;
    when 'message' then update messages set deleted_at = coalesce(deleted_at, now()), body = 'Message deleted', attachments = '[]'::jsonb where id = p_id;
    else raise exception 'cannot_hide' using errcode = '22023';
  end case;
  insert into audit_logs (actor_id, action, target_type, target_id) values (auth.uid(), 'HIDE', p_type::text, p_id::text);
end $$;

-- ---------------------------------------------------------------------------
-- 15. Function grants
-- ---------------------------------------------------------------------------
do $$
declare
  f record;
  v_public text[] := array['event_social', 'log_event_view', 'discover_counts', 'organizer_page', 'event_questions_list', 'event_reviews'];
  v_members text[] := array['recommended_events', 'my_followed_organizers', 'ask_question', 'toggle_question_vote', 'answer_question', 'hide_question',
    'create_poll', 'event_polls', 'vote_poll', 'close_poll', 'event_feed', 'toggle_post_like', 'add_comment', 'post_comments_list', 'pin_post',
    'set_conversation_silenced', 'join_waitlist', 'my_stats', 'person_context', 'export_my_data', 'organizer_events', 'organizer_event_stats',
    'event_guest_list', 'duplicate_event', 'team_members', 'add_team_member', 'remove_team_member', 'answer_support', 'admin_support_requests',
    'admin_person', 'admin_growth'];
begin
  for f in select p.oid::regprocedure sig, p.proname, n.nspname from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where (n.nspname = 'public' and p.proname = any (v_public || v_members || array['send_event_reminders']))
               or (n.nspname = 'private' and p.proname in ('is_organizer_editor', 'event_visible', 'in_event_community', 'require_active', 'limit_rows',
                   'require_post_access', 'notify_waitlist', 'leave_waitlist_on_booking', 'notify_followers', 'filter_notification', 'notify_review_reply', 'wipe_extra_data'))
  loop
    execute format('revoke execute on function %s from public, anon, authenticated', f.sig);
    if f.nspname = 'public' and f.proname = any (v_public) then execute format('grant execute on function %s to anon, authenticated', f.sig);
    elsif f.nspname = 'public' and f.proname = any (v_members) then execute format('grant execute on function %s to authenticated', f.sig);
    elsif f.nspname = 'private' and f.proname in ('is_organizer_editor', 'event_visible', 'in_event_community') then
      execute format('grant execute on function %s to anon, authenticated', f.sig); -- used inside policies
    end if;
  end loop;
end $$;
grant execute on function send_event_reminders() to service_role;

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime')
     and not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'message_reactions') then
    alter publication supabase_realtime add table public.message_reactions;
  end if;
end $$;
