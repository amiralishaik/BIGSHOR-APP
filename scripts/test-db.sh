#!/usr/bin/env bash
# Runs the database tests against a throwaway Postgres database.
# Usage: DATABASE_URL=postgres://postgres:postgres@localhost:5432/postgres scripts/test-db.sh
# Migrations that need Supabase-only extensions (PostGIS, pg_cron) are skipped here.
set -euo pipefail
cd "$(dirname "$0")/.."

ADMIN_URL="${DATABASE_URL:-postgres://postgres:postgres@localhost:5432/postgres}"
DB="bigshor_test_$$"
psql "$ADMIN_URL" -qc "create database $DB" >/dev/null
trap 'psql "$ADMIN_URL" -qc "drop database if exists $DB with (force)" >/dev/null' EXIT
URL="${ADMIN_URL%/*}/$DB"

run() { psql "$URL" -q -v ON_ERROR_STOP=1 -f "$1" >/dev/null; }

run supabase/tests/_local_auth_stub.sql
for f in supabase/migrations/*.sql; do
  case "$f" in *geo_search*|*scheduled_jobs*) echo "skip $f (Supabase-only extension)"; continue;; esac
  run "$f"
done
run supabase/seed.sql

out=$(psql "$URL" -q -v ON_ERROR_STOP=1 -f supabase/tests/core.test.sql 2>&1) && status=0 || status=$?
echo "$out" | grep -E '^(ok |ALL TESTS|psql:|ERROR|DETAIL|CONTEXT)' || true
[ $status -eq 0 ] || exit $status

# The demo events load on top of real data, and loading them twice changes nothing.
run supabase/demo_content.sql
run supabase/demo_content.sql
counts=$(psql "$URL" -Atqc "select count(*), count(*) filter (where exists (select 1 from ticket_tiers t where t.event_id = e.id)
  and exists (select 1 from event_details d where d.event_id = e.id) and exists (select 1 from event_faqs f where f.event_id = e.id)
  and starts_at > now()) from events e where id::text like '00000000-0000-0000-0000-00000000d0__'")
[ "$counts" = "30|30" ] || { echo "demo content is incomplete: $counts"; exit 1; }
echo "ok demo content - 30 events with tickets, details and answers"
