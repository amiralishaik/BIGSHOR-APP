-- Event reminders, every 10 minutes (pg_cron, available on Supabase).
select cron.schedule('send-event-reminders', '*/10 * * * *', $$select public.send_event_reminders()$$);
