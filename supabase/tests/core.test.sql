-- Core behaviour tests: run with scripts/test-db.sh (plain Postgres + seed data).
-- Each block acts as one user, like the app would, and fails loudly if a rule is broken.
\set ON_ERROR_STOP on
\set asha  '00000000-0000-0000-0000-0000000000a1'
\set ravi  '00000000-0000-0000-0000-0000000000b2'
\set meera '00000000-0000-0000-0000-0000000000c3'

create or replace function pg_temp.act_as(who uuid) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', coalesce(who::text, ''), false);
  if who is null then execute 'set role anon'; else execute 'set role authenticated'; end if;
end $$;

create or replace function pg_temp.expect_error(sql text, code_like text) returns void language plpgsql as $$
begin
  execute sql;
  raise exception 'expected error % but statement succeeded: %', code_like, sql;
exception when others then
  if sqlerrm not like '%' || code_like || '%' then
    raise exception 'expected error % but got: %', code_like, sqlerrm;
  end if;
end $$;

-- 1. Under-18 sign-ups are rejected
select pg_temp.expect_error($$insert into profiles (id, username, full_name, date_of_birth) values (gen_random_uuid(), 'kid', 'Kid', current_date - interval '17 years')$$, 'violates');
\echo 'ok 1 - under-18 profile rejected'

-- 2. Ravi books 2 early-bird tickets with a promo code
select pg_temp.act_as(:'ravi');
create temp table t_order as
  select * from create_order_with_hold('00000000-0000-0000-0000-00000000e101',
    '[{"tier_id":"00000000-0000-0000-0000-00000000a101","quantity":2}]', 'builders20');
reset role;
do $$
declare o record;
begin
  select * into o from t_order;
  assert o.status = 'pending', 'order should be pending';
  assert o.subtotal_paise = 99800, 'subtotal 2 x 499';
  assert o.discount_paise = 19960, '20% discount';
  assert o.convenience_fee_paise = 1996, '2.5% fee on 798.40';
  assert o.fee_tax_paise = 359, '18% GST on the fee';
  assert o.total_paise = 99800 - 19960 + 1996 + 359, 'total adds up';
  assert (select sold from ticket_tiers where id = '00000000-0000-0000-0000-00000000a101') = 2, 'stock held';
end $$;
\echo 'ok 2 - hold reserves stock and prices the order with promo, fee and GST'

-- 3. Meera cannot see Ravi's order
select pg_temp.act_as(:'meera');
do $$ begin assert (select count(*) from orders) = 0, 'meera must not see other orders'; end $$;
reset role;
\echo 'ok 3 - orders are private to the buyer'

-- 4. Payment webhook settles the order; a second delivery changes nothing
update orders set razorpay_order_id = 'order_TEST1' where id = (select id from t_order);
select total_paise as t1 from t_order \gset
set role service_role;
select settle_payment('order_TEST1', 'pay_TEST1', :t1, 'upi', '{}'::jsonb);
select settle_payment('order_TEST1', 'pay_TEST1', :t1, 'upi', '{}'::jsonb);
reset role;
do $$ begin
  assert (select status from orders where razorpay_order_id = 'order_TEST1') = 'paid', 'paid';
  assert (select count(*) from tickets where order_id = (select id from t_order)) = 2, 'exactly 2 tickets after 2 webhooks';
  assert (select count(*) from payments where razorpay_payment_id = 'pay_TEST1') = 1, 'one payment row';
  assert exists (select 1 from conversation_members cm join conversations c on c.id = cm.conversation_id
                 where c.event_id = '00000000-0000-0000-0000-00000000e101' and cm.profile_id = '00000000-0000-0000-0000-0000000000b2'), 'joined event chat';
end $$;
\echo 'ok 4 - webhook is idempotent and issues tickets once'

-- 5. Wrong amount is never accepted as paid
select pg_temp.act_as(:'meera');
create temp table t_order2 as
  select * from create_order_with_hold('00000000-0000-0000-0000-00000000e101', '[{"tier_id":"00000000-0000-0000-0000-00000000a102","quantity":1}]');
reset role;
update orders set razorpay_order_id = 'order_TEST2' where id = (select id from t_order2);
set role service_role;
select settle_payment('order_TEST2', 'pay_TEST2', 100, 'card', '{}'::jsonb);
reset role;
do $$ begin assert (select status from orders where razorpay_order_id = 'order_TEST2') = 'needs_refund', 'mismatched amount flagged'; end $$;
\echo 'ok 5 - amount mismatch is flagged for refund, not paid'

-- 6. Selling out, per-order limit, and expired holds giving stock back
select pg_temp.act_as(:'meera');
select pg_temp.expect_error($$select create_order_with_hold('00000000-0000-0000-0000-00000000e102', '[{"tier_id":"00000000-0000-0000-0000-00000000a201","quantity":3}]')$$, 'over_order_limit');
create temp table t_hold as
  select * from create_order_with_hold('00000000-0000-0000-0000-00000000e102', '[{"tier_id":"00000000-0000-0000-0000-00000000a201","quantity":2}]');
select pg_temp.act_as(:'ravi');
select pg_temp.expect_error($$select create_order_with_hold('00000000-0000-0000-0000-00000000e102', '[{"tier_id":"00000000-0000-0000-0000-00000000a201","quantity":1}]')$$, 'sold_out');
reset role;
update orders set hold_expires_at = now() - interval '1 second', razorpay_order_id = 'order_LATE' where id = (select id from t_hold);
set role service_role;
select release_expired_holds();
reset role;
do $$ begin
  assert (select status from orders where id = (select id from t_hold)) = 'expired', 'hold expired';
  assert (select sold from ticket_tiers where id = '00000000-0000-0000-0000-00000000a201') = 0, 'stock returned';
end $$;
\echo 'ok 6 - sold out and per-order limits enforced; expired holds return stock'

-- 7. A late payment on an expired hold: tickets if stock remains, refund if it is gone
select pg_temp.act_as(:'ravi');
create temp table t_taker as
  select * from create_order_with_hold('00000000-0000-0000-0000-00000000e102', '[{"tier_id":"00000000-0000-0000-0000-00000000a201","quantity":2}]');
reset role;
select total_paise as tl from t_hold \gset
set role service_role;
select settle_payment('order_LATE', 'pay_LATE', :tl, 'upi', '{}'::jsonb);
reset role;
do $$ begin
  assert (select status from orders where razorpay_order_id = 'order_LATE') = 'needs_refund', 'late payment with no stock is refunded';
  assert (select sold from ticket_tiers where id = '00000000-0000-0000-0000-00000000a201') = 2, 'no oversell';
end $$;
\echo 'ok 7 - late payment never oversells'

