-- Sample data for local development and staging. Never run on production.
-- Users: Asha (organizer owner), Ravi (attendee), Meera (attendee), Admin.

insert into auth.users (id, email, phone) values
  ('00000000-0000-0000-0000-0000000000a1', 'asha@example.com', '+919800000001'),
  ('00000000-0000-0000-0000-0000000000b2', 'ravi@example.com', '+919800000002'),
  ('00000000-0000-0000-0000-0000000000c3', 'meera@example.com', '+919800000003'),
  ('00000000-0000-0000-0000-0000000000d4', 'admin@example.com', '+919800000004')
on conflict do nothing;

insert into profiles (id, username, full_name, date_of_birth, city, headline, discoverable) values
  ('00000000-0000-0000-0000-0000000000a1', 'asha', 'Asha Rao', '1990-04-12', 'Bengaluru', 'Community builder', true),
  ('00000000-0000-0000-0000-0000000000b2', 'ravi', 'Ravi Kumar', '1996-08-30', 'Bengaluru', 'Product designer', false),
  ('00000000-0000-0000-0000-0000000000c3', 'meera', 'Meera Iyer', '1994-01-05', 'Bengaluru', 'Founder, fintech', false),
  ('00000000-0000-0000-0000-0000000000d4', 'bigshor_admin', 'BIGSHOR Admin', '1988-02-02', 'Hyderabad', null, false);

insert into profile_sections (profile_id, kind, data, visibility) values
  ('00000000-0000-0000-0000-0000000000b2', 'work', '{"items":[{"company":"Acme","title":"Product designer","from":"2022-01"}]}', 'event_attendees'),
  ('00000000-0000-0000-0000-0000000000c3', 'work', '{"items":[{"company":"PayLite","title":"Founder","from":"2023-06"}]}', 'connections');

insert into admin_users (profile_id, role) values ('00000000-0000-0000-0000-0000000000d4', 'super_admin');

insert into interests (name, category) values
  ('Startups', 'Professional'), ('Design', 'Professional'), ('Stand-up comedy', 'Entertainment'),
  ('Live music', 'Entertainment'), ('Trekking', 'Outdoors'), ('Cricket', 'Sports')
on conflict (name) do nothing;

insert into categories (name, slug, sort) values
  ('Concerts', 'concerts', 1), ('Comedy', 'comedy', 2), ('Business', 'business', 3),
  ('Workshops', 'workshops', 4), ('Meetups', 'meetups', 5), ('Sports', 'sports', 6),
  ('Outdoors', 'outdoors', 7), ('Exhibitions', 'exhibitions', 8)
on conflict (slug) do nothing;

insert into organizers (id, name, slug, kind, kyc_status, created_by, payout_hold_days) values
  ('00000000-0000-0000-0000-00000000f001', 'Bangalore Builders', 'bangalore-builders', 'community', 'verified',
   '00000000-0000-0000-0000-0000000000a1', 3);
insert into organizer_members (organizer_id, profile_id, role) values
  ('00000000-0000-0000-0000-00000000f001', '00000000-0000-0000-0000-0000000000a1', 'owner');

insert into venues (id, name, address, city, latitude, longitude, capacity) values
  ('00000000-0000-0000-0000-00000000e001', 'The Hangar', '100 Feet Rd, Indiranagar', 'Bengaluru', 12.9719, 77.6412, 200);

insert into events (id, organizer_id, venue_id, category_id, title, slug, summary, starts_at, ends_at, city, status, published_at) values
  ('00000000-0000-0000-0000-00000000e101', '00000000-0000-0000-0000-00000000f001', '00000000-0000-0000-0000-00000000e001',
   (select id from categories where slug = 'business'), 'Startup Mixer: Product Night', 'startup-mixer-product-night',
   'Meet founders, designers and PMs over short talks and open networking.',
   now() + interval '10 days', now() + interval '10 days 4 hours', 'Bengaluru', 'published', now()),
  ('00000000-0000-0000-0000-00000000e102', '00000000-0000-0000-0000-00000000f001', '00000000-0000-0000-0000-00000000e001',
   (select id from categories where slug = 'comedy'), 'Open Mic Comedy Night', 'open-mic-comedy-night',
   'Ten new comics, ten minutes each.',
   now() + interval '3 days', now() + interval '3 days 3 hours', 'Bengaluru', 'published', now()),
  ('00000000-0000-0000-0000-00000000e103', '00000000-0000-0000-0000-00000000f001', '00000000-0000-0000-0000-00000000e001',
   (select id from categories where slug = 'meetups'), 'BIGSHOR Community Meetup (free)', 'bigshor-community-meetup',
   'A free evening to meet other early BIGSHOR members. Book a free ticket to try the app.',
   now() + interval '14 days', now() + interval '14 days 3 hours', 'Bengaluru', 'published', now());

insert into ticket_tiers (id, event_id, name, price_paise, quantity, max_per_order, sort) values
  ('00000000-0000-0000-0000-00000000a101', '00000000-0000-0000-0000-00000000e101', 'Early bird', 49900, 50, 4, 1),
  ('00000000-0000-0000-0000-00000000a102', '00000000-0000-0000-0000-00000000e101', 'Regular', 79900, 150, 4, 2),
  ('00000000-0000-0000-0000-00000000a201', '00000000-0000-0000-0000-00000000e102', 'Entry', 29900, 2, 2, 1),
  ('00000000-0000-0000-0000-00000000a301', '00000000-0000-0000-0000-00000000e103', 'Free entry', 0, 500, 2, 1);

insert into promo_codes (event_id, code, kind, value, max_uses) values
  ('00000000-0000-0000-0000-00000000e101', 'BUILDERS20', 'percent', 20, 100);

insert into speakers (event_id, name, title) values
  ('00000000-0000-0000-0000-00000000e101', 'Asha Rao', 'Host, Bangalore Builders');

insert into news_articles (external_id, title, summary, url, published_at, tags) values
  ('wp-1', 'Bengaluru''s weekend lineup', 'Comedy, gigs and a startup mixer.', 'https://news.bigshor.com/weekend-lineup', now() - interval '1 day', '{events,bengaluru}');
