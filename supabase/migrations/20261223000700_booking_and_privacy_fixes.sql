-- Booking, privacy and networking fixes, plus the functions the December app update needs.
-- Every item is listed in docs/100-improvements.md.
--
-- Two habits this migration relies on:
--   * Row-level security decides WHICH rows someone may touch. Column grants decide WHICH FIELDS.
--     A policy alone cannot stop a member from editing the wrong column of their own row.
--   * Anything touching stock, money or other people's data stays in SECURITY DEFINER functions.

-- ---------------------------------------------------------------------------
-- 1. Schema changes
-- ---------------------------------------------------------------------------

-- An event can sell more than 2^31 paise (about 2.1 crore rupees).
alter table payouts
  alter column gross_paise type bigint,
  alter column commission_paise type bigint,
  alter column refunds_paise type bigint,
  alter column tds_paise type bigint,
  alter column net_paise type bigint;

-- A refund goes back to one specific payment; an order can have more than one (paid twice by mistake).
alter table refunds add column if not exists payment_id uuid references payments (id);

-- What the reported thing said at the time, so deleting it does not hide it from moderators.
alter table reports add column if not exists snapshot text;

-- Foreign keys without an index make deletes and joins scan the whole table.
create index if not exists tickets_order_id_idx on tickets (order_id);
create index if not exists tickets_tier_id_idx on tickets (tier_id);
create index if not exists order_items_tier_id_idx on order_items (tier_id);
create index if not exists orders_promo_code_id_idx on orders (promo_code_id) where promo_code_id is not null;
create index if not exists refunds_payment_id_idx on refunds (payment_id) where payment_id is not null;
create index if not exists refunds_status_idx on refunds (status) where status in ('requested', 'processing');
create index if not exists payouts_event_id_idx on payouts (event_id);
create index if not exists messages_sender_id_idx on messages (sender_id);
create index if not exists posts_author_id_idx on posts (author_id);
create index if not exists reviews_profile_id_idx on reviews (profile_id);
create index if not exists reports_reporter_id_idx on reports (reporter_id);
create index if not exists events_category_id_idx on events (category_id);
create index if not exists events_venue_id_idx on events (venue_id);
create index if not exists connections_context_event_id_idx on connections (context_event_id) where context_event_id is not null;
create index if not exists device_tokens_profile_id_idx on device_tokens (profile_id);
create index if not exists profile_interests_interest_id_idx on profile_interests (interest_id);
create index if not exists notifications_unread_idx on notifications (recipient_id) where read_at is null;

-- ---------------------------------------------------------------------------
-- 2. Internal helpers (private schema: not callable through the API)
-- ---------------------------------------------------------------------------
create or replace function private.is_active_account() returns boolean
language sql stable security definer set search_path = public, private, extensions as $$
  select exists (select 1 from profiles where id = auth.uid() and status = 'active');
$$;

-- Give an order's seats and promo use back. Tiers are locked in id order, like everywhere else.
create or replace function private.release_order_stock(p_order uuid) returns void
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  perform 1 from ticket_tiers t
   where t.id in (select oi.tier_id from order_items oi where oi.order_id = p_order)
   order by t.id for update;
  update ticket_tiers t set sold = t.sold - oi.qty
    from (select tier_id, sum(quantity)::int as qty from order_items where order_id = p_order group by tier_id) oi
   where oi.tier_id = t.id;
  update promo_codes set used = used - 1
   where id = (select promo_code_id from orders where id = p_order) and used > 0;
end $$;

-- After a booking ends (cancelled), drop the person from the attendee list and event chat
-- unless they still hold another ticket.
create or replace function private.leave_event_if_no_ticket(p_event uuid, p_profile uuid) returns void
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  if has_ticket(p_event, p_profile) then return; end if;
  delete from event_attendance where event_id = p_event and profile_id = p_profile;
  delete from conversation_members cm using conversations c
   where c.id = cm.conversation_id and c.event_id = p_event and c.kind = 'event_group' and cm.profile_id = p_profile;
end $$;

revoke execute on function private.release_order_stock(uuid), private.leave_event_if_no_ticket(uuid, uuid) from public, anon, authenticated;
revoke execute on function private.is_active_account() from public;
grant execute on function private.is_active_account() to anon, authenticated;

-- ---------------------------------------------------------------------------
-- 3. Booking and money
-- ---------------------------------------------------------------------------

-- Changes from the first version:
--   * totals are worked out in bigint (an int overflowed above about 85,899 rupees)
--   * reserving again for the same event replaces your earlier unpaid hold
--   * at most 5 unpaid holds per person across events, so nobody can lock up stock for free
create or replace function create_order_with_hold(p_event uuid, p_items jsonb, p_promo text default null)
returns orders
language plpgsql security definer set search_path = public, private, extensions as $$
declare
  v_event events;
  v_tier ticket_tiers;
  v_item record;
  v_old uuid;
  v_promo promo_codes;
  v_subtotal bigint := 0;
  v_discount bigint := 0;
  v_fee bigint;
  v_fee_tax bigint;
  v_order orders;