-- 8. Attendee directory: hidden until Ravi opts in, then visible to Meera only if she holds a ticket
select pg_temp.act_as(:'meera');
create temp table t_m as select * from create_order_with_hold('00000000-0000-0000-0000-00000000e101', '[{"tier_id":"00000000-0000-0000-0000-00000000a102","quantity":1}]');
reset role;
update orders set razorpay_order_id = 'order_M' where id = (select id from t_m);
select total_paise as tm from t_m \gset
set role service_role;
select settle_payment('order_M', 'pay_M', :tm, 'upi', '{}'::jsonb);
reset role;
select pg_temp.act_as(:'meera');
do $$ begin assert (select count(*) from event_attendance where profile_id = '00000000-0000-0000-0000-0000000000b2') = 0, 'ravi hidden by default'; end $$;
select pg_temp.act_as(:'ravi');
select set_attendee_visibility('00000000-0000-0000-0000-00000000e101', true, '{personal,work}');
select pg_temp.act_as(:'meera');
do $$ begin
  assert (select count(*) from event_attendance where profile_id = '00000000-0000-0000-0000-0000000000b2') = 1, 'ravi visible after opting in';
  assert (select count(*) from profiles where id = '00000000-0000-0000-0000-0000000000b2') = 1, 'ravi profile card visible to fellow attendee';
  assert (select count(*) from profile_sections where profile_id = '00000000-0000-0000-0000-0000000000b2') = 1, 'event_attendees section visible';
end $$;
select pg_temp.act_as(null);
do $$ begin assert (select count(*) from event_attendance) = 0, 'anonymous sees no attendees'; end $$;
reset role;
\echo 'ok 8 - attendee directory is opt-in and only for ticket holders'

-- 9. Connections and messaging: request, no DM before accept, DM after accept, block cuts it off
select pg_temp.act_as(:'meera');
create temp table t_conn as select * from send_connection_request(:'ravi', 'Loved your talk idea', '00000000-0000-0000-0000-00000000e101');
select pg_temp.expect_error($$select start_direct_conversation('00000000-0000-0000-0000-0000000000b2')$$, 'not_connected');
select pg_temp.expect_error($$select send_connection_request('00000000-0000-0000-0000-0000000000b2')$$, 'already_requested_or_connected');
select pg_temp.act_as(:'ravi');
select respond_to_connection((select id from t_conn), true);
select pg_temp.act_as(:'meera');
create temp table t_dm as select start_direct_conversation(:'ravi') as id;
insert into messages (conversation_id, sender_id, body) values ((select id from t_dm), :'meera', 'Hi Ravi!');
select pg_temp.act_as(:'ravi');
select block_user(:'meera');
select pg_temp.act_as(:'meera');
select pg_temp.expect_error($$insert into messages (conversation_id, sender_id, body) select id, '00000000-0000-0000-0000-0000000000c3', 'still there?' from t_dm$$, 'row-level security');
do $$ begin assert (select count(*) from event_attendance where profile_id = '00000000-0000-0000-0000-0000000000b2') = 0, 'blocked user disappears from directory'; end $$;
reset role;
\echo 'ok 9 - connect, message after accept, block removes access'

-- 10. Check-in: staff only, second scan reports the first
select pg_temp.act_as(:'meera');
select pg_temp.expect_error($$select check_in_ticket((select id from tickets limit 1), '00000000-0000-0000-0000-00000000e101')$$, 'not_event_staff');
select pg_temp.act_as(:'asha');
create temp table t_tk as select id from tickets where holder_id = '00000000-0000-0000-0000-0000000000b2' limit 1;
do $$ declare r jsonb; begin
  r := check_in_ticket((select id from t_tk), '00000000-0000-0000-0000-00000000e101');
  assert r ->> 'result' = 'ok', 'first scan ok';
  r := check_in_ticket((select id from t_tk), '00000000-0000-0000-0000-00000000e101');
  assert r ->> 'result' = 'already_checked_in', 'second scan rejected';
  r := check_in_ticket((select id from t_tk), '00000000-0000-0000-0000-00000000e102');
  assert r ->> 'result' = 'wrong_event', 'wrong event rejected';
end $$;
reset role;
\echo 'ok 10 - check-in is staff-only and single-use'

-- 11. Organizers cannot verify themselves, change commission, or self-publish by editing status
select pg_temp.act_as(:'asha');
create temp table t_neworg as select * from create_organizer('Comedy Collective', 'comedy-collective');
select pg_temp.expect_error($$update organizers set kyc_status = 'verified' where slug = 'comedy-collective'$$, 'permission denied');
select pg_temp.expect_error($$update events set is_featured = true where id = '00000000-0000-0000-0000-00000000e101'$$, 'permission denied');
insert into events (organizer_id, title, slug, starts_at, ends_at, mode, status)
  values ((select id from t_neworg), 'Paid Show', 'paid-show', now() + interval '5 days', now() + interval '5 days 2 hours', 'online', 'draft');
insert into ticket_tiers (event_id, name, price_paise, quantity) values ((select id from events where slug = 'paid-show'), 'GA', 19900, 100);
select pg_temp.expect_error($$select publish_event((select id from events where slug = 'paid-show'))$$, 'kyc_required_for_paid_events');
reset role;
update organizers set kyc_status = 'verified' where slug = 'comedy-collective';
select pg_temp.act_as(:'asha');
do $$ begin assert publish_event((select id from events where slug = 'paid-show')) = 'in_review', 'new organizer goes to review'; end $$;
reset role;
\echo 'ok 11 - KYC, featuring and publishing are guarded'

-- 12. Buyer cancellation follows the refund policy and puts the seat back on sale
-- comedy night tier was full in test 7; free one seat first by expiring Ravi's pending hold
update orders set hold_expires_at = now() - interval '1 second' where id = (select id from t_taker);
set role service_role; select release_expired_holds(); reset role;
select pg_temp.act_as(:'meera');
create temp table t_c as select * from create_order_with_hold('00000000-0000-0000-0000-00000000e102', '[{"tier_id":"00000000-0000-0000-0000-00000000a201","quantity":1}]');
reset role;
update orders set razorpay_order_id = 'order_C' where id = (select id from t_c);
select total_paise as tc, subtotal_paise as sc from t_c \gset
set role service_role; select settle_payment('order_C', 'pay_C', :tc, 'upi', '{}'::jsonb); reset role;
-- comedy night starts in 3 days: inside the 50% window (more than 24h, less than 7 days)
select pg_temp.act_as(:'meera');
create temp table t_r as select * from request_cancellation((select id from t_c));
reset role;
do $$ begin
  assert (select amount_paise from t_r) = (select subtotal_paise / 2 from t_c), '50% of ticket price, fee kept';
  assert (select status from orders where razorpay_order_id = 'order_C') = 'partially_refunded', 'order marked';
  assert (select sold from ticket_tiers where id = '00000000-0000-0000-0000-00000000a201') = 0, 'seat back on sale';
end $$;
\echo 'ok 12 - buyer cancellation applies the refund window and frees the seat'

