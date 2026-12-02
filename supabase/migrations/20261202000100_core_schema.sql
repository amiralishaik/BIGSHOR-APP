-- BIGSHOR core schema (MVP).
-- Money is stored as integer paise. Every table has row-level security on.
-- Location columns and geo search live in the next migration (needs PostGIS).

create extension if not exists pg_trgm;
create extension if not exists citext;

-- ---------------------------------------------------------------------------
-- Enums
-- ---------------------------------------------------------------------------
create type visibility_level as enum ('public', 'connections', 'event_attendees', 'only_me');
create type account_status as enum ('active', 'suspended', 'banned', 'deleted');
create type kyc_status as enum ('not_started', 'pending', 'verified', 'rejected');
create type org_role as enum ('owner', 'manager', 'scanner');
create type admin_role as enum ('super_admin', 'moderator', 'finance', 'support');
create type event_status as enum ('draft', 'in_review', 'published', 'cancelled', 'ended');
create type event_mode as enum ('offline', 'online');
create type order_status as enum ('pending', 'paid', 'failed', 'expired', 'refunded', 'partially_refunded', 'needs_refund');
create type ticket_status as enum ('valid', 'checked_in', 'cancelled');
create type refund_status as enum ('requested', 'processing', 'processed', 'failed');
create type payout_status as enum ('scheduled', 'on_hold', 'processing', 'paid', 'failed');
create type connection_status as enum ('pending', 'accepted', 'declined');
create type conversation_type as enum ('direct', 'event_group');
create type report_status as enum ('open', 'actioned', 'dismissed');
create type report_target as enum ('profile', 'message', 'post', 'event', 'review', 'organizer');
create type discount_type as enum ('percent', 'flat');

-- ---------------------------------------------------------------------------
-- Shared helpers
-- ---------------------------------------------------------------------------
create or replace function set_updated_at() returns trigger
language plpgsql as $$
begin
  new.updated_at := now();
  return new;
end $$;

-- ---------------------------------------------------------------------------
-- People
-- ---------------------------------------------------------------------------
create table profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  username citext unique not null check (username ~ '^[a-zA-Z0-9_.]{3,30}$'),
  full_name text not null check (char_length(full_name) between 1 and 80),
  date_of_birth date not null check (date_of_birth <= (current_date - interval '18 years')),
  city text,
  bio text check (char_length(bio) <= 500),
  headline text check (char_length(headline) <= 120),
  avatar_url text,
  is_verified boolean not null default false,
  status account_status not null default 'active',
  -- privacy
  discoverable boolean not null default true,
  default_attendee_visibility boolean not null default false,
  marketing_consent boolean not null default false,
  consented_terms_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create trigger profiles_updated before update on profiles for each row execute function set_updated_at();