begin
  if auth.uid() is null then raise exception 'not_signed_in' using errcode = '28000'; end if;
  if not is_active_account() then raise exception 'account_not_active' using errcode = '42501'; end if;

  select * into v_event from events where id = p_event;
  if not found or v_event.status <> 'published' then raise exception 'event_not_on_sale' using errcode = 'P0001'; end if;
  if v_event.ends_at < now() then raise exception 'event_ended' using errcode = 'P0001'; end if;

  if p_items is null or jsonb_typeof(p_items) <> 'array' or jsonb_array_length(p_items) = 0 then
    raise exception 'no_items' using errcode = '22023';
  end if;

  -- one checkout at a time per person, so two quick taps cannot both slip past the checks below
  perform pg_advisory_xact_lock(hashtextextended(auth.uid()::text, 0));

  -- the earlier holds' tiers and the new ones are locked together, in one fixed order
  perform 1 from orders where buyer_id = auth.uid() and event_id = p_event and status = 'pending' for update;
  perform 1 from ticket_tiers t where t.event_id = p_event
     and (t.id in (select (i ->> 'tier_id')::uuid from jsonb_array_elements(p_items) i)
       or t.id in (select oi.tier_id from order_items oi join orders o on o.id = oi.order_id
                   where o.buyer_id = auth.uid() and o.event_id = p_event and o.status = 'pending'))
   order by t.id for update;
  for v_old in select id from orders where buyer_id = auth.uid() and event_id = p_event and status = 'pending' loop
    perform release_order_stock(v_old);
    update orders set status = 'expired' where id = v_old;
  end loop;

  if (select count(*) from orders where buyer_id = auth.uid() and status = 'pending' and hold_expires_at > now()) >= 5 then
    raise exception 'too_many_holds' using errcode = 'P0001';
  end if;

  insert into orders (buyer_id, event_id, subtotal_paise, total_paise, hold_expires_at)
  values (auth.uid(), p_event, 0, 0, now() + make_interval(mins => coalesce(setting_int('hold_minutes'), 10)))
  returning * into v_order;

  for v_item in
    select (i ->> 'tier_id')::uuid as tier_id, sum((i ->> 'quantity')::int)::int as qty, min((i ->> 'quantity')::int) as least_qty
    from jsonb_array_elements(p_items) i
    group by 1 order by 1 -- fixed lock order prevents deadlocks
  loop
    if v_item.qty is null or v_item.least_qty < 1 then raise exception 'bad_quantity' using errcode = '22023'; end if;

    select * into v_tier from ticket_tiers where id = v_item.tier_id and event_id = p_event for update;
    if not found then raise exception 'tier_not_found' using errcode = 'P0002'; end if;
    if v_tier.sales_start is not null and now() < v_tier.sales_start then raise exception 'sales_not_started' using errcode = 'P0001'; end if;
    if v_tier.sales_end is not null and now() > v_tier.sales_end then raise exception 'sales_ended' using errcode = 'P0001'; end if;
    if v_item.qty > v_tier.max_per_order then raise exception 'over_order_limit' using errcode = 'P0001'; end if;
    if v_tier.sold + v_item.qty > v_tier.quantity then raise exception 'sold_out' using errcode = 'P0001'; end if;

    update ticket_tiers set sold = sold + v_item.qty where id = v_tier.id;
    insert into order_items (order_id, tier_id, quantity, unit_price_paise) values (v_order.id, v_tier.id, v_item.qty, v_tier.price_paise);
    v_subtotal := v_subtotal + v_item.qty::bigint * v_tier.price_paise;
  end loop;

  if coalesce(trim(p_promo), '') <> '' then
    select * into v_promo from promo_codes where event_id = p_event and code = trim(p_promo)::citext for update;
    if not found or (v_promo.valid_until is not null and v_promo.valid_until < now())
       or (v_promo.max_uses is not null and v_promo.used >= v_promo.max_uses) then
      raise exception 'invalid_promo' using errcode = 'P0001';
    end if;
    v_discount := case v_promo.kind when 'percent' then (v_subtotal * v_promo.value) / 100 else least(v_promo.value, v_subtotal) end;
    update promo_codes set used = used + 1 where id = v_promo.id;
  end if;

  -- free tickets carry no fee
  v_fee := case when v_subtotal - v_discount > 0 then ((v_subtotal - v_discount) * coalesce(setting_int('convenience_fee_bps'), 0)) / 10000 else 0 end;
  v_fee_tax := (v_fee * coalesce(setting_int('convenience_fee_tax_bps'), 0)) / 10000;
  if v_subtotal + v_fee + v_fee_tax > 2000000000 then raise exception 'order_too_large' using errcode = 'P0001'; end if;

  update orders set
    subtotal_paise = v_subtotal,
    discount_paise = v_discount,
    convenience_fee_paise = v_fee,
    fee_tax_paise = v_fee_tax,
    total_paise = v_subtotal - v_discount + v_fee + v_fee_tax,
    promo_code_id = v_promo.id
  where id = v_order.id
  returning * into v_order;

  -- free orders complete immediately
  if v_order.total_paise = 0 then
    perform issue_tickets(v_order.id);
    select * into v_order from orders where id = v_order.id;
  end if;

  return v_order;
end $$;

-- The buyer closed checkout (or the payment provider was down): free the seats now instead of in 10 minutes.
-- If a payment still lands later, record_payment re-reserves the seats or refunds it.
create or replace function release_my_hold(p_order uuid) returns boolean
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  perform 1 from orders where id = p_order and buyer_id = auth.uid() and status = 'pending' for update;
  if not found then return false; end if;
  perform release_order_stock(p_order);
  update orders set status = 'expired' where id = p_order;
  return true;
end $$;

create or replace function release_expired_holds() returns int
language plpgsql security definer set search_path = public, private, extensions as $$
declare
  v_order uuid;
  v_n int := 0;
begin
  for v_order in
    select id from orders where status = 'pending' and hold_expires_at < now()
    order by hold_expires_at for update skip locked
  loop
    perform release_order_stock(v_order);
    update orders set status = 'expired' where id = v_order;
    v_n := v_n + 1;
  end loop;
  return v_n;
end $$;

-- Changes from the first version:
--   * paying twice for one order refunds the second payment (it used to be kept silently)
--   * a payment for a cancelled or finished event is refunded, never turned into tickets
--   * a wrong amount frees the held seats
--   * a late payment that wins its seats back also counts the promo code again
create or replace function record_payment(p_razorpay_order text, p_payment_id text, p_amount int, p_method text, p_raw jsonb)
returns order_status
language plpgsql security definer set search_path = public, private, extensions as $$
declare
  v_order orders;
  v_item record;
  v_payment uuid;
  v_ok boolean := true;
begin
  select * into v_order from orders where razorpay_order_id = p_razorpay_order for update;
  if not found then raise exception 'order_not_found' using errcode = 'P0002'; end if;

  insert into payments (order_id, razorpay_payment_id, amount_paise, method, status, raw)
  values (v_order.id, p_payment_id, p_amount, p_method, 'captured', p_raw)
  on conflict (razorpay_payment_id) do nothing
  returning id into v_payment;
  if v_payment is null then return v_order.status; end if; -- the same delivery again

  if v_order.status in ('paid', 'refunded', 'partially_refunded') then
    if p_amount > 0 then
      insert into refunds (order_id, payment_id, amount_paise, reason) values (v_order.id, v_payment, p_amount, 'duplicate_payment');
    end if;
    return v_order.status;
  end if;
  if v_order.status = 'needs_refund' then return 'needs_refund'; end if; -- queue_full_refunds picks up every payment

  if p_amount <> v_order.total_paise
     or not exists (select 1 from events e where e.id = v_order.event_id and e.status = 'published' and e.ends_at > now()) then
    if v_order.status = 'pending' then perform release_order_stock(v_order.id); end if;
    update orders set status = 'needs_refund' where id = v_order.id;
    return 'needs_refund';
  end if;

  if v_order.status = 'expired' then
    -- hold ran out before payment landed: re-reserve if stock remains, otherwise refund
    for v_item in select tier_id, sum(quantity)::int as quantity from order_items where order_id = v_order.id group by 1 order by 1 loop
      update ticket_tiers set sold = sold + v_item.quantity
      where id = v_item.tier_id and sold + v_item.quantity <= quantity;
      if not found then v_ok := false; end if;
    end loop;
    if not v_ok then
      -- raising rolls back any partial re-reservation (settle_payment catches this)
      raise exception 'stock_gone_refund_required' using errcode = 'P0001';
    end if;
    -- the discount was already promised, so count it unless that would break the code's own limit
    update promo_codes set used = used + 1
     where id = v_order.promo_code_id and (max_uses is null or used < max_uses);
  end if;

  perform issue_tickets(v_order.id);
  return 'paid';