-- 13. Cancelling an event queues full refunds and closes chat
select pg_temp.act_as(:'asha');
do $$ begin assert cancel_event('00000000-0000-0000-0000-00000000e101', 'Venue flooded') >= 2, 'paid orders queued'; end $$;
reset role;
do $$ begin
  assert (select count(*) from orders where event_id = '00000000-0000-0000-0000-00000000e101' and status = 'paid') = 0, 'no paid orders left';
  assert (select count(*) from tickets where event_id = '00000000-0000-0000-0000-00000000e101' and status = 'valid') = 0, 'tickets cancelled';
  assert (select community_settings ->> 'chat' from events where id = '00000000-0000-0000-0000-00000000e101') = 'closed', 'chat closed';
end $$;
set role service_role;
do $$ begin assert queue_full_refunds() >= 2, 'refunds queued'; end $$;
reset role;
do $$ begin
  assert (select count(*) from refunds r join orders o on o.id = r.order_id
          where o.event_id = '00000000-0000-0000-0000-00000000e101' and r.reason = 'full_refund' and r.amount_paise = o.total_paise) >= 2, 'full amount incl. fees';
end $$;
\echo 'ok 13 - cancellation refunds everyone in full and closes chat'

-- 14. Payouts: the ended comedy night pays the organizer ticket revenue minus refunds, 8% commission and 0.1% TDS
update events set starts_at = now() - interval '2 days', ends_at = now() - interval '2 days' + interval '3 hours', status = 'ended'
where id = '00000000-0000-0000-0000-00000000e102';
set role service_role;
create temp table t_p as select * from compute_due_payouts();
reset role;
do $$ declare p payouts; begin
  select * into p from t_p where event_id = '00000000-0000-0000-0000-00000000e102';
  -- one 299 ticket sold (order_C), then 50% refunded
  assert p.gross_paise = 29900, 'gross';
  assert p.refunds_paise = 14950, 'buyer refund deducted';
  assert p.commission_paise = 1196, '8% of 149.50';
  assert p.tds_paise = 14, '0.1% of 149.50';
  assert p.net_paise = 29900 - 14950 - 1196 - 14, 'net';
  assert p.status = 'scheduled', 'verified organizer';
  assert not exists (select 1 from t_p where event_id = '00000000-0000-0000-0000-00000000e101'), 'cancelled event pays nothing';
end $$;
\echo 'ok 14 - payouts deduct refunds, commission and TDS'

-- 15. Only admins review events; rejecting needs a reason; reports get resolved once
\set admin '00000000-0000-0000-0000-0000000000d4'
select pg_temp.act_as(:'asha');
select pg_temp.expect_error($$select review_event((select id from events where slug = 'paid-show'), true)$$, 'not_allowed');
select pg_temp.act_as(:'admin');
select pg_temp.expect_error($$select review_event((select id from events where slug = 'paid-show'), false)$$, 'reason_required');
do $$ begin assert review_event((select id from events where slug = 'paid-show'), true) = 'published', 'admin approves'; end $$;
select pg_temp.expect_error($$select review_event((select id from events where slug = 'paid-show'), true)$$, 'not_in_review');
do $$ begin assert (select count(*) from audit_logs where action = 'REVIEW' and after ->> 'status' = 'published') = 1, 'review is in the audit log'; end $$;
select pg_temp.act_as(:'ravi');
insert into reports (reporter_id, target_type, target_id, reason) values (:'ravi', 'event', (select id from events where slug = 'paid-show'), 'spam');
select pg_temp.act_as(:'admin');
do $$ begin assert (select status from resolve_report((select id from reports where reason = 'spam'), false, 'not spam')) = 'dismissed'; end $$;
select pg_temp.expect_error($$select resolve_report((select id from reports where reason = 'spam'), true, 'again')$$, 'not_found_or_resolved');
reset role;
do $$ begin assert exists (select 1 from notifications where kind = 'event_approved'), 'organizer told'; end $$;
\echo 'ok 15 - admin review and report resolution'

-- ---------------------------------------------------------------------------
-- December 2026 fixes (20261223000700)
-- ---------------------------------------------------------------------------
-- A fresh paid event for these scenarios, run by Asha's verified organizer.
insert into events (id, organizer_id, venue_id, title, slug, starts_at, ends_at, city, status, published_at, online_url) values
  ('00000000-0000-0000-0000-00000000e201', '00000000-0000-0000-0000-00000000f001', '00000000-0000-0000-0000-00000000e001', 'Big Gala', 'big-gala',
   now() + interval '30 days', now() + interval '30 days 4 hours', 'Bengaluru', 'published', now(), 'https://meet.example/secret');
insert into ticket_tiers (id, event_id, name, price_paise, quantity, max_per_order) values
  ('00000000-0000-0000-0000-00000000b201', '00000000-0000-0000-0000-00000000e201', 'Table', 5000000, 100, 20),
  ('00000000-0000-0000-0000-00000000b202', '00000000-0000-0000-0000-00000000e201', 'Free pass', 0, 100, 5);
insert into promo_codes (event_id, code, kind, value, max_uses) values ('00000000-0000-0000-0000-00000000e201', 'GALA10', 'percent', 10, 2);
delete from blocks;

-- 16. Large orders price correctly, and reserving again replaces the earlier hold
select pg_temp.act_as(:'meera');
create temp table t_big as select * from create_order_with_hold('00000000-0000-0000-0000-00000000e201', '[{"tier_id":"00000000-0000-0000-0000-00000000b201","quantity":10}]', ' gala10 ');
create temp table t_big2 as select * from create_order_with_hold('00000000-0000-0000-0000-00000000e201', '[{"tier_id":"00000000-0000-0000-0000-00000000b201","quantity":4}]', 'GALA10');
select pg_temp.expect_error($$select create_order_with_hold('00000000-0000-0000-0000-00000000e201', '[{"tier_id":"00000000-0000-0000-0000-00000000b201","quantity":3},{"tier_id":"00000000-0000-0000-0000-00000000b201","quantity":-1}]')$$, 'bad_quantity');
reset role;
do $$ begin
  assert (select subtotal_paise from t_big) = 50000000, 'five lakh rupees';
  assert (select discount_paise from t_big) = 5000000, '10 percent off';
  assert (select convenience_fee_paise from t_big) = 1125000, '2.5 percent fee without overflow';
  assert (select status from orders where id = (select id from t_big)) = 'expired', 'first hold replaced';
  assert (select sold from ticket_tiers where id = '00000000-0000-0000-0000-00000000b201') = 4, 'only the new hold counts';
  assert (select used from promo_codes where code = 'GALA10') = 1, 'promo counted once';
end $$;
\echo 'ok 16 - large totals do not overflow; a new hold replaces the old one'

-- 17. Closing checkout frees seats; a late payment re-reserves them and recounts the promo; a second payment is refunded
select pg_temp.act_as(:'ravi');
do $$ begin assert not release_my_hold((select id from t_big2)), 'cannot release someone else''s hold'; end $$;
select pg_temp.act_as(:'meera');
do $$ begin assert release_my_hold((select id from t_big2)), 'released'; end $$;
reset role;
do $$ begin
  assert (select sold from ticket_tiers where id = '00000000-0000-0000-0000-00000000b201') = 0, 'seats back at once';
  assert (select used from promo_codes where code = 'GALA10') = 0, 'promo back';
