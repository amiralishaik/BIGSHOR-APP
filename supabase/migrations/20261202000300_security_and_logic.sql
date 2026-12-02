-- Row-level security and the core business functions.
-- Rule: clients may read and write directly only where a policy below allows it.
-- Anything touching stock, money or other people's data goes through a SECURITY DEFINER function.

-- ---------------------------------------------------------------------------
-- Access helpers
-- ---------------------------------------------------------------------------
create or replace function is_admin(roles admin_role[] default null) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from admin_users a
    where a.profile_id = auth.uid() and (roles is null or a.role = any (roles))
  );
$$;

create or replace function is_org_member(org uuid, roles org_role[] default null) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from organizer_members m
    where m.organizer_id = org and m.profile_id = auth.uid() and (roles is null or m.role = any (roles))
  );
$$;

create or replace function is_event_staff(evt uuid, roles org_role[] default null) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from events e where e.id = evt and is_org_member(e.organizer_id, roles));
$$;

-- true if either person has blocked the other
create or replace function is_blocked(a uuid, b uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from blocks
    where (blocker_id = a and blocked_id = b) or (blocker_id = b and blocked_id = a)
  );
$$;

create or replace function has_ticket(evt uuid, who uuid default auth.uid()) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from tickets t where t.event_id = evt and t.holder_id = who and t.status <> 'cancelled');
$$;

create or replace function are_connected(a uuid, b uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from connections c
    where c.status = 'accepted'
      and least(c.requester_id, c.addressee_id) = least(a, b)
      and greatest(c.requester_id, c.addressee_id) = greatest(a, b)
  );
$$;

-- both people hold tickets for one event and the viewer may see that event's attendee list
create or replace function share_open_event(viewer uuid, other uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1
    from event_attendance mine
    join event_attendance theirs on theirs.event_id = mine.event_id and theirs.profile_id = other
    join events e on e.id = mine.event_id
    where mine.profile_id = viewer
      and theirs.visible_in_directory
      and has_ticket(e.id, viewer) and has_ticket(e.id, other)
      and (e.community_settings ->> 'attendee_list')::boolean
      and now() < e.ends_at + make_interval(days => coalesce((e.community_settings ->> 'networking_closes_days_after')::int, 30))
  );
$$;

-- can the current user see a profile section with this visibility, owned by owner?
create or replace function can_see(owner uuid, vis visibility_level) returns boolean
language sql stable security definer set search_path = public as $$
  select case
    when auth.uid() = owner then true
    when is_blocked(auth.uid(), owner) then false
    when vis = 'public' then true
    when vis = 'connections' then are_connected(auth.uid(), owner)
    when vis = 'event_attendees' then are_connected(auth.uid(), owner) or share_open_event(auth.uid(), owner)
    else false
  end;
$$;

-- policies on conversation tables use this to avoid querying their own table (which would recurse)
create or replace function is_conversation_member(conv uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from conversation_members m where m.conversation_id = conv and m.profile_id = auth.uid());
$$;