end $$;

-- One refund per captured payment, for whatever part of it has not been refunded yet.
create or replace function queue_full_refunds() returns int
language plpgsql security definer set search_path = public, private, extensions as $$
declare
  v_order orders;
  v_n int := 0;
begin
  for v_order in select * from orders where status = 'needs_refund' for update skip locked loop
    insert into refunds (order_id, payment_id, amount_paise, reason)
    select v_order.id, p.id, p.amount_paise - coalesce(done.amount, 0), 'full_refund'
      from payments p
      left join lateral (select sum(r.amount_paise)::int as amount from refunds r where r.payment_id = p.id and r.status <> 'failed') done on true
     where p.order_id = v_order.id and p.status = 'captured' and p.amount_paise - coalesce(done.amount, 0) > 0;
    update orders set status = 'refunded' where id = v_order.id;
    v_n := v_n + 1;
  end loop;
  return v_n;
end $$;

-- Refunds claimed by a worker that died before Razorpay answered go back in the queue.
-- Safe to send again: the refund id is the idempotency key.
create or replace function requeue_stuck_refunds() returns int
language plpgsql security definer set search_path = public, private, extensions as $$
declare v_n int;
begin
  update refunds set status = 'requested'
   where status = 'processing' and razorpay_refund_id is null and updated_at < now() - interval '15 minutes';
  get diagnostics v_n = row_count;
  return v_n;
end $$;

-- Changes: holds are released at once, free bookings are closed without a refund,
-- and only people whose booking was cancelled now are told.
create or replace function cancel_event(p_event uuid, p_reason text) returns int
language plpgsql security definer set search_path = public, private, extensions as $$
declare
  v_event events;
  v_buyers uuid[];
  v_hold uuid;
  v_n int;
begin
  select * into v_event from events where id = p_event for update;
  if not found then raise exception 'not_found' using errcode = 'P0002'; end if;
  if not (is_org_member(v_event.organizer_id, array['owner', 'manager']::org_role[]) or is_admin(array['super_admin', 'moderator']::admin_role[])) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if v_event.status in ('cancelled', 'ended') then raise exception 'cannot_cancel' using errcode = 'P0001'; end if;
  if coalesce(trim(p_reason), '') = '' then raise exception 'reason_required' using errcode = '22023'; end if;

  update events set status = 'cancelled', cancelled_reason = p_reason,
    community_settings = community_settings || '{"chat":"closed"}'::jsonb
  where id = p_event;

  for v_hold in select id from orders where event_id = p_event and status = 'pending' order by id for update loop
    perform release_order_stock(v_hold);
    update orders set status = 'expired' where id = v_hold;
  end loop;

  select array_agg(distinct buyer_id) into v_buyers from orders where event_id = p_event and status = 'paid';
  update tickets set status = 'cancelled' where event_id = p_event and status = 'valid';
  update orders set status = case when total_paise > 0 then 'needs_refund'::order_status else 'refunded'::order_status end
   where event_id = p_event and status = 'paid';
  get diagnostics v_n = row_count;

  insert into notifications (recipient_id, kind, payload)
  select b, 'event_cancelled', jsonb_build_object('event_id', p_event, 'title', v_event.title, 'reason', p_reason)
  from unnest(v_buyers) b;
  return v_n;
end $$;

-- Changes: free bookings can be cancelled, nothing can be cancelled once the event has started,
-- the promo use comes back, and the person leaves the attendee list.
create or replace function request_cancellation(p_order uuid) returns refunds
language plpgsql security definer set search_path = public, private, extensions as $$
declare
  v_order orders;
  v_event events;
  v_hours numeric;
  v_percent int := 0;
  v_paid bigint;
  v_amount bigint := 0;
  v_refund refunds;
  w jsonb;
begin
  select * into v_order from orders where id = p_order and buyer_id = auth.uid() for update;
  if not found then raise exception 'not_found' using errcode = 'P0002'; end if;
  if v_order.status <> 'paid' then raise exception 'not_cancellable' using errcode = 'P0001'; end if;
  if exists (select 1 from tickets where order_id = p_order and status = 'checked_in') then
    raise exception 'already_used' using errcode = 'P0001';
  end if;

  select * into v_event from events where id = v_order.event_id;
  if v_event.starts_at <= now() then raise exception 'event_started' using errcode = 'P0001'; end if;

  v_paid := v_order.subtotal_paise - v_order.discount_paise;
  if v_paid > 0 then
    v_hours := extract(epoch from (v_event.starts_at - now())) / 3600;
    for w in select value from jsonb_array_elements(coalesce(v_event.refund_policy -> 'windows', '[]'::jsonb)) order by (value ->> 'hours_before')::int desc loop
      if v_hours >= (w ->> 'hours_before')::numeric then v_percent := (w ->> 'percent')::int; exit; end if;
    end loop;
    v_amount := (v_paid * v_percent) / 100;
    if v_amount <= 0 then raise exception 'not_refundable_now' using errcode = 'P0001'; end if;

    insert into refunds (order_id, payment_id, amount_paise, reason, initiated_by)
    values (p_order,
            (select id from payments where order_id = p_order and status = 'captured' order by created_at limit 1),
            v_amount, format('buyer_cancelled_%s_percent', v_percent), auth.uid())
    returning * into v_refund;
  end if;

  update orders set status = case when v_paid = 0 or v_percent = 100 then 'refunded'::order_status else 'partially_refunded'::order_status end where id = p_order;
  update tickets set status = 'cancelled' where order_id = p_order;
  perform release_order_stock(p_order);
  perform leave_event_if_no_ticket(v_order.event_id, v_order.buyer_id);
  return v_refund; -- all fields are null for a free booking