end $$;
update orders set razorpay_order_id = 'order_G' where id = (select id from t_big2);
select total_paise as tg from t_big2 \gset
set role service_role;
do $$ begin assert (select settle_payment('order_G', 'pay_G1', (select total_paise from orders where razorpay_order_id = 'order_G'), 'upi', '{}')) = 'paid'; end $$;
select settle_payment('order_G', 'pay_G2', :tg, 'upi', '{}');
select settle_payment('order_G', 'pay_G2', :tg, 'upi', '{}');
reset role;
do $$ begin
  assert (select sold from ticket_tiers where id = '00000000-0000-0000-0000-00000000b201') = 4, 'seats taken again';
  assert (select used from promo_codes where code = 'GALA10') = 1, 'promo counted again';
  assert (select count(*) from tickets where order_id = (select id from t_big2)) = 4, 'tickets issued once';
  assert (select count(*) from refunds r join payments p on p.id = r.payment_id where p.razorpay_payment_id = 'pay_G2' and r.reason = 'duplicate_payment') = 1, 'second payment refunded once';
end $$;
\echo 'ok 17 - released holds, late payments and double payments'

-- 18. Free bookings can be cancelled; the seat, promo and attendee entry go back
select pg_temp.act_as(:'ravi');
create temp table t_free as select * from create_order_with_hold('00000000-0000-0000-0000-00000000e201', '[{"tier_id":"00000000-0000-0000-0000-00000000b202","quantity":2}]');
do $$ begin
  assert (select status from t_free) = 'paid', 'free order is confirmed';
  assert (request_cancellation((select id from t_free))).id is null, 'no refund row for a free booking';
end $$;
reset role;
do $$ begin
  assert (select sold from ticket_tiers where id = '00000000-0000-0000-0000-00000000b202') = 0, 'free seats back';
  assert not exists (select 1 from event_attendance where event_id = '00000000-0000-0000-0000-00000000e201' and profile_id = '00000000-0000-0000-0000-0000000000b2'), 'left the attendee list';
end $$;
\echo 'ok 18 - free bookings can be cancelled'

-- 19. Nothing can be cancelled after the start; payments for a cancelled event are refunded, not ticketed
select pg_temp.act_as(:'ravi');
create temp table t_late as select * from create_order_with_hold('00000000-0000-0000-0000-00000000e201', '[{"tier_id":"00000000-0000-0000-0000-00000000b201","quantity":1}]');
reset role;
update orders set razorpay_order_id = 'order_GL' where id = (select id from t_late);
update events set starts_at = now() - interval '5 minutes' where id = '00000000-0000-0000-0000-00000000e201';
select pg_temp.act_as(:'meera');
select pg_temp.expect_error($$select request_cancellation((select id from t_big2))$$, 'event_started');
select pg_temp.act_as(:'asha');
do $$ begin assert cancel_event('00000000-0000-0000-0000-00000000e201', 'Storm') = 1, 'one booking cancelled'; end $$;
reset role;
do $$ begin
  assert (select status from orders where id = (select id from t_late)) = 'expired', 'pending hold released with the event';
  assert (select count(*) from notifications where kind = 'event_cancelled' and payload ->> 'event_id' = '00000000-0000-0000-0000-00000000e201') = 1, 'only current ticket holders are told';
end $$;
set role service_role;
do $$ begin assert settle_payment('order_GL', 'pay_GL', (select total_paise from orders where razorpay_order_id = 'order_GL'), 'upi', '{}') = 'needs_refund'; end $$;
select queue_full_refunds();
reset role;
do $$ begin
  assert not exists (select 1 from tickets where order_id = (select id from t_late)), 'no ticket for a cancelled event';
  assert (select sum(r.amount_paise) from refunds r where r.order_id = (select id from t_late)) = (select total_paise from t_late), 'late payer refunded';
  assert (select count(*) from refunds where order_id = (select id from t_big2)) = 2, 'each payment refunded once, never twice';
end $$;
\echo 'ok 19 - late cancellations and payments for a cancelled event'

-- 20. Private fields stay private, and nobody can promote themselves
select pg_temp.act_as(:'meera');
select pg_temp.expect_error($$select date_of_birth from profiles$$, 'permission denied');
select pg_temp.expect_error($$select online_url from events$$, 'permission denied');
select pg_temp.expect_error($$select gstin from organizers$$, 'permission denied');
select pg_temp.expect_error($$update profiles set is_verified = true where id = auth.uid()$$, 'permission denied');
select pg_temp.expect_error($$update profiles set date_of_birth = '1980-01-01' where id = auth.uid()$$, 'permission denied');
select pg_temp.expect_error($$insert into profiles (id, username, full_name, date_of_birth, is_verified) values (gen_random_uuid(), 'faker', 'F', '1990-01-01', true)$$, 'permission denied');
select pg_temp.expect_error($$update conversation_members set role = 'moderator' where profile_id = auth.uid()$$, 'permission denied');
select pg_temp.expect_error($$update messages set body = 'edited' where sender_id = auth.uid()$$, 'permission denied');
select pg_temp.expect_error($$update notifications set payload = '{}' where recipient_id = auth.uid()$$, 'permission denied');
update notifications set read_at = now() where recipient_id = auth.uid();
update profiles set headline = 'Investor' where id = auth.uid();
do $$ begin
  assert (select headline from my_profile()) = 'Investor', 'own profile can be edited';
  assert (select date_of_birth from my_profile()) = '1994-01-05', 'own birthday through my_profile';
  assert not username_available('RAVI') and username_available('someone_new') and not username_available('a b'), 'username check';
end $$;
select pg_temp.act_as(:'asha');
select pg_temp.expect_error($$insert into events (organizer_id, title, slug, starts_at, ends_at, is_featured) values ('00000000-0000-0000-0000-00000000f001', 'Star', 'star', now(), now() + interval '1 hour', true)$$, 'permission denied');
select pg_temp.expect_error($$update events set organizer_id = (select id from organizers where slug = 'comedy-collective') where slug = 'big-gala'$$, 'permission denied');
select pg_temp.expect_error($$update organizers set payout_hold_days = 0$$, 'permission denied');
select pg_temp.expect_error($$update ticket_tiers set event_id = '00000000-0000-0000-0000-00000000e103'$$, 'permission denied');
update ticket_tiers set name = 'Free pass' where id = '00000000-0000-0000-0000-00000000a301';
select pg_temp.expect_error($$update ticket_tiers set price_paise = 100 where id = '00000000-0000-0000-0000-00000000a101'$$, 'price_locked');
update events set summary = 'A bigger mixer' where id = '00000000-0000-0000-0000-00000000e103';
do $$ begin assert (select name from ticket_tiers where id = '00000000-0000-0000-0000-00000000a301') = 'Free pass', 'staff can rename a ticket type'; end $$;
do $$ begin assert (select summary from events where id = '00000000-0000-0000-0000-00000000e103') = 'A bigger mixer', 'staff can still edit details'; end $$;
reset role;
\echo 'ok 20 - private fields and self-promotion are closed off'

