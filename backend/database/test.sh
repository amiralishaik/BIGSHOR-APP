#!/usr/bin/env bash
# Builds the whole database the way Cloud SQL will hold it, as an owner without superuser rights, then runs
# every existing scenario plus the Firebase account checks.
# Usage: DATABASE_URL=postgres://postgres:postgres@localhost:5432/postgres backend/database/test.sh [--keep]
# --keep leaves the database in place and prints its name, for the server tests.
# Needs PostGIS on the server. The pg_cron schedules are not covered: Cloud Scheduler replaces them.
set -euo pipefail
cd "$(dirname "$0")/../.."
ADMIN_URL="${DATABASE_URL:-postgres://postgres:postgres@localhost:5432/postgres}"
DB="bigshor_cloud_$$"
OWNER="bigshor_owner_test"
HOST="${ADMIN_URL#*@}"; HOST="${HOST%/*}"
admin() { psql "$ADMIN_URL" -q -v ON_ERROR_STOP=1 "$@" >/dev/null; }
admin -c "do \$\$ begin if not exists (select 1 from pg_roles where rolname = '$OWNER') then create role $OWNER login createrole createdb password 'local-test-only'; end if; end \$\$"
# Roles are shared by every database on a server. Left-overs of the older script belong to the superuser.
admin -c "do \$\$ declare r text; begin foreach r in array array['anon','authenticated','service_role','bigshor_api'] loop
  if exists (select 1 from pg_roles where rolname = r) then execute format('grant %I to $OWNER with admin option', r); end if; end loop; end \$\$"
admin -c "create database $DB owner $OWNER"
drop() { psql "$ADMIN_URL" -qc "drop database if exists $DB with (force)" >/dev/null; }
trap drop EXIT
URL="postgres://$OWNER:local-test-only@$HOST/$DB"
run() { psql "$URL" -q -v ON_ERROR_STOP=1 -f "$1" >/dev/null; }

run backend/database/00_platform.sql
psql "${ADMIN_URL%/*}/$DB" -qc "create extension postgis with schema extensions" # Cloud SQL lets its postgres user do this
for f in supabase/migrations/*.sql; do
  case "$f" in *scheduled_jobs*) continue;; esac
  run "$f"
done
run backend/database/90_firebase.sql
run backend/database/90_firebase.sql # safe to run again
run supabase/seed.sql

# Since PostgreSQL 16 the creator of a role may manage it but not act as it. The scenarios switch roles and read back
# what each role made, so the owner gets that now, after the setup and migrations have proved they work without it.
psql "$URL" -q -v ON_ERROR_STOP=1 -c "set client_min_messages = warning; grant anon, authenticated, service_role to $OWNER with inherit true, set true"

out=$(psql "$URL" -q -v ON_ERROR_STOP=1 -f supabase/tests/core.test.sql 2>&1) && status=0 || status=$?
echo "$out" | grep -E '^(ok |ALL TESTS|psql:|ERROR|DETAIL|CONTEXT)' || true
[ $status -eq 0 ] || exit $status
psql "$URL" -q -v ON_ERROR_STOP=1 -f backend/database/firebase.test.sql 2>&1 | sed -n 's/^.*NOTICE:  //p'
if [ "${1:-}" = "--keep" ]; then trap - EXIT; echo "database: $DB"; fi