end $$;

create or replace function compute_due_payouts() returns setof payouts
language plpgsql security definer set search_path = public, private, extensions as $$
declare
  v_event record;
  v_gross bigint;
  v_refunded bigint;
  v_commission bigint;
  v_tds bigint;
  v_bps int;
begin
  for v_event in
    select e.id, e.organizer_id, e.ends_at, o.commission_bps, o.payout_hold_days, o.kyc_status
    from events e join organizers o on o.id = e.organizer_id
    where e.status in ('ended', 'published') and e.ends_at < now()
      and not exists (select 1 from payouts p where p.event_id = e.id)
  loop
    -- Bookings the buyer cancelled count (their refund is taken off below). Orders refunded in full
    -- for another reason, such as a failed payment, never reached the organizer's share.
    select coalesce(sum(o.subtotal_paise - o.discount_paise), 0) into v_gross
    from orders o
    where o.event_id = v_event.id
      and (o.status in ('paid', 'partially_refunded')
        or (o.status = 'refunded' and exists (select 1 from refunds r where r.order_id = o.id and r.reason like 'buyer_cancelled%')));
    select coalesce(sum(r.amount_paise), 0) into v_refunded
    from refunds r join orders o on o.id = r.order_id
    where o.event_id = v_event.id and r.reason like 'buyer_cancelled%';
    if v_gross - v_refunded <= 0 then continue; end if;

    v_bps := coalesce(v_event.commission_bps, setting_int('commission_bps'), 0);
    v_commission := ((v_gross - v_refunded) * v_bps) / 10000;
    v_tds := ((v_gross - v_refunded) * coalesce(setting_int('payout_tds_bps'), 0)) / 10000;

    return query
    insert into payouts (organizer_id, event_id, gross_paise, commission_paise, refunds_paise, tds_paise, net_paise, status, release_after)
    values (v_event.organizer_id, v_event.id, v_gross, v_commission, v_refunded, v_tds,
            v_gross - v_refunded - v_commission - v_tds,
            case when v_event.kyc_status = 'verified' then 'scheduled'::payout_status else 'on_hold'::payout_status end,
            v_event.ends_at + make_interval(days => v_event.payout_hold_days))
    returning *;
  end loop;
end $$;

-- ---------------------------------------------------------------------------
-- 4. At the door
-- ---------------------------------------------------------------------------

-- Check in with the short code printed on the ticket ("BS-7Q4K-229F": first and last 4 characters
-- of the ticket id), for broken cameras and cracked screens.
create or replace function check_in_by_code(p_event uuid, p_code text) returns jsonb
language plpgsql security definer set search_path = public, private, extensions as $$
declare
  v_code text := regexp_replace(upper(coalesce(p_code, '')), '[^0-9A-Z]', '', 'g');
  v_ids uuid[];
begin
  if not is_event_staff(p_event) then raise exception 'not_event_staff' using errcode = '42501'; end if;
  v_code := regexp_replace(v_code, '^BS', '');
  if v_code !~ '^[0-9A-F]{8}$' then return jsonb_build_object('result', 'invalid_code'); end if;
  select array_agg(id) into v_ids from (
    select id from tickets
     where event_id = p_event
       and upper(left(replace(id::text, '-', ''), 4) || right(id::text, 4)) = v_code
     limit 2) t;
  if v_ids is null then return jsonb_build_object('result', 'not_found'); end if;
  if cardinality(v_ids) > 1 then return jsonb_build_object('result', 'ambiguous_code'); end if;
  return check_in_ticket(v_ids[1], p_event);
end $$;

-- Totals across every scanner at the door.
create or replace function event_door_stats(p_event uuid) returns jsonb
language plpgsql stable security definer set search_path = public, private, extensions as $$
begin
  if not is_event_staff(p_event) then raise exception 'not_event_staff' using errcode = '42501'; end if;
  return (select jsonb_build_object('checked_in', count(*) filter (where status = 'checked_in'),
                                    'total', count(*) filter (where status <> 'cancelled'))
            from tickets where event_id = p_event);
end $$;

-- ---------------------------------------------------------------------------
-- 5. People and messages
-- ---------------------------------------------------------------------------

-- Your own full row, including the private fields other people can no longer select.
create or replace function my_profile() returns setof profiles
language sql stable security definer set search_path = public, private, extensions as $$
  select * from profiles where id = auth.uid();
$$;

create or replace function username_available(p_username text) returns boolean
language sql stable security definer set search_path = public, private, extensions as $$
  select p_username ~ '^[a-zA-Z0-9_.]{3,30}$'
     and not exists (select 1 from profiles where username = p_username::citext);
$$;

-- Changes: a declined request no longer blocks the pair for ever. The person who declined can reach
-- out at any time; the person who was declined can ask again after 30 days.
create or replace function send_connection_request(p_to uuid, p_note text default null, p_event uuid default null)
returns connections
language plpgsql security definer set search_path = public, private, extensions as $$
declare
  v_conn connections;
  v_today int;
  v_limit int;
begin
  if auth.uid() is null then raise exception 'not_signed_in' using errcode = '28000'; end if;
  if not is_active_account() then raise exception 'account_not_active' using errcode = '42501'; end if;
  if p_to = auth.uid() then raise exception 'cannot_connect_to_self' using errcode = '22023'; end if;
  if char_length(p_note) > 300 then raise exception 'note_too_long' using errcode = '22023'; end if;
  if is_blocked(auth.uid(), p_to) then raise exception 'not_allowed' using errcode = '42501'; end if;
  if not exists (select 1 from profiles where id = p_to and status = 'active') then raise exception 'not_found' using errcode = 'P0002'; end if;

  -- you may only reach people you can discover: discoverable profiles, or opted-in attendees of your event
  if not exists (select 1 from profiles where id = p_to and discoverable) and not share_open_event(auth.uid(), p_to) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;

  select count(*) into v_today from connections where requester_id = auth.uid() and created_at > now() - interval '1 day';
  v_limit := case when (select is_verified from profiles where id = auth.uid()) then 50 else 20 end;
  if v_today >= v_limit then raise exception 'daily_request_limit' using errcode = 'P0001'; end if;

  delete from connections
   where status = 'declined'
     and least(requester_id, addressee_id) = least(auth.uid(), p_to)
     and greatest(requester_id, addressee_id) = greatest(auth.uid(), p_to)
     and (addressee_id = auth.uid() or responded_at < now() - interval '30 days');

  insert into connections (requester_id, addressee_id, note, context_event_id)
  values (auth.uid(), p_to, nullif(trim(p_note), ''), p_event)
  returning * into v_conn;

  insert into notifications (recipient_id, kind, payload)
  values (p_to, 'connection_request', jsonb_build_object('connection_id', v_conn.id, 'from', auth.uid(),
          'name', (select full_name from profiles where id = auth.uid())));
  return v_conn;