-- 21. Connections: decline cools off, remove ends the chat, block ends the connection, unread counts and deleting
select pg_temp.act_as(:'asha');
select pg_temp.expect_error($$select send_connection_request('00000000-0000-0000-0000-0000000000c3', repeat('x', 301))$$, 'note_too_long');
reset role;
update profiles set discoverable = true;
delete from connections;
select pg_temp.act_as(:'ravi');
create temp table t_c1 as select * from send_connection_request(:'asha', 'Hello');
select pg_temp.act_as(:'asha');
select respond_to_connection((select id from t_c1), false);
select pg_temp.act_as(:'ravi');
select pg_temp.expect_error($$select send_connection_request('00000000-0000-0000-0000-0000000000a1')$$, 'already_requested_or_connected');
select pg_temp.act_as(:'asha');
create temp table t_c2 as select * from send_connection_request(:'ravi');
select pg_temp.act_as(:'ravi');
select respond_to_connection((select id from t_c2), true);
create temp table t_dm2 as select start_direct_conversation(:'asha') as id;
insert into messages (conversation_id, sender_id, body) select id, :'ravi', 'secret plan' from t_dm2;
select pg_temp.act_as(:'asha');
do $$ begin
  assert (select unread from my_conversations() where conversation_id = (select id from t_dm2)) = 1, 'one unread';
  perform mark_conversation_read((select id from t_dm2));
  assert (select unread from my_conversations() where conversation_id = (select id from t_dm2)) = 0, 'read';
end $$;
insert into reports (reporter_id, target_type, target_id, reason) select auth.uid(), 'message', id, 'harassment' from messages where body = 'secret plan';
select pg_temp.expect_error($$select delete_message((select id from messages where body = 'secret plan'))$$, 'not_found');
select pg_temp.act_as(:'ravi');
select delete_message((select id from messages where body = 'secret plan'));
reset role;
do $$ begin
  assert not exists (select 1 from messages where body = 'secret plan'), 'deleted text is really gone';
  assert (select snapshot from reports where reason = 'harassment') = 'secret plan', 'moderators still see what was reported';
end $$;
select pg_temp.act_as(:'ravi');
select remove_connection((select id from t_c2));
select pg_temp.expect_error($$insert into messages (conversation_id, sender_id, body) select id, '00000000-0000-0000-0000-0000000000b2', 'still here?' from t_dm2$$, 'row-level security');
select block_user(:'asha');
do $$ begin assert (select full_name from my_blocked_people()) = 'Asha Rao', 'blocked list shows names'; end $$;
delete from blocks where blocker_id = auth.uid();
do $$ begin assert (select count(*) from my_blocked_people()) = 0, 'unblocked'; end $$;
reset role;
\echo 'ok 21 - connections, unread counts, deleting and blocking'

-- 22. Door: check in by the printed code, staff only, with shared totals
select pg_temp.act_as(:'ravi');
create temp table t_f2 as select * from create_order_with_hold('00000000-0000-0000-0000-00000000e103', '[{"tier_id":"00000000-0000-0000-0000-00000000a301","quantity":2}]');
create temp table t_code as select id, 'bs-' || left(replace(id::text, '-', ''), 4) || '-' || right(id::text, 4) as code from tickets where order_id = (select id from t_f2) limit 1;
select pg_temp.expect_error($$select check_in_by_code('00000000-0000-0000-0000-00000000e103', 'BS-0000-0000')$$, 'not_event_staff');
select pg_temp.act_as(:'asha');
do $$ begin
  assert check_in_by_code('00000000-0000-0000-0000-00000000e103', (select code from t_code)) ->> 'result' = 'ok', 'code admits';
  assert check_in_by_code('00000000-0000-0000-0000-00000000e103', (select code from t_code)) ->> 'result' = 'already_checked_in', 'once only';
  assert check_in_by_code('00000000-0000-0000-0000-00000000e103', 'hello') ->> 'result' = 'invalid_code', 'nonsense rejected';
  assert event_door_stats('00000000-0000-0000-0000-00000000e103') = '{"total": 2, "checked_in": 1}'::jsonb, 'totals';
end $$;
\echo 'ok 22 - manual check-in and door totals'

-- 23. Ticket holders hear about announcements and changes of time
insert into announcements (event_id, author_id, title, body) values ('00000000-0000-0000-0000-00000000e103', auth.uid(), 'Doors at 6', 'Come early');
update events set starts_at = starts_at + interval '1 hour' where id = '00000000-0000-0000-0000-00000000e103';
select pg_temp.act_as(:'ravi');
do $$ begin
  assert (select count(*) from notifications where kind = 'announcement') = 1, 'one announcement each, not one per ticket';
  assert (select payload ->> 'time_changed' from notifications where kind = 'event_updated') = 'true', 'new time';
end $$;
reset role;
\echo 'ok 23 - announcements and time changes reach ticket holders'

-- 24. Admin tools: suspend stops posting, organizer checks, hiding content, overview
select pg_temp.act_as(:'ravi');
select pg_temp.expect_error($$select set_account_status('00000000-0000-0000-0000-0000000000c3', 'banned', 'x')$$, 'not_allowed');
select pg_temp.expect_error($$select * from admin_organizers()$$, 'not_allowed');
select pg_temp.expect_error($$select admin_overview()$$, 'not_allowed');
insert into posts (event_id, author_id, body) values ('00000000-0000-0000-0000-00000000e103', auth.uid(), 'buy followers');
select pg_temp.act_as(:'admin');
select pg_temp.expect_error($$select set_account_status('00000000-0000-0000-0000-0000000000b2', 'suspended', ' ')$$, 'reason_required');
select set_account_status(:'ravi', 'suspended', 'spam');
select hide_content('post', (select id from posts where body = 'buy followers'));
select feature_event('00000000-0000-0000-0000-00000000e103', true);
do $$ begin
  assert review_organizer((select id from organizers where slug = 'comedy-collective'), 'verified') = 'verified', 'kyc decision';
  assert (admin_overview() ->> 'members')::int = 3, 'suspended member not counted';
end $$;
select pg_temp.act_as(:'ravi');
select pg_temp.expect_error($$insert into posts (event_id, author_id, body) values ('00000000-0000-0000-0000-00000000e103', auth.uid(), 'again')$$, 'row-level security');
select pg_temp.expect_error($$select create_order_with_hold('00000000-0000-0000-0000-00000000e103', '[{"tier_id":"00000000-0000-0000-0000-00000000a301","quantity":1}]')$$, 'account_not_active');
do $$ begin assert (select count(*) from posts) = 0, 'hidden post is gone'; end $$;
reset role;
update profiles set status = 'active' where id = :'ravi';
\echo 'ok 24 - admin tools'

