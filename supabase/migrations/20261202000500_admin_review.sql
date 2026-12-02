-- Admin moderation: approve or reject events in the review queue, and resolve user reports.
-- Status changes go through these functions so they are always audited and the organizer is told.

alter table events add column if not exists review_note text;

create or replace function review_event(p_event uuid, p_approve boolean, p_note text default null)
returns event_status
language plpgsql security definer set search_path = public as $$
declare
  v_event events;
  v_status event_status;
begin
  if not is_admin(array['super_admin', 'moderator']::admin_role[]) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  select * into v_event from events where id = p_event for update;
  if not found then raise exception 'not_found' using errcode = 'P0002'; end if;
  if v_event.status <> 'in_review' then raise exception 'not_in_review' using errcode = 'P0001'; end if;
  if not p_approve and coalesce(trim(p_note), '') = '' then
    raise exception 'reason_required' using errcode = 'P0001';
  end if;

  v_status := case when p_approve then 'published' else 'draft' end;
  update events
     set status = v_status,
         published_at = case when p_approve then now() end,
         review_note = p_note
   where id = p_event;

  insert into notifications (recipient_id, kind, payload)
  select m.profile_id, case when p_approve then 'event_approved' else 'event_changes_requested' end,
         jsonb_build_object('event_id', p_event, 'title', v_event.title, 'note', p_note)
    from organizer_members m
   where m.organizer_id = v_event.organizer_id and m.role in ('owner', 'manager');
  return v_status;
end $$;

create or replace function resolve_report(p_report uuid, p_actioned boolean, p_action text)
returns reports
language plpgsql security definer set search_path = public as $$
declare
  v_report reports;
begin
  if not is_admin(array['super_admin', 'moderator']::admin_role[]) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  update reports
     set status = case when p_actioned then 'actioned' else 'dismissed' end::report_status,
         moderator_id = auth.uid(),
         action_taken = p_action,
         resolved_at = now()
   where id = p_report and status = 'open'
  returning * into v_report;
  if not found then raise exception 'not_found_or_resolved' using errcode = 'P0002'; end if;
  return v_report;
end $$;

revoke execute on function review_event(uuid, boolean, text), resolve_report(uuid, boolean, text) from public, anon;
grant execute on function review_event(uuid, boolean, text), resolve_report(uuid, boolean, text) to authenticated;