exception when unique_violation then
  raise exception 'already_requested_or_connected' using errcode = 'P0001';
end $$;

create or replace function respond_to_connection(p_connection uuid, p_accept boolean)
returns connections
language plpgsql security definer set search_path = public, private, extensions as $$
declare
  v_conn connections;
begin
  update connections set status = case when p_accept then 'accepted'::connection_status else 'declined'::connection_status end,
                         responded_at = now()
  where id = p_connection and addressee_id = auth.uid() and status = 'pending'
  returning * into v_conn;
  if not found then raise exception 'not_found' using errcode = 'P0002'; end if;

  if p_accept then
    insert into notifications (recipient_id, kind, payload)
    values (v_conn.requester_id, 'connection_accepted', jsonb_build_object('connection_id', v_conn.id, 'by', auth.uid(),
            'name', (select full_name from profiles where id = auth.uid())));
  end if;
  return v_conn;
end $$;

-- Withdraw a request you sent, or end a connection. The other person is not told.
create or replace function remove_connection(p_connection uuid) returns void
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  delete from connections
   where id = p_connection
     and ((status = 'accepted' and auth.uid() in (requester_id, addressee_id))
       or (status = 'pending' and requester_id = auth.uid()));
  if not found then raise exception 'not_found' using errcode = 'P0002'; end if;
end $$;

-- Blocking now also ends an accepted connection, so unblocking later does not silently reconnect.
create or replace function block_user(p_target uuid) returns void
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  if auth.uid() is null then raise exception 'not_signed_in' using errcode = '28000'; end if;
  if p_target = auth.uid() then raise exception 'cannot_block_self' using errcode = '22023'; end if;
  insert into blocks (blocker_id, blocked_id) values (auth.uid(), p_target) on conflict do nothing;
  delete from connections
  where least(requester_id, addressee_id) = least(auth.uid(), p_target)
    and greatest(requester_id, addressee_id) = greatest(auth.uid(), p_target);
end $$;

-- Blocked people are invisible to each other, so their names need a function to list them.
create or replace function my_blocked_people() returns table (id uuid, full_name text, username text, blocked_at timestamptz)
language sql stable security definer set search_path = public, private, extensions as $$
  select p.id, p.full_name, p.username::text, b.created_at
    from blocks b join profiles p on p.id = b.blocked_id
   where b.blocker_id = auth.uid() order by b.created_at desc;
$$;

-- One row per chat I am in, newest first, with the last message and how many I have not read.
create or replace function my_conversations()
returns table (conversation_id uuid, kind conversation_type, event_id uuid, title text, other_id uuid, last_body text, last_at timestamptz, unread int)
language sql stable security definer set search_path = public, private, extensions as $$
  select c.id, c.kind, c.event_id, coalesce(e.title, other.full_name), other.id,
         case when last.deleted_at is null then last.body else 'Message deleted' end, last.created_at,
         (select count(*)::int from messages m
           where m.conversation_id = c.id and m.sender_id <> auth.uid() and m.deleted_at is null
             and m.created_at > coalesce(cm.last_read_at, '-infinity')
             and not is_blocked(auth.uid(), m.sender_id))
    from conversation_members cm
    join conversations c on c.id = cm.conversation_id
    left join events e on e.id = c.event_id
    left join lateral (select p.id, p.full_name from conversation_members o join profiles p on p.id = o.profile_id
                        where c.kind = 'direct' and o.conversation_id = c.id and o.profile_id <> auth.uid() limit 1) other on true
    left join lateral (select m.body, m.created_at, m.deleted_at from messages m
                        where m.conversation_id = c.id and not is_blocked(auth.uid(), m.sender_id)
                        order by m.created_at desc limit 1) last on true
   where cm.profile_id = auth.uid()
     and (other.id is null or not is_blocked(auth.uid(), other.id))
   order by last.created_at desc nulls last;
$$;

create or replace function mark_conversation_read(p_conversation uuid) returns void
language sql security definer set search_path = public, private, extensions as $$
  update conversation_members set last_read_at = now() where conversation_id = p_conversation and profile_id = auth.uid();
$$;

-- Deleting used to only set a flag, so the text could still be read through the API.
create or replace function delete_message(p_message uuid) returns void
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  update messages set deleted_at = now(), body = 'Message deleted', attachments = '[]'::jsonb
   where id = p_message and sender_id = auth.uid() and deleted_at is null;
  if not found then raise exception 'not_found' using errcode = 'P0002'; end if;
end $$;

-- Close the account: personal details are wiped, bookings and payments are kept for tax records.
-- The account-delete Edge Function calls this first, then removes the sign-in.
create or replace function close_my_account() returns void
language plpgsql security definer set search_path = public, private, extensions as $$
declare
  me uuid := auth.uid();
begin
  if me is null then raise exception 'not_signed_in' using errcode = '28000'; end if;
  if exists (select 1 from admin_users where profile_id = me) then raise exception 'admin_account' using errcode = 'P0001'; end if;
  if exists (select 1 from organizer_members where profile_id = me and role = 'owner') then raise exception 'owns_organizer' using errcode = 'P0001'; end if;
  if exists (select 1 from tickets t join events e on e.id = t.event_id
              where t.holder_id = me and t.status = 'valid' and e.status = 'published' and e.ends_at > now()) then
    raise exception 'has_upcoming_tickets' using errcode = 'P0001';
  end if;

  update messages set body = 'Message deleted', attachments = '[]'::jsonb, deleted_at = coalesce(deleted_at, now()) where sender_id = me;
  delete from posts where author_id = me;
  delete from reviews where profile_id = me;
  delete from profile_sections where profile_id = me;
  delete from profile_interests where profile_id = me;
  delete from connections where me in (requester_id, addressee_id);
  delete from blocks where blocker_id = me;
  delete from event_attendance where profile_id = me;
  delete from conversation_members where profile_id = me;
  delete from organizer_members where profile_id = me;
  delete from notifications where recipient_id = me;
  delete from device_tokens where profile_id = me;
  delete from saved_items where profile_id = me;
  update profiles set status = 'deleted', full_name = 'Deleted member', username = ('deleted_' || left(replace(me::text, '-', ''), 20))::citext,
    date_of_birth = '1900-01-01', city = null, bio = null, headline = null, avatar_url = null, is_verified = false,
    discoverable = false, default_attendee_visibility = false, marketing_consent = false
  where id = me;