-- personal / work / education / skills, each with its own visibility
create table profile_sections (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references profiles (id) on delete cascade,
  kind text not null check (kind in ('personal', 'work', 'education', 'skills', 'achievements')),
  data jsonb not null default '{}'::jsonb,
  visibility visibility_level not null default 'connections',
  sort int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index on profile_sections (profile_id);
create trigger profile_sections_updated before update on profile_sections for each row execute function set_updated_at();

create table interests (
  id serial primary key,
  name text unique not null,
  category text not null
);

create table profile_interests (
  profile_id uuid references profiles (id) on delete cascade,
  interest_id int references interests (id) on delete cascade,
  primary key (profile_id, interest_id)
);

create table admin_users (
  profile_id uuid primary key references profiles (id) on delete cascade,
  role admin_role not null,
  created_at timestamptz not null default now()
);

-- ---------------------------------------------------------------------------
-- Organizers
-- ---------------------------------------------------------------------------
create table organizers (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug citext unique not null,
  kind text not null default 'individual' check (kind in ('individual', 'company', 'venue', 'community')),
  description text,
  logo_url text,
  -- KYC values are stored encrypted by the onboarding Edge Function (Supabase Vault); only the last 4 shown here.
  pan_last4 text,
  gstin text,
  kyc_status kyc_status not null default 'not_started',
  kyc_note text,
  razorpay_account_id text,
  commission_bps int, -- per-organizer override; null = platform default
  payout_hold_days int not null default 7,
  created_by uuid not null references profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create trigger organizers_updated before update on organizers for each row execute function set_updated_at();

create table organizer_members (
  organizer_id uuid references organizers (id) on delete cascade,
  profile_id uuid references profiles (id) on delete cascade,
  role org_role not null,
  primary key (organizer_id, profile_id)
);
create index on organizer_members (profile_id);

-- ---------------------------------------------------------------------------
-- Events
-- ---------------------------------------------------------------------------
create table categories (
  id serial primary key,
  name text not null,
  slug citext unique not null,
  parent_id int references categories (id),
  sort int not null default 0
);

create table venues (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  address text not null,
  city text not null,
  latitude double precision check (latitude between -90 and 90),
  longitude double precision check (longitude between -180 and 180),
  capacity int,
  accessibility_notes text,
  created_at timestamptz not null default now()
);

create table events (
  id uuid primary key default gen_random_uuid(),
  organizer_id uuid not null references organizers (id),
  venue_id uuid references venues (id),
  category_id int references categories (id),
  title text not null check (char_length(title) between 3 and 140),
  slug citext unique not null,
  summary text check (char_length(summary) <= 280),
  description text,
  cover_url text,
  mode event_mode not null default 'offline',
  online_url text, -- only shown to ticket holders, see event_online_link()
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  timezone text not null default 'Asia/Kolkata',
  city text,
  status event_status not null default 'draft',
  is_featured boolean not null default false,
  refund_policy jsonb not null default '{"windows":[{"hours_before":168,"percent":100},{"hours_before":24,"percent":50}]}'::jsonb,
  community_settings jsonb not null default '{"attendee_list":true,"networking_opens":"on_booking","networking_closes_days_after":30,"chat":"open"}'::jsonb,
  published_at timestamptz,
  cancelled_reason text,
  search tsvector generated always as (
    setweight(to_tsvector('simple', coalesce(title, '')), 'A') ||
    setweight(to_tsvector('simple', coalesce(summary, '')), 'B') ||
    setweight(to_tsvector('simple', coalesce(city, '')), 'C')
  ) stored,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (ends_at > starts_at),
  check (mode = 'online' or venue_id is not null or status = 'draft')
);
create index on events (status, starts_at);
create index on events (organizer_id);
create index on events using gin (search);
create index on events using gin (title gin_trgm_ops);
create trigger events_updated before update on events for each row execute function set_updated_at();

create table speakers (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references events (id) on delete cascade,
  profile_id uuid references profiles (id), -- optional link to a BIGSHOR profile
  name text not null,
  title text,
  bio text,
  photo_url text
);
create index on speakers (event_id);

create table event_sessions (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references events (id) on delete cascade,
  title text not null,
  description text,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  location text,
  speaker_ids uuid[] not null default '{}'
);
create index on event_sessions (event_id, starts_at);

create table ticket_tiers (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references events (id) on delete cascade,
  name text not null,
  description text,
  price_paise int not null check (price_paise >= 0),
  quantity int not null check (quantity >= 0),
  sold int not null default 0 check (sold >= 0), -- includes tickets on hold
  max_per_order int not null default 10 check (max_per_order between 1 and 50),
  sales_start timestamptz,
  sales_end timestamptz,
  sort int not null default 0,
  check (sold <= quantity)
);
create index on ticket_tiers (event_id);

create table promo_codes (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references events (id) on delete cascade,
  code citext not null,
  kind discount_type not null,
  value int not null check (value > 0), -- percent (1-100) or paise
  max_uses int,
  used int not null default 0,
  valid_until timestamptz,
  unique (event_id, code),
  check (kind <> 'percent' or value <= 100),
  check (max_uses is null or used <= max_uses)
);

-- ---------------------------------------------------------------------------
-- Orders, tickets, money
-- ---------------------------------------------------------------------------
create table orders (
  id uuid primary key default gen_random_uuid(),
  buyer_id uuid not null references profiles (id),
  event_id uuid not null references events (id),
  status order_status not null default 'pending',
  currency char(3) not null default 'INR',
  subtotal_paise int not null,
  discount_paise int not null default 0,
  convenience_fee_paise int not null default 0,
  fee_tax_paise int not null default 0,
  total_paise int not null,
  promo_code_id uuid references promo_codes (id),
  razorpay_order_id text unique,
  hold_expires_at timestamptz not null,
  paid_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (total_paise = subtotal_paise - discount_paise + convenience_fee_paise + fee_tax_paise)
);
create index on orders (buyer_id, created_at desc);
create index on orders (event_id);
create index on orders (status, hold_expires_at) where status = 'pending';
create trigger orders_updated before update on orders for each row execute function set_updated_at();

create table order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references orders (id) on delete cascade,
  tier_id uuid not null references ticket_tiers (id),
  quantity int not null check (quantity > 0),
  unit_price_paise int not null
);
create index on order_items (order_id);

create table tickets (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references orders (id),
  event_id uuid not null references events (id),
  tier_id uuid not null references ticket_tiers (id),
  holder_id uuid not null references profiles (id),
  status ticket_status not null default 'valid',
  checked_in_at timestamptz,
  checked_in_by uuid references profiles (id),
  created_at timestamptz not null default now()
);
create index on tickets (holder_id);
create index on tickets (event_id, status);

create table payments (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references orders (id),
  razorpay_payment_id text unique not null,
  amount_paise int not null,
  method text,
  status text not null,
  raw jsonb not null,
  created_at timestamptz not null default now()
);
create index on payments (order_id);

create table refunds (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references orders (id),
  amount_paise int not null check (amount_paise > 0),
  reason text not null,
  status refund_status not null default 'requested',
  razorpay_refund_id text unique,
  initiated_by uuid references profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index on refunds (order_id);
create trigger refunds_updated before update on refunds for each row execute function set_updated_at();

create table payouts (
  id uuid primary key default gen_random_uuid(),
  organizer_id uuid not null references organizers (id),
  event_id uuid not null references events (id),
  gross_paise int not null,
  commission_paise int not null,
  refunds_paise int not null default 0,
  tds_paise int not null default 0,
  net_paise int not null,
  status payout_status not null default 'scheduled',
  release_after timestamptz not null,
  razorpay_transfer_id text unique,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (organizer_id, event_id)
);
create trigger payouts_updated before update on payouts for each row execute function set_updated_at();

-- ---------------------------------------------------------------------------
-- Networking
-- ---------------------------------------------------------------------------
create table event_attendance (
  event_id uuid references events (id) on delete cascade,
  profile_id uuid references profiles (id) on delete cascade,
  visible_in_directory boolean not null default false,
  show_sections text[] not null default '{personal}', -- which profile sections attendees see
  created_at timestamptz not null default now(),
  primary key (event_id, profile_id)
);
create index on event_attendance (profile_id);

create table connections (
  id uuid primary key default gen_random_uuid(),
  requester_id uuid not null references profiles (id) on delete cascade,
  addressee_id uuid not null references profiles (id) on delete cascade,
  status connection_status not null default 'pending',
  context_event_id uuid references events (id),
  note text check (char_length(note) <= 300),
  responded_at timestamptz,
  created_at timestamptz not null default now(),
  check (requester_id <> addressee_id)
);
-- one connection per pair, whichever direction
create unique index connections_pair on connections (least(requester_id, addressee_id), greatest(requester_id, addressee_id));
create index on connections (addressee_id, status);

create table blocks (
  blocker_id uuid references profiles (id) on delete cascade,
  blocked_id uuid references profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker_id, blocked_id),
  check (blocker_id <> blocked_id)
);
create index on blocks (blocked_id);

create table conversations (
  id uuid primary key default gen_random_uuid(),
  kind conversation_type not null,
  event_id uuid references events (id) on delete cascade,
  direct_key text unique, -- 'uuidA:uuidB' sorted, for direct chats
  created_at timestamptz not null default now(),
  check ((kind = 'event_group') = (event_id is not null))
);
create unique index on conversations (event_id) where kind = 'event_group';

create table conversation_members (
  conversation_id uuid references conversations (id) on delete cascade,
  profile_id uuid references profiles (id) on delete cascade,
  role text not null default 'member' check (role in ('member', 'moderator')),
  muted boolean not null default false,
  last_read_at timestamptz,
  primary key (conversation_id, profile_id)
);
create index on conversation_members (profile_id);

create table messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references conversations (id) on delete cascade,
  sender_id uuid not null references profiles (id),
  body text not null check (char_length(body) between 1 and 4000),
  attachments jsonb not null default '[]'::jsonb,
  deleted_at timestamptz,
  created_at timestamptz not null default now()
);
create index on messages (conversation_id, created_at desc);