-- 25. Posting floods are stopped
select pg_temp.act_as(:'asha');
insert into posts (event_id, author_id, body) select '00000000-0000-0000-0000-00000000e103', auth.uid(), 'post ' || g from generate_series(1, 10) g;
select pg_temp.expect_error($$insert into posts (event_id, author_id, body) values ('00000000-0000-0000-0000-00000000e103', auth.uid(), 'one more')$$, 'slow_down');
reset role;
\echo 'ok 25 - flood guard'

-- 26. Closing an account wipes personal details, and is refused while tickets or an organizer depend on it
select pg_temp.act_as(:'ravi');
select pg_temp.expect_error($$select close_my_account()$$, 'has_upcoming_tickets');
select pg_temp.act_as(:'asha');
select pg_temp.expect_error($$select close_my_account()$$, 'owns_organizer');
select pg_temp.act_as(:'meera');
select close_my_account();
reset role;
do $$ begin
  assert (select full_name || status::text from profiles where id = '00000000-0000-0000-0000-0000000000c3') = 'Deleted memberdeleted', 'anonymised';
  assert exists (select 1 from orders where buyer_id = '00000000-0000-0000-0000-0000000000c3'), 'orders kept for tax records';
end $$;
\echo 'ok 26 - account closing'

-- 27. Every policy works out auth.uid() once per query, and chat is live
do $$ begin
  assert not exists (select 1 from pg_policies where schemaname = 'public'
    and regexp_replace(coalesce(qual, '') || coalesce(with_check, ''), 'SELECT auth\.uid\(\)', '', 'g') like '%auth.uid()%'), 'policies use (select auth.uid())';
  assert (select count(*) from pg_publication_tables where pubname = 'supabase_realtime' and tablename in ('messages', 'notifications')) = 2, 'realtime tables';
end $$;
\echo 'ok 27 - policy performance and realtime'

-- From here on: 20261223000800. Meera's account is closed by now, so a new member joins.
insert into auth.users (id, email) values ('00000000-0000-0000-0000-0000000000f6', 'kabir@example.com'), ('00000000-0000-0000-0000-0000000000f7', 'zoya@example.com');
insert into profiles (id, username, full_name, date_of_birth, city) values
  ('00000000-0000-0000-0000-0000000000f6', 'kabir', 'Kabir Khan', '1995-05-05', 'Bengaluru'),
  ('00000000-0000-0000-0000-0000000000f7', 'zoya', 'Zoya Ali', '1997-07-07', 'Bengaluru');
\set kabir '00000000-0000-0000-0000-0000000000f6'
\set zoya '00000000-0000-0000-0000-0000000000f7'

-- 28. Questions: anyone signed in may ask, only the organizer answers, names stay short
select pg_temp.act_as(:'kabir');
select ask_question('00000000-0000-0000-0000-00000000e103', 'Is there parking nearby?') as q \gset
select pg_temp.expect_error(format('select answer_question(%L, %L)', :'q', 'Yes'), 'not_allowed');
select pg_temp.expect_error($$insert into event_questions (event_id, author_id, body) values ('00000000-0000-0000-0000-00000000e103', auth.uid(), 'direct')$$, 'permission denied');
select pg_temp.act_as(:'zoya');
do $$ begin
  assert (select toggle_question_vote(id) from event_questions_list('00000000-0000-0000-0000-00000000e103') limit 1), 'vote on';
  assert (select votes = 1 and voted and asked_by = 'Kabir' and not is_mine from event_questions_list('00000000-0000-0000-0000-00000000e103')), 'listed with one vote';
  assert (select count(*) from event_questions) = 0, 'the table itself does not reveal who asked';
end $$;
select pg_temp.act_as(:'asha');
select answer_question(:'q', 'Yes, behind the hall.');
select pg_temp.act_as(null);
do $$ begin assert (select answer from event_questions_list('00000000-0000-0000-0000-00000000e103')) = 'Yes, behind the hall.', 'visitors can read answers'; end $$;
select pg_temp.expect_error($$select ask_question('00000000-0000-0000-0000-00000000e103', 'Anonymous?')$$, 'permission denied');
reset role;
do $$ begin
  assert (select count(*) from notifications where recipient_id = '00000000-0000-0000-0000-0000000000f6' and kind = 'question_answered') = 1, 'told about the answer';
  assert (select count(*) from notifications where recipient_id = '00000000-0000-0000-0000-0000000000a1' and kind = 'question_asked') = 1, 'organizer told';
end $$;
\echo 'ok 28 - questions and answers'