end $$;

-- ---------------------------------------------------------------------------
-- 6. Moderation and admin
-- ---------------------------------------------------------------------------
create or replace function set_account_status(p_profile uuid, p_status account_status, p_reason text) returns void
language plpgsql security definer set search_path = public, private, extensions as $$
declare v_before account_status;
begin
  if not is_admin(array['super_admin', 'moderator']::admin_role[]) then raise exception 'not_allowed' using errcode = '42501'; end if;
  if p_status = 'deleted' then raise exception 'bad_status' using errcode = '22023'; end if;
  if coalesce(trim(p_reason), '') = '' then raise exception 'reason_required' using errcode = 'P0001'; end if;
  if p_profile = auth.uid() or exists (select 1 from admin_users where profile_id = p_profile) then
    raise exception 'cannot_change_admin' using errcode = 'P0001';
  end if;
  select status into v_before from profiles where id = p_profile and status <> 'deleted' for update;
  if not found then raise exception 'not_found' using errcode = 'P0002'; end if;
  update profiles set status = p_status where id = p_profile;
  insert into audit_logs (actor_id, action, target_type, target_id, before, after)
  values (auth.uid(), 'SET_STATUS', 'profiles', p_profile::text, jsonb_build_object('status', v_before), jsonb_build_object('status', p_status, 'reason', p_reason));
end $$;

create or replace function admin_organizers() returns table (
  id uuid, name text, kind text, kyc_status kyc_status, kyc_note text, pan_last4 text, gstin text,
  has_payout_account boolean, commission_bps int, events_count bigint, created_at timestamptz)
language plpgsql stable security definer set search_path = public, private, extensions as $$
begin
  if not is_admin(array['super_admin', 'moderator', 'finance']::admin_role[]) then raise exception 'not_allowed' using errcode = '42501'; end if;
  return query
    select o.id, o.name, o.kind, o.kyc_status, o.kyc_note, o.pan_last4, o.gstin, o.razorpay_account_id is not null, o.commission_bps,
           (select count(*) from events e where e.organizer_id = o.id), o.created_at
      from organizers o order by (o.kyc_status = 'pending') desc, o.created_at desc limit 200;
end $$;

create or replace function review_organizer(p_organizer uuid, p_status kyc_status, p_note text default null) returns kyc_status
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  if not is_admin(array['super_admin', 'finance']::admin_role[]) then raise exception 'not_allowed' using errcode = '42501'; end if;
  if p_status = 'rejected' and coalesce(trim(p_note), '') = '' then raise exception 'reason_required' using errcode = 'P0001'; end if;
  update organizers set kyc_status = p_status, kyc_note = nullif(trim(p_note), '') where id = p_organizer; -- audited by trigger
  if not found then raise exception 'not_found' using errcode = 'P0002'; end if;
  insert into notifications (recipient_id, kind, payload)
  select m.profile_id, 'organizer_' || p_status::text, jsonb_build_object('organizer_id', p_organizer, 'note', p_note)
    from organizer_members m where m.organizer_id = p_organizer and m.role = 'owner' and p_status in ('verified', 'rejected');
  return p_status;
end $$;

create or replace function feature_event(p_event uuid, p_featured boolean) returns void
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  if not is_admin(array['super_admin', 'moderator']::admin_role[]) then raise exception 'not_allowed' using errcode = '42501'; end if;
  update events set is_featured = p_featured where id = p_event and status = 'published';
  if not found then raise exception 'not_found' using errcode = 'P0002'; end if;
  insert into audit_logs (actor_id, action, target_type, target_id, after)
  values (auth.uid(), 'FEATURE', 'events', p_event::text, jsonb_build_object('is_featured', p_featured));
end $$;

-- Publishing an event or sending it back is an admin decision, so it belongs in the audit log.
create or replace function private.audit_event_review() returns trigger
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  insert into audit_logs (actor_id, action, target_type, target_id, before, after)
  values (auth.uid(), 'REVIEW', 'events', new.id::text, jsonb_build_object('status', old.status),
          jsonb_build_object('status', new.status, 'reason', new.review_note));
  return new;
end $$;
create trigger events_audit_review after update on events for each row
  when (old.status = 'in_review' and new.status is distinct from old.status and new.status in ('published', 'draft'))
  execute function private.audit_event_review();

-- Take a reported post, review or message out of view.
create or replace function hide_content(p_type report_target, p_id uuid) returns void
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  if not is_admin(array['super_admin', 'moderator']::admin_role[]) then raise exception 'not_allowed' using errcode = '42501'; end if;
  case p_type
    when 'post' then update posts set is_hidden = true where id = p_id;
    when 'review' then update reviews set is_hidden = true where id = p_id;
    when 'message' then update messages set deleted_at = coalesce(deleted_at, now()), body = 'Message deleted', attachments = '[]'::jsonb where id = p_id;
    else raise exception 'cannot_hide' using errcode = '22023';
  end case;
  insert into audit_logs (actor_id, action, target_type, target_id) values (auth.uid(), 'HIDE', p_type::text, p_id::text);
end $$;

create or replace function admin_overview() returns jsonb
language plpgsql stable security definer set search_path = public, private, extensions as $$
begin
  if not is_admin() then raise exception 'not_allowed' using errcode = '42501'; end if;
  return jsonb_build_object(
    'members', (select count(*) from profiles where status = 'active'),
    'live_events', (select count(*) from events where status = 'published' and ends_at > now()),
    'in_review', (select count(*) from events where status = 'in_review'),
    'open_reports', (select count(*) from reports where status = 'open'),
    'tickets_30d', (select count(*) from tickets where status <> 'cancelled' and created_at > now() - interval '30 days'),
    'sales_30d_paise', (select coalesce(sum(total_paise), 0) from orders where status in ('paid', 'partially_refunded') and paid_at > now() - interval '30 days'),
    'refunds_waiting', (select count(*) from refunds where status in ('requested', 'processing')),
    'refunds_failed', (select count(*) from refunds where status = 'failed'));
