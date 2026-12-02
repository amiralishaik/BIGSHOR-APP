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
select pg_temp.expect_error($$update organizers set kyc_status = 'verified' where slug = 'comedy-collective'$$, 'row-level security');
select pg_temp.expect_error($$update events set is_featured = true where id = '00000000-0000-0000-0000-00000000e101'$$, 'row-level security');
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
select pg_temp.act_as(:'ravi');
insert into reports (reporter_id, target_type, target_id, reason) values (:'ravi', 'event', (select id from events where slug = 'paid-show'), 'spam');
select pg_temp.act_as(:'admin');
do $$ begin assert (select status from resolve_report((select id from reports where reason = 'spam'), false, 'not spam')) = 'dismissed'; end $$;
select pg_temp.expect_error($$select resolve_report((select id from reports where reason = 'spam'), true, 'again')$$, 'not_found_or_resolved');
reset role;
do $$ begin assert exists (select 1 from notifications where kind = 'event_approved'), 'organizer told'; end $$;
\echo 'ok 15 - admin review and report resolution'

\echo 'ALL TESTS PASSED'