-- 29. Polls: ticket holders vote once, can change it, and see counts only after voting
select pg_temp.act_as(:'asha');
select pg_temp.expect_error($$select create_poll('00000000-0000-0000-0000-00000000e103', 'Only one?', array['A', ' A ', ''])$$, 'poll_needs_options');
select create_poll('00000000-0000-0000-0000-00000000e103', 'Which snacks?', array['Samosa', 'Dosa']) as poll \gset
select pg_temp.act_as(:'zoya');
do $$ begin assert event_polls('00000000-0000-0000-0000-00000000e103') is null, 'no ticket, no polls'; end $$;
select pg_temp.act_as(:'ravi');
do $$ declare p jsonb; begin
  p := event_polls('00000000-0000-0000-0000-00000000e103') -> 0;
  assert p #>> '{options,0,votes}' is null, 'counts hidden before voting';
  perform vote_poll((p #>> '{options,0,id}')::uuid);
  perform vote_poll((p #>> '{options,1,id}')::uuid);
  p := event_polls('00000000-0000-0000-0000-00000000e103') -> 0;
  assert (p ->> 'total')::int = 1 and p #>> '{options,1,votes}' = '1' and p #>> '{options,0,votes}' = '0', 'the vote moved';
end $$;
select pg_temp.expect_error(format('select close_poll(%L)', :'poll'), 'not_allowed');
select pg_temp.act_as(:'asha');
select close_poll(:'poll');
select pg_temp.act_as(:'ravi');
select pg_temp.expect_error($$select vote_poll((event_polls('00000000-0000-0000-0000-00000000e103') #>> '{0,options,0,id}')::uuid)$$, 'poll_closed');
reset role;
\echo 'ok 29 - polls'

-- 30. Feed: likes, comments, pinning
select pg_temp.act_as(:'ravi');
select id as post from event_feed('00000000-0000-0000-0000-00000000e103') limit 1 \gset
select toggle_post_like(:'post');
select add_comment(:'post', '  See you there  ');
select pg_temp.expect_error(format('select pin_post(%L, true)', :'post'), 'not_allowed');
select pg_temp.act_as(:'zoya');
select pg_temp.expect_error(format('select add_comment(%L, %L)', :'post', 'hi'), 'not_allowed');
select pg_temp.expect_error(format('select * from post_comments_list(%L)', :'post'), 'not_allowed');
do $$ begin assert (select count(*) from event_feed('00000000-0000-0000-0000-00000000e103')) = 0, 'the feed is for guests'; end $$;
select pg_temp.act_as(:'asha');
select pin_post(:'post', true);
select set_config('t.post', :'post', false);
do $$ begin
  assert (select id::text = current_setting('t.post') and pinned and likes = 1 and not liked and comments = 1 and is_organizer from event_feed('00000000-0000-0000-0000-00000000e103') limit 1), 'pinned first, with counts';
  assert (select body from post_comments_list(current_setting('t.post')::uuid)) = 'See you there', 'comment trimmed';
end $$;
reset role;
\echo 'ok 30 - likes, comments and pinned posts'

-- 31. Following: a new event reaches followers, unless they switched it off
select pg_temp.act_as(:'kabir');
insert into organizer_follows (organizer_id, profile_id) values ('00000000-0000-0000-0000-00000000f001', auth.uid());
select pg_temp.expect_error($$insert into organizer_follows (organizer_id, profile_id) values ('00000000-0000-0000-0000-00000000f001', '00000000-0000-0000-0000-0000000000f7')$$, 'row-level security');
select pg_temp.act_as(:'zoya');
insert into organizer_follows (organizer_id, profile_id) values ('00000000-0000-0000-0000-00000000f001', auth.uid());
insert into notification_preferences (profile_id, organizers) values (auth.uid(), false);
reset role;
insert into events (id, organizer_id, title, slug, mode, starts_at, ends_at, city, status, category_id) values
  ('00000000-0000-0000-0000-00000000e901', '00000000-0000-0000-0000-00000000f001', 'New Year Sing-along', 'ny-sing', 'online', now() + interval '20 hours', now() + interval '22 hours', 'Bengaluru', 'in_review', (select id from categories where slug = 'concerts'));
insert into ticket_tiers (id, event_id, name, price_paise, quantity) values ('00000000-0000-0000-0000-00000000a901', '00000000-0000-0000-0000-00000000e901', 'Entry', 0, 1);
select pg_temp.act_as(:'admin');
select review_event('00000000-0000-0000-0000-00000000e901', true);
reset role;
do $$ begin
  assert (select array_agg(recipient_id::text) from notifications where kind = 'organizer_new_event') = array['00000000-0000-0000-0000-0000000000f6'], 'only the follower who wants it';
end $$;
select pg_temp.act_as(:'kabir');
do $$ declare o jsonb := organizer_page('bangalore-builders'); begin
  assert (o ->> 'followers')::int = 2 and (o ->> 'following')::boolean and (o ->> 'verified')::boolean, 'organizer page';
  assert not o ? 'pan_last4' and not o ? 'commission_bps', 'nothing private on it';
  assert (select reason from recommended_events() where event_id = '00000000-0000-0000-0000-00000000e901') = 'You follow Bangalore Builders', 'recommended with the reason';
end $$;
reset role;
\echo 'ok 31 - following organizers and suggestions'

-- 32. Waitlist: only when sold out; the next person hears when a seat comes back
select pg_temp.act_as(:'kabir');
select pg_temp.expect_error($$select join_waitlist('00000000-0000-0000-0000-00000000e901')$$, 'seats_available');
select id as kabir_order from create_order_with_hold('00000000-0000-0000-0000-00000000e901', '[{"tier_id":"00000000-0000-0000-0000-00000000a901","quantity":1}]') \gset
select pg_temp.act_as(:'zoya');
select join_waitlist('00000000-0000-0000-0000-00000000e901');
do $$ begin assert (event_social('00000000-0000-0000-0000-00000000e901') ->> 'waitlisted')::boolean, 'on the list'; end $$;
select pg_temp.act_as(:'kabir');
select request_cancellation(:'kabir_order');
reset role;
do $$ begin assert (select count(*) from notifications where recipient_id = '00000000-0000-0000-0000-0000000000f7' and kind = 'waitlist_open') = 1, 'told once'; end $$;
select pg_temp.act_as(:'zoya');
select id from create_order_with_hold('00000000-0000-0000-0000-00000000e901', '[{"tier_id":"00000000-0000-0000-0000-00000000a901","quantity":1}]');
reset role;
do $$ begin assert (select count(*) from waitlist_entries) = 0, 'off the list after booking'; end $$;
\echo 'ok 32 - waitlist'

-- 33. Reminders go out once, and not to people who switched them off
insert into saved_items (profile_id, item_type, item_id) values (:'kabir', 'event', '00000000-0000-0000-0000-00000000e901');
set role service_role;
select send_event_reminders() as first_run \gset
select send_event_reminders() as second_run \gset
reset role;
do $$ begin
  assert (select count(*) from notifications where kind = 'reminder_day_before' and recipient_id = '00000000-0000-0000-0000-0000000000f7') = 1, 'one reminder the day before';
  assert not exists (select 1 from notifications where kind = 'reminder_saved' and recipient_id = '00000000-0000-0000-0000-0000000000f6'), 'too late for the saved reminder';
end $$;
select pg_temp.act_as(:'zoya');
select pg_temp.expect_error($$select send_event_reminders()$$, 'permission denied');
update notification_preferences set reminders = false where profile_id = auth.uid();
reset role;
update events set starts_at = now() + interval '1 hour' where id = '00000000-0000-0000-0000-00000000e901';
select send_event_reminders();
do $$ begin assert not exists (select 1 from notifications where kind = 'reminder_soon'), 'switched off'; end $$;
\echo 'ok 33 - reminders and notification choices'

-- 34. Help requests are private, and answered by staff
select pg_temp.act_as(:'zoya');
insert into support_requests (profile_id, topic, body) values (auth.uid(), 'booking', 'I cannot find my ticket.');
select pg_temp.expect_error(format('insert into support_requests (profile_id, topic, body, order_id) values (auth.uid(), %L, %L, %L)', 'refund', 'This is not my order.', :'kabir_order'), 'row-level security');
select pg_temp.expect_error($$select * from admin_support_requests()$$, 'not_allowed');
select pg_temp.act_as(:'kabir');
do $$ begin assert (select count(*) from support_requests) = 0, 'not visible to others'; end $$;
select pg_temp.act_as(:'admin');
select answer_support((select id from admin_support_requests() limit 1), 'It is under Tickets. Pull down to refresh.');
do $$ begin assert (select count(*) from admin_support_requests()) = 0 and (select count(*) from admin_support_requests(false)) = 1, 'queue is empty'; end $$;
select pg_temp.act_as(:'zoya');
do $$ begin
  assert (select status from support_requests) = 'answered', 'answer arrives';
  assert (select count(*) from notifications where kind = 'support_reply') = 1, 'and a notification';
end $$;
reset role;
\echo 'ok 34 - help requests'

-- 35. Organizer tools: stats, guest list, copying an event, team
select pg_temp.act_as(:'kabir');
select log_event_view('00000000-0000-0000-0000-00000000e103');
select pg_temp.expect_error($$select organizer_event_stats('00000000-0000-0000-0000-00000000e103')$$, 'not_allowed');
select pg_temp.expect_error($$select * from event_guest_list('00000000-0000-0000-0000-00000000e103')$$, 'not_event_staff');
select pg_temp.expect_error($$select * from organizer_events('00000000-0000-0000-0000-00000000f001')$$, 'not_allowed');
select pg_temp.expect_error($$select duplicate_event('00000000-0000-0000-0000-00000000e101', now() + interval '60 days')$$, 'not_allowed');
select pg_temp.act_as(:'asha');
select log_event_view('00000000-0000-0000-0000-00000000e103');
insert into event_details (event_id, languages, what_to_bring) values ('00000000-0000-0000-0000-00000000e101', '{English}', 'Business cards');
insert into event_faqs (event_id, question, answer) values ('00000000-0000-0000-0000-00000000e101', 'Is food included?', 'Yes.');
select duplicate_event('00000000-0000-0000-0000-00000000e101', now() + interval '60 days') as copy \gset
select set_config('t.copy', :'copy', false);
do $$ declare s jsonb := organizer_event_stats('00000000-0000-0000-0000-00000000e103'); begin
  assert (s ->> 'views')::int = 1, 'own views are not counted';
  assert jsonb_array_length(s -> 'daily') = 14, 'two weeks of sales';
  assert (select count(*) from event_guest_list('00000000-0000-0000-0000-00000000e103')) = (s ->> 'sold')::int, 'guest list matches';
  assert (select status = 'draft' and slug <> 'startup-mixer-product-night' from events where id = current_setting('t.copy')::uuid), 'copy is a draft';
  assert (select count(*) from ticket_tiers where event_id = current_setting('t.copy')::uuid and sold = 0) = 2, 'ticket types copied, unsold';
  assert exists (select 1 from event_faqs where event_id = current_setting('t.copy')::uuid) and exists (select 1 from event_details where event_id = current_setting('t.copy')::uuid), 'details copied';
  assert (select count(*) from organizer_events('00000000-0000-0000-0000-00000000f001')) >= 4, 'dashboard list';
end $$;
select add_team_member('00000000-0000-0000-0000-00000000f001', '@kabir', 'scanner');
select pg_temp.expect_error($$select add_team_member('00000000-0000-0000-0000-00000000f001', 'nobody_here', 'scanner')$$, 'no_such_member');
select pg_temp.expect_error($$select remove_team_member('00000000-0000-0000-0000-00000000f001', auth.uid())$$, 'last_owner');
select pg_temp.expect_error($$select add_team_member('00000000-0000-0000-0000-00000000f001', 'asha', 'scanner')$$, 'last_owner');
select pg_temp.act_as(:'kabir');
do $$ begin
  assert (select count(*) from team_members('00000000-0000-0000-0000-00000000f001')) = 2, 'team list';
  assert (select bool_and(revenue_paise is null) from organizer_events('00000000-0000-0000-0000-00000000f001')), 'scanners do not see money';
end $$;
select pg_temp.expect_error($$select organizer_event_stats('00000000-0000-0000-0000-00000000e103')$$, 'not_allowed');
select remove_team_member('00000000-0000-0000-0000-00000000f001', auth.uid());
reset role;
\echo 'ok 35 - organizer tools'

-- 36. Profile extras, private notes and your data
select pg_temp.act_as(:'kabir');
insert into profile_extras (profile_id, ask_me_about, website) values (auth.uid(), 'Night photography', 'https://kabir.example');
select pg_temp.expect_error($$update profile_extras set website = 'javascript:alert(1)' where profile_id = auth.uid()$$, 'violates');
insert into contact_notes (owner_id, other_id, body) values (auth.uid(), '00000000-0000-0000-0000-0000000000f7', 'Met at the mixer');
do $$ declare d jsonb := export_my_data(); begin
  assert d #>> '{profile,username}' = 'kabir' and d #>> '{notes,0,body}' = 'Met at the mixer', 'my data';
  assert (my_stats() ->> 'following')::int = 1, 'stats';
end $$;
select pg_temp.act_as(:'zoya');
do $$ begin
  assert (select ask_me_about from profile_extras) = 'Night photography', 'extras are readable';
  assert (select count(*) from contact_notes) = 0, 'notes are private';
  assert not (export_my_data()::text like '%Met at the mixer%'), 'and not in anyone else''s export';
end $$;
select pg_temp.act_as(:'admin');
do $$ begin
  assert (admin_person('00000000-0000-0000-0000-0000000000f7') ->> 'help_requests')::int = 1, 'admin view of a person';
  assert (select sum(members) from admin_growth(7)) >= 3, 'growth';
end $$;
reset role;
update profiles set username = 'deleted_earlier' where id = :'meera'; -- the made-up test ids share their first 20 characters
select pg_temp.act_as(:'kabir');
select close_my_account();
reset role;
do $$ begin
  assert not exists (select 1 from profile_extras) and not exists (select 1 from contact_notes) and not exists (select 1 from event_questions), 'closing an account takes these too';
end $$;
\echo 'ok 36 - extras, notes, data export'

-- 37. A quiet chat, reactions, and reviews with an organizer reply
select pg_temp.act_as(:'ravi');
select set_conversation_silenced((select conversation_id from my_conversations() where event_id = '00000000-0000-0000-0000-00000000e103'), true);
do $$ begin assert exists (select 1 from conversation_members where profile_id = auth.uid() and silenced), 'silenced'; end $$;
insert into messages (conversation_id, sender_id, body) select conversation_id, auth.uid(), 'react to this' from my_conversations() where event_id = '00000000-0000-0000-0000-00000000e103';
insert into message_reactions (message_id, profile_id, emoji) select id, auth.uid(), '🎉' from messages where body = 'react to this';
select pg_temp.expect_error($$insert into message_reactions (message_id, profile_id, emoji) select id, auth.uid(), 'rude' from messages where body = 'react to this'$$, 'violates');
select pg_temp.act_as(:'zoya');
do $$ begin assert (select count(*) from message_reactions) = 0, 'outsiders see no reactions'; end $$;
reset role;
do $$ begin
  if exists (select 1 from reviews) then
    insert into review_replies (review_id, author_id, body) select id, '00000000-0000-0000-0000-0000000000a1', 'Thank you!' from reviews limit 1;
    assert (select reply from event_reviews((select event_id from reviews limit 1)) where reply is not null) = 'Thank you!', 'reply shows';
  end if;
  assert not exists (select 1 from pg_policies where schemaname = 'public'
    and regexp_replace(coalesce(qual, '') || coalesce(with_check, ''), 'SELECT auth\.uid\(\)', '', 'g') like '%auth.uid()%'), 'new policies use (select auth.uid())';
  assert not exists (select 1 from pg_class c join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity), 'every table has row-level security';
  assert (select count(*) from interests) >= 55 and (select count(*) from categories) >= 14, 'reference content';
  assert not exists (select 1 from interests i where not exists (select 1 from interest_categories ic where ic.interest_id = i.id)), 'every interest leads somewhere';
end $$;
\echo 'ok 37 - quiet chats, reactions, review replies, access rules'

\echo 'ALL TESTS PASSED'