end $$;

-- ---------------------------------------------------------------------------
-- 7. Automatic notifications and guards
-- ---------------------------------------------------------------------------
create or replace function private.notify_announcement() returns trigger
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  insert into notifications (recipient_id, kind, payload)
  select distinct t.holder_id, 'announcement', jsonb_build_object('event_id', new.event_id, 'title', new.title, 'body', left(new.body, 200))
    from tickets t where t.event_id = new.event_id and t.status <> 'cancelled' and t.holder_id <> new.author_id;
  return new;
end $$;
create trigger announcements_notify after insert on announcements for each row execute function private.notify_announcement();

-- A new time or place matters to everyone who booked.
create or replace function private.notify_event_change() returns trigger
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  insert into notifications (recipient_id, kind, payload)
  select distinct t.holder_id, 'event_updated',
         jsonb_build_object('event_id', new.id, 'title', new.title, 'starts_at', new.starts_at,
                            'time_changed', old.starts_at is distinct from new.starts_at,
                            'place_changed', old.venue_id is distinct from new.venue_id or old.mode is distinct from new.mode)
    from tickets t where t.event_id = new.id and t.status = 'valid';
  return new;
end $$;
create trigger events_notify_change after update on events for each row
  when (new.status = 'published' and old.status = 'published' and new.ends_at > now()
        and (old.starts_at is distinct from new.starts_at or old.venue_id is distinct from new.venue_id or old.mode is distinct from new.mode))
  execute function private.notify_event_change();

create or replace function private.notify_refund() returns trigger
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  insert into notifications (recipient_id, kind, payload)
  select o.buyer_id, 'refund_processed', jsonb_build_object('order_id', o.id, 'event_id', o.event_id, 'amount_paise', new.amount_paise)
    from orders o where o.id = new.order_id;
  return new;
end $$;
create trigger refunds_notify after update on refunds for each row
  when (new.status = 'processed' and old.status is distinct from new.status) execute function private.notify_refund();

create or replace function private.snapshot_report() returns trigger
language plpgsql security definer set search_path = public, private, extensions as $$
begin
  new.snapshot := left(case new.target_type
    when 'message' then (select body from messages where id = new.target_id)
    when 'post' then (select body from posts where id = new.target_id)
    when 'review' then (select body from reviews where id = new.target_id)
    when 'profile' then (select concat_ws(' · ', full_name, '@' || username::text, headline, bio) from profiles where id = new.target_id)
    when 'event' then (select concat_ws(' · ', title, summary) from events where id = new.target_id)
    when 'organizer' then (select name from organizers where id = new.target_id)
  end, 2000);
  return new;
end $$;
create trigger reports_snapshot before insert on reports for each row execute function private.snapshot_report();

-- Once a ticket type has sold, its price is fixed.
create or replace function private.guard_tier_price() returns trigger
language plpgsql set search_path = public, private, extensions as $$
begin
  raise exception 'price_locked' using errcode = 'P0001';
end $$;
create trigger ticket_tiers_price_lock before update on ticket_tiers for each row
  when (old.sold > 0 and new.price_paise is distinct from old.price_paise) execute function private.guard_tier_price();

-- Flood guard: nobody types this fast.
create or replace function private.limit_posting() returns trigger
language plpgsql security definer set search_path = public, private, extensions as $$
declare v_n int;
begin
  if tg_table_name = 'messages' then
    select count(*) into v_n from messages where sender_id = auth.uid() and created_at > now() - interval '1 minute';
    if v_n >= 30 then raise exception 'slow_down' using errcode = 'P0001'; end if;
  elsif tg_table_name = 'posts' then
    select count(*) into v_n from posts where author_id = auth.uid() and created_at > now() - interval '10 minutes';
    if v_n >= 10 then raise exception 'slow_down' using errcode = 'P0001'; end if;
  else
    select count(*) into v_n from reports where reporter_id = auth.uid() and created_at > now() - interval '1 day';
    if v_n >= 30 then raise exception 'slow_down' using errcode = 'P0001'; end if;
  end if;
  return new;
end $$;
create trigger messages_limit before insert on messages for each row execute function private.limit_posting();
create trigger posts_limit before insert on posts for each row execute function private.limit_posting();
create trigger reports_limit before insert on reports for each row execute function private.limit_posting();

-- ---------------------------------------------------------------------------
-- 8. Policies
-- ---------------------------------------------------------------------------

-- Suspended and banned accounts can still sign in to see their tickets, but cannot post.
create policy messages_active_only on messages as restrictive for insert with check (private.is_active_account());
create policy posts_active_only on posts as restrictive for insert with check (private.is_active_account());
create policy reviews_active_only on reviews as restrictive for insert with check (private.is_active_account());
create policy announcements_active_only on announcements as restrictive for insert with check (private.is_active_account());

-- A direct chat needs a live connection, not just the absence of a block.
create policy messages_direct_connected on messages as restrictive for insert with check (
  not exists (
    select 1 from conversation_members other
    join conversations c on c.id = other.conversation_id
    where other.conversation_id = messages.conversation_id and other.profile_id <> auth.uid()
      and c.kind = 'direct' and not private.are_connected(auth.uid(), other.profile_id))
);

-- The owner-editable fields are now limited by column grants below, so these only pick rows.
drop policy organizers_update on organizers;
create policy organizers_update on organizers for update
  using (private.is_org_member(id, array['owner', 'manager']::org_role[]))
  with check (private.is_org_member(id, array['owner', 'manager']::org_role[]));
drop policy profiles_update on profiles;
create policy profiles_update on profiles for update
  using (id = auth.uid() and status = 'active') with check (id = auth.uid() and status = 'active');
drop policy events_update on events;
create policy events_update on events for update
  using (private.is_org_member(organizer_id, array['owner', 'manager']::org_role[]))
  with check (private.is_org_member(organizer_id, array['owner', 'manager']::org_role[]));
-- The old version looked itself up inside its own policy, which Postgres rejects as infinite
-- recursion, so organizers could never edit a ticket type. The price rule moves to a trigger.
drop policy tiers_update on ticket_tiers;
create policy tiers_update on ticket_tiers for update
  using (private.is_event_staff(event_id, array['owner', 'manager']::org_role[]))
  with check (private.is_event_staff(event_id, array['owner', 'manager']::org_role[]));
