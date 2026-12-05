-- Scheduled jobs (pg_cron, available on Supabase).
create extension if not exists pg_cron;

-- give back stock from checkout holds that ran out
select cron.schedule('release-expired-holds', '* * * * *', $$select public.release_expired_holds()$$);

-- mark events as ended an hour after they finish
select cron.schedule('end-finished-events', '*/15 * * * *',
  $$update public.events set status = 'ended' where status = 'published' and ends_at < now() - interval '1 hour'$$);

-- Payout runs, refund processing and news sync call Edge Functions on a schedule.
-- Set these up in the Supabase dashboard (Integrations > Cron > HTTP request) per environment,
-- because they need the project URL and service key:
--   payout-run      daily at 02:00 IST
--   refund-worker   every 5 minutes
--   news-sync       every 15 minutes