create table posts (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references profiles (id) on delete cascade,
  event_id uuid references events (id) on delete cascade, -- MVP: event feeds only
  body text check (char_length(body) <= 3000),
  media jsonb not null default '[]'::jsonb,
  is_hidden boolean not null default false,
  created_at timestamptz not null default now()
);
create index on posts (event_id, created_at desc);

create table announcements (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references events (id) on delete cascade,
  author_id uuid not null references profiles (id),
  title text not null,
  body text not null,
  pushed_at timestamptz,
  created_at timestamptz not null default now()
);
create index on announcements (event_id, created_at desc);

create table reviews (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references events (id) on delete cascade,
  profile_id uuid not null references profiles (id) on delete cascade,
  rating int not null check (rating between 1 and 5),
  body text check (char_length(body) <= 2000),
  is_hidden boolean not null default false,
  created_at timestamptz not null default now(),
  unique (event_id, profile_id)
);

-- ---------------------------------------------------------------------------
-- Safety, notifications, content, platform
-- ---------------------------------------------------------------------------
create table reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references profiles (id),
  target_type report_target not null,
  target_id uuid not null,
  reason text not null,
  details text,
  severity int not null default 2 check (severity between 1 and 3), -- 1 = safety, handle first
  status report_status not null default 'open',
  moderator_id uuid references profiles (id),
  action_taken text,
  created_at timestamptz not null default now(),
  resolved_at timestamptz
);
create index on reports (status, severity, created_at);