create or replace function setting_int(k text) returns int
language sql stable security definer set search_path = public as $$
  select (value #>> '{}')::int from platform_settings where key = k;
$$;

-- ---------------------------------------------------------------------------
-- Row-level security
-- ---------------------------------------------------------------------------
alter table profiles enable row level security;
alter table profile_sections enable row level security;
alter table interests enable row level security;
alter table profile_interests enable row level security;
alter table admin_users enable row level security;
alter table organizers enable row level security;
alter table organizer_members enable row level security;
alter table categories enable row level security;
alter table venues enable row level security;
alter table events enable row level security;
alter table speakers enable row level security;
alter table event_sessions enable row level security;
alter table ticket_tiers enable row level security;
alter table promo_codes enable row level security;
alter table orders enable row level security;
alter table order_items enable row level security;
alter table tickets enable row level security;
alter table payments enable row level security;
alter table refunds enable row level security;
alter table payouts enable row level security;
alter table event_attendance enable row level security;
alter table connections enable row level security;
alter table blocks enable row level security;
alter table conversations enable row level security;
alter table conversation_members enable row level security;
alter table messages enable row level security;
alter table posts enable row level security;
alter table announcements enable row level security;
alter table reviews enable row level security;
alter table reports enable row level security;
alter table notifications enable row level security;
alter table device_tokens enable row level security;
alter table news_articles enable row level security;
alter table saved_items enable row level security;
alter table platform_settings enable row level security;
alter table audit_logs enable row level security;

-- profiles: basic card (name, photo, headline) is visible unless blocked or banned
create policy profiles_read on profiles for select using (
  id = auth.uid() or is_admin()
  or (status = 'active' and not is_blocked(auth.uid(), id) and (discoverable or are_connected(auth.uid(), id) or share_open_event(auth.uid(), id)))
);
create policy profiles_insert on profiles for insert with check (id = auth.uid());
create policy profiles_update on profiles for update using (id = auth.uid()) with check (id = auth.uid() and is_verified = (select p.is_verified from profiles p where p.id = auth.uid()) and status = 'active');
create policy profiles_admin on profiles for update using (is_admin(array['super_admin', 'moderator', 'support']::admin_role[]));

create policy sections_read on profile_sections for select using (can_see(profile_id, visibility) or is_admin());
create policy sections_write on profile_sections for all using (profile_id = auth.uid()) with check (profile_id = auth.uid());

create policy interests_read on interests for select using (true);
create policy interests_admin on interests for all using (is_admin(array['super_admin']::admin_role[]));
create policy pi_read on profile_interests for select using (true);
create policy pi_write on profile_interests for all using (profile_id = auth.uid()) with check (profile_id = auth.uid());

create policy admin_users_read on admin_users for select using (profile_id = auth.uid() or is_admin(array['super_admin']::admin_role[]));
create policy admin_users_write on admin_users for all using (is_admin(array['super_admin']::admin_role[]));

-- organizers: public profile, edited by owner/manager; KYC fields changed only by functions/admin
create policy organizers_read on organizers for select using (true);
create policy organizers_insert on organizers for insert with check (created_by = auth.uid() and kyc_status = 'not_started' and commission_bps is null);
create policy organizers_update on organizers for update
  using (is_org_member(id, array['owner', 'manager']::org_role[]))
  with check (kyc_status = (select o.kyc_status from organizers o where o.id = organizers.id)
              and commission_bps is not distinct from (select o.commission_bps from organizers o where o.id = organizers.id));
create policy organizers_admin on organizers for update using (is_admin(array['super_admin', 'moderator', 'finance']::admin_role[]));

create policy org_members_read on organizer_members for select using (profile_id = auth.uid() or is_org_member(organizer_id) or is_admin());
create policy org_members_write on organizer_members for all using (is_org_member(organizer_id, array['owner']::org_role[])) with check (is_org_member(organizer_id, array['owner']::org_role[]));

create policy categories_read on categories for select using (true);
create policy categories_admin on categories for all using (is_admin(array['super_admin']::admin_role[]));
create policy venues_read on venues for select using (true);
create policy venues_write on venues for insert with check (auth.uid() is not null);

-- events: published/ended/cancelled are public; drafts only for staff and admins
create policy events_read on events for select using (status in ('published', 'ended', 'cancelled') or is_org_member(organizer_id) or is_admin());
create policy events_insert on events for insert with check (is_org_member(organizer_id, array['owner', 'manager']::org_role[]) and status in ('draft', 'in_review'));
-- staff edit details directly; status changes go through publish_event / cancel_event
create policy events_update on events for update
  using (is_org_member(organizer_id, array['owner', 'manager']::org_role[]))
  with check (is_featured = (select e.is_featured from events e where e.id = events.id)
              and status = (select e.status from events e where e.id = events.id));
create policy events_admin on events for all using (is_admin(array['super_admin', 'moderator']::admin_role[]));

create policy speakers_read on speakers for select using (exists (select 1 from events e where e.id = event_id));
create policy speakers_write on speakers for all using (is_event_staff(event_id, array['owner', 'manager']::org_role[])) with check (is_event_staff(event_id, array['owner', 'manager']::org_role[]));
create policy sessions_read on event_sessions for select using (exists (select 1 from events e where e.id = event_id));
create policy sessions_write on event_sessions for all using (is_event_staff(event_id, array['owner', 'manager']::org_role[])) with check (is_event_staff(event_id, array['owner', 'manager']::org_role[]));

create policy tiers_read on ticket_tiers for select using (exists (select 1 from events e where e.id = event_id));
create policy tiers_insert on ticket_tiers for insert with check (is_event_staff(event_id, array['owner', 'manager']::org_role[]) and sold = 0);
create policy tiers_update on ticket_tiers for update using (is_event_staff(event_id, array['owner', 'manager']::org_role[]))
  with check (sold = (select t.sold from ticket_tiers t where t.id = ticket_tiers.id)
              and (sold = 0 or price_paise = (select t.price_paise from ticket_tiers t where t.id = ticket_tiers.id)));

-- promo codes are never listed to buyers; they are checked inside create_order_with_hold
create policy promo_staff on promo_codes for all using (is_event_staff(event_id, array['owner', 'manager']::org_role[])) with check (is_event_staff(event_id, array['owner', 'manager']::org_role[]) and used = 0);

-- orders and tickets: buyer, event staff (read), finance admins. All writes go through functions.
create policy orders_read on orders for select using (buyer_id = auth.uid() or is_event_staff(event_id, array['owner', 'manager']::org_role[]) or is_admin());
create policy order_items_read on order_items for select using (exists (select 1 from orders o where o.id = order_id));
create policy tickets_read on tickets for select using (holder_id = auth.uid() or is_event_staff(event_id) or is_admin());
create policy payments_read on payments for select using (exists (select 1 from orders o where o.id = order_id and o.buyer_id = auth.uid()) or is_admin(array['super_admin', 'finance']::admin_role[]));
create policy refunds_read on refunds for select using (exists (select 1 from orders o where o.id = order_id and (o.buyer_id = auth.uid() or is_event_staff(o.event_id, array['owner', 'manager']::org_role[]))) or is_admin());
create policy payouts_read on payouts for select using (is_org_member(organizer_id, array['owner', 'manager']::org_role[]) or is_admin(array['super_admin', 'finance']::admin_role[]));
create policy payouts_admin on payouts for update using (is_admin(array['super_admin', 'finance']::admin_role[]));

-- attendance: own row; others' rows only when they opted in and you share the open event
create policy attendance_read on event_attendance for select using (
  profile_id = auth.uid() or is_event_staff(event_id) or is_admin()
  or (visible_in_directory and share_open_event(auth.uid(), profile_id) and has_ticket(event_id) and not is_blocked(auth.uid(), profile_id))
);
create policy attendance_update on event_attendance for update using (profile_id = auth.uid()) with check (profile_id = auth.uid());

create policy connections_read on connections for select using (requester_id = auth.uid() or addressee_id = auth.uid());
-- inserts and status changes go through send_connection_request / respond_to_connection

create policy blocks_read on blocks for select using (blocker_id = auth.uid());
create policy blocks_delete on blocks for delete using (blocker_id = auth.uid());

create policy conversations_read on conversations for select using (is_conversation_member(id));
create policy conv_members_read on conversation_members for select using (is_conversation_member(conversation_id));
create policy conv_members_update on conversation_members for update using (profile_id = auth.uid()) with check (profile_id = auth.uid());

create policy messages_read on messages for select using (
  is_conversation_member(conversation_id)
  and not is_blocked(auth.uid(), sender_id)
);
create policy messages_insert on messages for insert with check (
  sender_id = auth.uid()
  and exists (select 1 from conversation_members m where m.conversation_id = messages.conversation_id and m.profile_id = auth.uid() and not m.muted)
  and not exists ( -- direct chats close when either side blocks
    select 1 from conversation_members other
    join conversations c on c.id = other.conversation_id
    where other.conversation_id = messages.conversation_id and other.profile_id <> auth.uid()
      and c.kind = 'direct' and is_blocked(auth.uid(), other.profile_id))
  and not exists ( -- event chat must be open
    select 1 from conversations c join events e on e.id = c.event_id
    where c.id = messages.conversation_id and (e.community_settings ->> 'chat') <> 'open')
);
create policy messages_soft_delete on messages for update using (sender_id = auth.uid()) with check (sender_id = auth.uid());

create policy posts_read on posts for select using (
  not is_hidden and not is_blocked(auth.uid(), author_id)
  and (has_ticket(event_id) or is_event_staff(event_id) or is_admin())
);
create policy posts_insert on posts for insert with check (author_id = auth.uid() and (has_ticket(event_id) or is_event_staff(event_id)));
create policy posts_own on posts for delete using (author_id = auth.uid() or is_event_staff(event_id, array['owner', 'manager']::org_role[]));
create policy posts_moderate on posts for update using (is_event_staff(event_id, array['owner', 'manager']::org_role[]) or is_admin(array['moderator', 'super_admin']::admin_role[]));

create policy announcements_read on announcements for select using (exists (select 1 from events e where e.id = event_id));
create policy announcements_write on announcements for insert with check (author_id = auth.uid() and is_event_staff(event_id, array['owner', 'manager']::org_role[]));

create policy reviews_read on reviews for select using (not is_hidden or profile_id = auth.uid() or is_admin());
create policy reviews_insert on reviews for insert with check (
  profile_id = auth.uid()
  and exists (select 1 from tickets t join events e on e.id = t.event_id
              where t.event_id = reviews.event_id and t.holder_id = auth.uid() and t.status = 'checked_in' and e.ends_at < now())
);
create policy reviews_update on reviews for update using (profile_id = auth.uid()) with check (profile_id = auth.uid() and not is_hidden);

create policy reports_insert on reports for insert with check (reporter_id = auth.uid() and status = 'open' and moderator_id is null);
create policy reports_read on reports for select using (reporter_id = auth.uid() or is_admin(array['super_admin', 'moderator']::admin_role[]));
create policy reports_moderate on reports for update using (is_admin(array['super_admin', 'moderator']::admin_role[]));

create policy notifications_own on notifications for select using (recipient_id = auth.uid());
create policy notifications_mark_read on notifications for update using (recipient_id = auth.uid()) with check (recipient_id = auth.uid());
create policy device_tokens_own on device_tokens for all using (profile_id = auth.uid()) with check (profile_id = auth.uid());

create policy news_read on news_articles for select using (true);
create policy saved_own on saved_items for all using (profile_id = auth.uid()) with check (profile_id = auth.uid());

create policy settings_read on platform_settings for select using (true);
create policy settings_admin on platform_settings for update using (is_admin(array['super_admin']::admin_role[]));
create policy audit_read on audit_logs for select using (is_admin(array['super_admin']::admin_role[]));

-- ---------------------------------------------------------------------------
-- Audit trail for admin and money changes
-- ---------------------------------------------------------------------------
create or replace function audit_row() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into audit_logs (actor_id, action, target_type, target_id, before, after)
  values (auth.uid(), tg_op, tg_table_name,
          coalesce((case when tg_op = 'DELETE' then old.id else new.id end)::text, ''),
          case when tg_op in ('UPDATE', 'DELETE') then to_jsonb(old) end,
          case when tg_op in ('INSERT', 'UPDATE') then to_jsonb(new) end);
  return coalesce(new, old);
end $$;

create trigger audit_payouts after insert or update or delete on payouts for each row execute function audit_row();
create trigger audit_refunds after insert or update or delete on refunds for each row execute function audit_row();
create trigger audit_organizers after update on organizers for each row
  when (old.kyc_status is distinct from new.kyc_status or old.commission_bps is distinct from new.commission_bps)
  execute function audit_row();

create or replace function audit_settings() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into audit_logs (actor_id, action, target_type, target_id, before, after)
  values (auth.uid(), tg_op, 'platform_settings', new.key, to_jsonb(old), to_jsonb(new));
  return new;
end $$;
create trigger audit_platform_settings after update on platform_settings for each row execute function audit_settings();

-- ---------------------------------------------------------------------------
-- Booking
-- ---------------------------------------------------------------------------

-- Reserve tickets for a few minutes and create a pending order.
-- p_items: [{"tier_id": "...", "quantity": 2}, ...]
-- Tier rows are locked in a fixed order, so concurrent buyers queue instead of overselling.
create or replace function create_order_with_hold(p_event uuid, p_items jsonb, p_promo text default null)
returns orders
language plpgsql security definer set search_path = public as $$
declare
  v_event events;
  v_tier ticket_tiers;
  v_item record;
  v_promo promo_codes;
  v_subtotal int := 0;
  v_discount int := 0;
  v_fee int;
  v_fee_tax int;
  v_order orders;
  v_count int := 0;
begin
  if auth.uid() is null then raise exception 'not_signed_in' using errcode = '28000'; end if;
  if exists (select 1 from profiles where id = auth.uid() and status <> 'active') then
    raise exception 'account_not_active' using errcode = '42501';
  end if;

  select * into v_event from events where id = p_event;
  if not found or v_event.status <> 'published' then raise exception 'event_not_on_sale' using errcode = 'P0001'; end if;
  if v_event.ends_at < now() then raise exception 'event_ended' using errcode = 'P0001'; end if;

  if jsonb_typeof(p_items) <> 'array' or jsonb_array_length(p_items) = 0 then
    raise exception 'no_items' using errcode = '22023';
  end if;

  insert into orders (buyer_id, event_id, subtotal_paise, total_paise, hold_expires_at)
  values (auth.uid(), p_event, 0, 0, now() + make_interval(mins => coalesce(setting_int('hold_minutes'), 10)))
  returning * into v_order;

  for v_item in
    select (i ->> 'tier_id')::uuid as tier_id, sum((i ->> 'quantity')::int)::int as qty
    from jsonb_array_elements(p_items) i
    group by 1 order by 1 -- fixed lock order prevents deadlocks
  loop
    if v_item.qty is null or v_item.qty < 1 then raise exception 'bad_quantity' using errcode = '22023'; end if;

    select * into v_tier from ticket_tiers where id = v_item.tier_id and event_id = p_event for update;
    if not found then raise exception 'tier_not_found' using errcode = 'P0002'; end if;
    if v_tier.sales_start is not null and now() < v_tier.sales_start then raise exception 'sales_not_started' using errcode = 'P0001'; end if;
    if v_tier.sales_end is not null and now() > v_tier.sales_end then raise exception 'sales_ended' using errcode = 'P0001'; end if;
    if v_item.qty > v_tier.max_per_order then raise exception 'over_order_limit' using errcode = 'P0001'; end if;
    if v_tier.sold + v_item.qty > v_tier.quantity then raise exception 'sold_out' using errcode = 'P0001'; end if;

    update ticket_tiers set sold = sold + v_item.qty where id = v_tier.id;
    insert into order_items (order_id, tier_id, quantity, unit_price_paise) values (v_order.id, v_tier.id, v_item.qty, v_tier.price_paise);
    v_subtotal := v_subtotal + v_item.qty * v_tier.price_paise;
    v_count := v_count + v_item.qty;
  end loop;

  if p_promo is not null and p_promo <> '' then
    select * into v_promo from promo_codes where event_id = p_event and code = p_promo::citext for update;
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

-- Internal: mark an order paid and create its tickets, attendance row and event chat membership.
create or replace function issue_tickets(p_order uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_order orders;
  v_item order_items;
  v_conv uuid;
begin
  select * into v_order from orders where id = p_order for update;
  if v_order.status = 'paid' then return; end if; -- idempotent

  update orders set status = 'paid', paid_at = now() where id = p_order;

  for v_item in select * from order_items where order_id = p_order loop
    insert into tickets (order_id, event_id, tier_id, holder_id)
    select p_order, v_order.event_id, v_item.tier_id, v_order.buyer_id from generate_series(1, v_item.quantity);
  end loop;

  insert into event_attendance (event_id, profile_id, visible_in_directory)
  select v_order.event_id, v_order.buyer_id, p.default_attendee_visibility from profiles p where p.id = v_order.buyer_id
  on conflict do nothing;

  insert into conversations (kind, event_id) values ('event_group', v_order.event_id)
  on conflict (event_id) where kind = 'event_group' do nothing;
  select id into v_conv from conversations where kind = 'event_group' and event_id = v_order.event_id;
  insert into conversation_members (conversation_id, profile_id) values (v_conv, v_order.buyer_id) on conflict do nothing;

  insert into notifications (recipient_id, kind, payload)
  values (v_order.buyer_id, 'booking_confirmed', jsonb_build_object('order_id', p_order, 'event_id', v_order.event_id));
end $$;

-- Called only by the razorpay-webhook Edge Function (service role), after it verified the signature.
-- Safe to call twice for the same payment.
create or replace function record_payment(p_razorpay_order text, p_payment_id text, p_amount int, p_method text, p_raw jsonb)
returns order_status
language plpgsql security definer set search_path = public as $$
declare
  v_order orders;
  v_item order_items;
  v_ok boolean := true;
begin
  select * into v_order from orders where razorpay_order_id = p_razorpay_order for update;
  if not found then raise exception 'order_not_found' using errcode = 'P0002'; end if;

  insert into payments (order_id, razorpay_payment_id, amount_paise, method, status, raw)
  values (v_order.id, p_payment_id, p_amount, p_method, 'captured', p_raw)
  on conflict (razorpay_payment_id) do nothing;

  if v_order.status = 'paid' then return 'paid'; end if;

  if p_amount <> v_order.total_paise then
    update orders set status = 'needs_refund' where id = v_order.id;
    return 'needs_refund';
  end if;

  if v_order.status = 'expired' then
    -- hold ran out before payment landed: re-reserve if stock remains, otherwise refund
    for v_item in select * from order_items where order_id = v_order.id order by tier_id loop
      update ticket_tiers set sold = sold + v_item.quantity
      where id = v_item.tier_id and sold + v_item.quantity <= quantity;
      if not found then v_ok := false; end if;
    end loop;
    if not v_ok then
      -- raising rolls back any partial re-reservation (settle_payment catches this)
      raise exception 'stock_gone_refund_required' using errcode = 'P0001';
    end if;
  end if;

  perform issue_tickets(v_order.id);
  return 'paid';
end $$;

-- Wrapper the webhook uses: never lets a late payment oversell; flags the order for refund instead.
create or replace function settle_payment(p_razorpay_order text, p_payment_id text, p_amount int, p_method text, p_raw jsonb)
returns order_status
language plpgsql security definer set search_path = public as $$
declare
  v_status order_status;
begin
  begin
    v_status := record_payment(p_razorpay_order, p_payment_id, p_amount, p_method, p_raw);
  exception when sqlstate 'P0001' then
    -- the failed block rolled back any partial stock change; record the payment and flag for refund
    update orders set status = 'needs_refund' where razorpay_order_id = p_razorpay_order;
    insert into payments (order_id, razorpay_payment_id, amount_paise, method, status, raw)
    select id, p_payment_id, p_amount, p_method, 'captured', p_raw from orders where razorpay_order_id = p_razorpay_order
    on conflict (razorpay_payment_id) do nothing;
    v_status := 'needs_refund';
  end;
  return v_status;
end $$;

-- Runs every minute from pg_cron: give back stock from holds that ran out.
create or replace function release_expired_holds() returns int
language plpgsql security definer set search_path = public as $$
declare
  v_order orders;
  v_n int := 0;
begin
  for v_order in
    select * from orders where status = 'pending' and hold_expires_at < now()
    order by hold_expires_at for update skip locked
  loop
    update ticket_tiers t set sold = t.sold - oi.quantity
    from order_items oi where oi.order_id = v_order.id and oi.tier_id = t.id;
    if v_order.promo_code_id is not null then
      update promo_codes set used = used - 1 where id = v_order.promo_code_id and used > 0;
    end if;
    update orders set status = 'expired' where id = v_order.id;
    v_n := v_n + 1;
  end loop;
  return v_n;
end $$;

-- Create a business profile and make the caller its owner.
create or replace function create_organizer(p_name text, p_slug text, p_kind text default 'individual') returns organizers
language plpgsql security definer set search_path = public as $$
declare
  v_org organizers;
begin
  if auth.uid() is null then raise exception 'not_signed_in' using errcode = '28000'; end if;
  insert into organizers (name, slug, kind, created_by) values (p_name, p_slug, p_kind, auth.uid()) returning * into v_org;
  insert into organizer_members (organizer_id, profile_id, role) values (v_org.id, auth.uid(), 'owner');
  return v_org;
exception when unique_violation then
  raise exception 'slug_taken' using errcode = 'P0001';
end $$;

-- Publish: organizers with a verified business and 3+ approved events go live directly;
-- everyone else goes to the admin review queue. Unverified organizers may only run free events.
create or replace function publish_event(p_event uuid) returns event_status
language plpgsql security definer set search_path = public as $$
declare
  v_event events;
  v_org organizers;
  v_approved int;
  v_status event_status;
begin
  select * into v_event from events where id = p_event for update;
  if not found then raise exception 'not_found' using errcode = 'P0002'; end if;
  if not (is_org_member(v_event.organizer_id, array['owner', 'manager']::org_role[]) or is_admin(array['super_admin', 'moderator']::admin_role[])) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if v_event.status not in ('draft', 'in_review') then raise exception 'not_a_draft' using errcode = 'P0001'; end if;
  if v_event.mode = 'offline' and v_event.venue_id is null then raise exception 'venue_required' using errcode = 'P0001'; end if;
  if v_event.starts_at < now() then raise exception 'starts_in_past' using errcode = 'P0001'; end if;
  if not exists (select 1 from ticket_tiers where event_id = p_event) then raise exception 'no_ticket_tiers' using errcode = 'P0001'; end if;

  select * into v_org from organizers where id = v_event.organizer_id;
  if v_org.kyc_status <> 'verified' and exists (select 1 from ticket_tiers where event_id = p_event and price_paise > 0) then
    raise exception 'kyc_required_for_paid_events' using errcode = 'P0001';
  end if;

  select count(*) into v_approved from events where organizer_id = v_event.organizer_id and status in ('published', 'ended');
  v_status := case
    when is_admin(array['super_admin', 'moderator']::admin_role[]) then 'published'
    when v_org.kyc_status = 'verified' and v_approved >= 3 then 'published'
    else 'in_review'
  end;

  update events set status = v_status, published_at = case when v_status = 'published' then now() end where id = p_event;
  return v_status;
end $$;

-- Cancel: every paid order is queued for a full refund (fees included) and attendees are told.
create or replace function cancel_event(p_event uuid, p_reason text) returns int
language plpgsql security definer set search_path = public as $$
declare
  v_event events;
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

  update tickets set status = 'cancelled' where event_id = p_event and status = 'valid';
  update orders set status = 'needs_refund' where event_id = p_event and status = 'paid';
  get diagnostics v_n = row_count;

  insert into notifications (recipient_id, kind, payload)
  select distinct o.buyer_id, 'event_cancelled', jsonb_build_object('event_id', p_event, 'reason', p_reason)
  from orders o where o.event_id = p_event and o.status = 'needs_refund';

  -- pending holds give their stock back on the next cron run; block new orders now
  return v_n;
end $$;

-- Buyer cancels before the event. The refund follows the event's policy windows, e.g.
-- [{"hours_before":168,"percent":100},{"hours_before":24,"percent":50}] = 100% until 7 days before, 50% until 1 day before.
-- The convenience fee is kept. Stock goes back on sale.
create or replace function request_cancellation(p_order uuid) returns refunds
language plpgsql security definer set search_path = public as $$
declare
  v_order orders;
  v_event events;
  v_hours numeric;
  v_percent int := 0;
  v_amount int;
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
  v_hours := extract(epoch from (v_event.starts_at - now())) / 3600;
  for w in select * from jsonb_array_elements(v_event.refund_policy -> 'windows') order by (value ->> 'hours_before')::int desc loop
    if v_hours >= (w ->> 'hours_before')::numeric then v_percent := (w ->> 'percent')::int; exit; end if;
  end loop;
  if v_percent = 0 then raise exception 'not_refundable_now' using errcode = 'P0001'; end if;

  v_amount := ((v_order.subtotal_paise - v_order.discount_paise) * v_percent) / 100;
  if v_amount = 0 then raise exception 'nothing_to_refund' using errcode = 'P0001'; end if;

  insert into refunds (order_id, amount_paise, reason, initiated_by)
  values (p_order, v_amount, format('buyer_cancelled_%s_percent', v_percent), auth.uid())
  returning * into v_refund;

  update orders set status = case when v_percent = 100 then 'refunded'::order_status else 'partially_refunded'::order_status end where id = p_order;
  update tickets set status = 'cancelled' where order_id = p_order;
  update ticket_tiers t set sold = t.sold - oi.quantity from order_items oi where oi.order_id = p_order and oi.tier_id = t.id;
  if not has_ticket(v_order.event_id, v_order.buyer_id) then
    delete from conversation_members cm using conversations c
    where c.id = cm.conversation_id and c.event_id = v_order.event_id and c.kind = 'event_group' and cm.profile_id = v_order.buyer_id;
  end if;
  return v_refund;
end $$;

-- Service only: turn orders flagged needs_refund into full refund requests (everything captured comes back).
create or replace function queue_full_refunds() returns int
language plpgsql security definer set search_path = public as $$
declare
  v_order orders;
  v_paid int;
  v_n int := 0;
begin
  for v_order in select * from orders where status = 'needs_refund' for update skip locked loop
    select coalesce(sum(amount_paise), 0) into v_paid from payments where order_id = v_order.id and status = 'captured';
    if v_paid > 0 then
      insert into refunds (order_id, amount_paise, reason) values (v_order.id, v_paid, 'full_refund');
    end if;
    update orders set status = 'refunded' where id = v_order.id;
    v_n := v_n + 1;
  end loop;
  return v_n;
end $$;

-- Service only (nightly): create payout rows for events that ended more than the organizer's hold period ago.
-- gross = ticket revenue after discounts; buyer refunds come out of it; commission and TDS on what remains.
create or replace function compute_due_payouts() returns setof payouts
language plpgsql security definer set search_path = public as $$
declare
  v_event record;
  v_gross int;
  v_refunded int;
  v_commission int;
  v_tds int;
  v_bps int;
begin
  for v_event in
    select e.id, e.organizer_id, e.ends_at, o.commission_bps, o.payout_hold_days, o.kyc_status
    from events e join organizers o on o.id = e.organizer_id
    where e.status in ('ended', 'published') and e.ends_at < now()
      and not exists (select 1 from payouts p where p.event_id = e.id)
  loop
    select coalesce(sum(subtotal_paise - discount_paise), 0) into v_gross
    from orders where event_id = v_event.id and status in ('paid', 'partially_refunded', 'refunded');
    select coalesce(sum(r.amount_paise), 0) into v_refunded
    from refunds r join orders o on o.id = r.order_id
    where o.event_id = v_event.id and r.reason like 'buyer_cancelled%';
    -- full refunds (cancelled events, failed payments) never reached the organizer's share
    v_gross := v_gross - coalesce((select sum(subtotal_paise - discount_paise) from orders o
                                   where o.event_id = v_event.id and o.status = 'refunded'
                                     and not exists (select 1 from refunds r where r.order_id = o.id and r.reason like 'buyer_cancelled%')), 0);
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

-- Scanner check-in. Returns the result the scanner screen shows.
create or replace function check_in_ticket(p_ticket uuid, p_event uuid)
returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_ticket tickets;
  v_name text;
begin
  if not is_event_staff(p_event) then raise exception 'not_event_staff' using errcode = '42501'; end if;

  select * into v_ticket from tickets where id = p_ticket for update;
  if not found then return jsonb_build_object('result', 'not_found'); end if;
  if v_ticket.event_id <> p_event then return jsonb_build_object('result', 'wrong_event'); end if;
  if v_ticket.status = 'cancelled' then return jsonb_build_object('result', 'cancelled'); end if;

  select full_name into v_name from profiles where id = v_ticket.holder_id;

  if v_ticket.status = 'checked_in' then
    return jsonb_build_object('result', 'already_checked_in', 'at', v_ticket.checked_in_at, 'holder', v_name);
  end if;

  update tickets set status = 'checked_in', checked_in_at = now(), checked_in_by = auth.uid() where id = p_ticket;
  return jsonb_build_object('result', 'ok', 'holder', v_name, 'tier', (select name from ticket_tiers where id = v_ticket.tier_id));
end $$;

-- Online events: the join link only goes to ticket holders, from 30 minutes before the start.
create or replace function event_online_link(p_event uuid) returns text
language sql stable security definer set search_path = public as $$
  select e.online_url from events e
  where e.id = p_event and e.mode = 'online'
    and (is_event_staff(e.id) or (has_ticket(e.id) and now() >= e.starts_at - interval '30 minutes'));
$$;

-- ---------------------------------------------------------------------------
-- Networking
-- ---------------------------------------------------------------------------
create or replace function send_connection_request(p_to uuid, p_note text default null, p_event uuid default null)
returns connections
language plpgsql security definer set search_path = public as $$
declare
  v_conn connections;
  v_today int;
  v_limit int;
begin
  if auth.uid() is null then raise exception 'not_signed_in' using errcode = '28000'; end if;
  if p_to = auth.uid() then raise exception 'cannot_connect_to_self' using errcode = '22023'; end if;
  if is_blocked(auth.uid(), p_to) then raise exception 'not_allowed' using errcode = '42501'; end if;
  if not exists (select 1 from profiles where id = p_to and status = 'active') then raise exception 'not_found' using errcode = 'P0002'; end if;

  -- you may only reach people you can discover: discoverable profiles, or opted-in attendees of your event
  if not exists (select 1 from profiles where id = p_to and discoverable) and not share_open_event(auth.uid(), p_to) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;

  select count(*) into v_today from connections where requester_id = auth.uid() and created_at > now() - interval '1 day';
  v_limit := case when (select is_verified from profiles where id = auth.uid()) then 50 else 20 end;
  if v_today >= v_limit then raise exception 'daily_request_limit' using errcode = 'P0001'; end if;

  insert into connections (requester_id, addressee_id, note, context_event_id)
  values (auth.uid(), p_to, nullif(trim(p_note), ''), p_event)
  returning * into v_conn;

  insert into notifications (recipient_id, kind, payload)
  values (p_to, 'connection_request', jsonb_build_object('connection_id', v_conn.id, 'from', auth.uid()));
  return v_conn;
exception when unique_violation then
  raise exception 'already_requested_or_connected' using errcode = 'P0001';
end $$;

create or replace function respond_to_connection(p_connection uuid, p_accept boolean)
returns connections
language plpgsql security definer set search_path = public as $$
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
    values (v_conn.requester_id, 'connection_accepted', jsonb_build_object('connection_id', v_conn.id, 'by', auth.uid()));
  end if;
  return v_conn;
end $$;

-- Direct chat: only between accepted connections.
create or replace function start_direct_conversation(p_with uuid) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  v_key text := least(auth.uid(), p_with)::text || ':' || greatest(auth.uid(), p_with)::text;
  v_id uuid;
begin
  if not are_connected(auth.uid(), p_with) or is_blocked(auth.uid(), p_with) then
    raise exception 'not_connected' using errcode = '42501';
  end if;
  insert into conversations (kind, direct_key) values ('direct', v_key)
  on conflict (direct_key) do nothing;
  select id into v_id from conversations where direct_key = v_key;
  insert into conversation_members (conversation_id, profile_id) values (v_id, auth.uid()), (v_id, p_with) on conflict do nothing;
  return v_id;
end $$;

create or replace function block_user(p_target uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  if p_target = auth.uid() then raise exception 'cannot_block_self' using errcode = '22023'; end if;
  insert into blocks (blocker_id, blocked_id) values (auth.uid(), p_target) on conflict do nothing;
  -- cancel any pending request either way
  delete from connections
  where status = 'pending'
    and least(requester_id, addressee_id) = least(auth.uid(), p_target)
    and greatest(requester_id, addressee_id) = greatest(auth.uid(), p_target);
end $$;

create or replace function set_attendee_visibility(p_event uuid, p_visible boolean, p_sections text[] default '{personal}')
returns void
language plpgsql security definer set search_path = public as $$
begin
  if not has_ticket(p_event) then raise exception 'no_ticket' using errcode = '42501'; end if;
  if not (p_sections <@ array['personal', 'work', 'education', 'skills', 'achievements']) then
    raise exception 'bad_sections' using errcode = '22023';
  end if;
  update event_attendance set visible_in_directory = p_visible, show_sections = p_sections
  where event_id = p_event and profile_id = auth.uid();
end $$;

-- ---------------------------------------------------------------------------
-- Function permissions: revoke from everyone, then grant what clients may call
-- ---------------------------------------------------------------------------
do $$
declare f record;
begin
  -- our own functions only; extension functions (citext, pg_trgm) keep their default grants
  for f in
    select p.oid::regprocedure as sig from pg_proc p join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and not exists (select 1 from pg_depend d where d.objid = p.oid and d.deptype = 'e')
  loop
    execute format('revoke execute on function %s from public, anon, authenticated', f.sig);
  end loop;
end $$;
grant execute on function
  is_admin(admin_role[]), is_org_member(uuid, org_role[]), is_event_staff(uuid, org_role[]),
  is_blocked(uuid, uuid), has_ticket(uuid, uuid), are_connected(uuid, uuid), share_open_event(uuid, uuid),
  can_see(uuid, visibility_level), setting_int(text), is_conversation_member(uuid),
  publish_event(uuid), cancel_event(uuid, text), create_organizer(text, text, text), request_cancellation(uuid),
  create_order_with_hold(uuid, jsonb, text), check_in_ticket(uuid, uuid), event_online_link(uuid),
  send_connection_request(uuid, text, uuid), respond_to_connection(uuid, boolean),
  start_direct_conversation(uuid), block_user(uuid), set_attendee_visibility(uuid, boolean, text[])
to authenticated;
grant execute on function has_ticket(uuid, uuid), are_connected(uuid, uuid), is_blocked(uuid, uuid),
  share_open_event(uuid, uuid), can_see(uuid, visibility_level), is_admin(admin_role[]),
  is_org_member(uuid, org_role[]), is_event_staff(uuid, org_role[]), setting_int(text)
to anon;
-- service_role only (Edge Functions and cron): issue_tickets, record_payment, settle_payment, release_expired_holds
grant execute on function issue_tickets(uuid), record_payment(text, text, int, text, jsonb),
  settle_payment(text, text, int, text, jsonb), release_expired_holds(), queue_full_refunds(), compute_due_payouts() to service_role;
-- trigger functions are invoked by the trigger regardless of grants