drop policy promo_staff on promo_codes;
create policy promo_staff on promo_codes for all
  using (private.is_event_staff(event_id, array['owner', 'manager']::org_role[]))
  with check (private.is_event_staff(event_id, array['owner', 'manager']::org_role[]));

-- ---------------------------------------------------------------------------
-- 9. Column grants: which fields the app may read and write directly
-- ---------------------------------------------------------------------------

-- Birthdays and consent settings are private; read your own with my_profile().
revoke select, insert, update, delete on profiles from anon, authenticated;
grant select (id, username, full_name, city, bio, headline, avatar_url, is_verified, status, discoverable, created_at, updated_at) on profiles to anon, authenticated;
grant insert (id, username, full_name, date_of_birth, city, bio, headline, avatar_url, discoverable, default_attendee_visibility, marketing_consent) on profiles to authenticated;
grant update (full_name, city, bio, headline, avatar_url, discoverable, default_attendee_visibility, marketing_consent) on profiles to authenticated;

-- PAN, GSTIN, payout account, KYC notes and commission are not public. New organizers go through create_organizer.
revoke select, insert, update, delete on organizers from anon, authenticated;
grant select (id, name, slug, kind, description, logo_url, kyc_status, created_at) on organizers to anon, authenticated;
grant update (name, slug, kind, description, logo_url) on organizers to authenticated;

-- The join link of an online event only comes from event_online_link(), for ticket holders.
revoke select, insert, update, delete on events from anon, authenticated;
grant select (id, organizer_id, venue_id, category_id, title, slug, summary, description, cover_url, mode, starts_at, ends_at, timezone, city,
              status, is_featured, refund_policy, community_settings, published_at, cancelled_reason, search, created_at, updated_at) on events to anon, authenticated;
grant insert (id, organizer_id, venue_id, category_id, title, slug, summary, description, cover_url, mode, online_url, starts_at, ends_at, timezone, city,
              status, refund_policy, community_settings) on events to authenticated;
grant update (venue_id, category_id, title, slug, summary, description, cover_url, mode, online_url, starts_at, ends_at, timezone, city,
              refund_policy, community_settings) on events to authenticated;
grant delete on events to authenticated; -- admins only, by policy

revoke insert, update on ticket_tiers from anon, authenticated;
grant insert (id, event_id, name, description, price_paise, quantity, max_per_order, sales_start, sales_end, sort) on ticket_tiers to authenticated;
grant update (name, description, price_paise, quantity, max_per_order, sales_start, sales_end, sort) on ticket_tiers to authenticated;
revoke insert, update on promo_codes from anon, authenticated;
grant insert (id, event_id, code, kind, value, max_uses, valid_until) on promo_codes to authenticated;
grant update (code, kind, value, max_uses, valid_until) on promo_codes to authenticated;

-- Membership and mute are managed by the server; reading a chat goes through mark_conversation_read().
revoke insert, update, delete on conversation_members from anon, authenticated;
revoke update on event_attendance from anon, authenticated; -- set_attendee_visibility()
revoke insert, update on messages from anon, authenticated;  -- delete_message()
grant insert (id, conversation_id, sender_id, body, attachments) on messages to authenticated;
revoke insert, update on posts from anon, authenticated;
grant insert (id, event_id, author_id, body, media) on posts to authenticated;
grant update (is_hidden) on posts to authenticated;
revoke insert, update on reviews from anon, authenticated;
grant insert (id, event_id, profile_id, rating, body) on reviews to authenticated;
grant update (rating, body) on reviews to authenticated;
revoke insert, update on notifications from anon, authenticated;
grant update (read_at) on notifications to authenticated;
revoke insert, update on reports from anon, authenticated;   -- resolve_report()
grant insert (id, reporter_id, target_type, target_id, reason, details, severity) on reports to authenticated;

-- ---------------------------------------------------------------------------
-- 10. Function grants
-- ---------------------------------------------------------------------------
revoke execute on function
  release_my_hold(uuid), check_in_by_code(uuid, text), event_door_stats(uuid), my_profile(), username_available(text),
  remove_connection(uuid), my_blocked_people(), my_conversations(), mark_conversation_read(uuid), delete_message(uuid), close_my_account(),
  set_account_status(uuid, account_status, text), admin_organizers(), review_organizer(uuid, kyc_status, text), feature_event(uuid, boolean),
  hide_content(report_target, uuid), admin_overview(), requeue_stuck_refunds()
from public, anon, authenticated;
grant execute on function
  release_my_hold(uuid), check_in_by_code(uuid, text), event_door_stats(uuid), my_profile(), username_available(text),
  remove_connection(uuid), my_blocked_people(), my_conversations(), mark_conversation_read(uuid), delete_message(uuid), close_my_account(),
  set_account_status(uuid, account_status, text), admin_organizers(), review_organizer(uuid, kyc_status, text), feature_event(uuid, boolean),
  hide_content(report_target, uuid), admin_overview()
to authenticated;
grant execute on function requeue_stuck_refunds() to service_role;

-- ---------------------------------------------------------------------------
-- 11. Live updates and faster policies
-- ---------------------------------------------------------------------------

-- Without this, chat messages only appear after reopening the screen.
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'messages') then
      alter publication supabase_realtime add table public.messages;
    end if;
    if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'notifications') then
      alter publication supabase_realtime add table public.notifications;
    end if;
  end if;
end $$;

-- "(select auth.uid())" is worked out once per query; a bare auth.uid() runs again for every row.
do $$
declare
  p record;
  v_using text;
  v_check text;
begin
  for p in select schemaname, tablename, policyname, qual, with_check from pg_policies
            where schemaname = 'public' and (qual like '%auth.uid()%' or with_check like '%auth.uid()%')
              and coalesce(qual, '') not like '%SELECT auth.uid()%' and coalesce(with_check, '') not like '%SELECT auth.uid()%'
  loop
    v_using := replace(p.qual, 'auth.uid()', '(select auth.uid())');
    v_check := replace(p.with_check, 'auth.uid()', '(select auth.uid())');
    execute format('alter policy %I on %I.%I', p.policyname, p.schemaname, p.tablename)
      || case when v_using is not null then format(' using (%s)', v_using) else '' end
      || case when v_check is not null then format(' with check (%s)', v_check) else '' end;
  end loop;
end $$;