create table notifications (
  id uuid primary key default gen_random_uuid(),
  recipient_id uuid not null references profiles (id) on delete cascade,
  kind text not null,
  payload jsonb not null default '{}'::jsonb,
  read_at timestamptz,
  created_at timestamptz not null default now()
);
create index on notifications (recipient_id, created_at desc);

create table device_tokens (
  token text primary key,
  profile_id uuid not null references profiles (id) on delete cascade,
  platform text not null check (platform in ('android', 'ios', 'web')),
  updated_at timestamptz not null default now()
);

create table news_articles (
  id uuid primary key default gen_random_uuid(),
  external_id text unique not null,
  title text not null,
  summary text,
  url text not null,
  image_url text,
  tags text[] not null default '{}',
  published_at timestamptz not null,
  created_at timestamptz not null default now()
);
create index on news_articles (published_at desc);

create table saved_items (
  profile_id uuid references profiles (id) on delete cascade,
  item_type text check (item_type in ('event', 'article')),
  item_id uuid,
  created_at timestamptz not null default now(),
  primary key (profile_id, item_type, item_id)
);

create table platform_settings (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default now(),
  updated_by uuid references profiles (id)
);

insert into platform_settings (key, value) values
  ('commission_bps', '800'),               -- 8% of ticket price
  ('convenience_fee_bps', '250'),          -- 2.5% charged to the buyer
  ('convenience_fee_tax_bps', '1800'),     -- 18% GST on the fee
  ('hold_minutes', '10'),
  ('payout_tds_bps', '10'),                -- 0.1% TDS under section 194-O; confirm with your CA
  ('min_app_version', '"1.0.0"'),
  ('features', '{"meetings":false,"polls":false,"seat_maps":false,"communities":false}');

create table audit_logs (
  id bigint generated always as identity primary key,
  actor_id uuid references profiles (id),
  action text not null,
  target_type text,
  target_id text,
  before jsonb,
  after jsonb,
  created_at timestamptz not null default now()
);
create index on audit_logs (created_at desc);
