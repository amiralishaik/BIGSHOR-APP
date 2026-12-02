#!/usr/bin/env bash
# 500 parallel checkout attempts for 100 tickets must sell exactly 100.
set -euo pipefail
cd "$(dirname "$0")/.."
ADMIN_URL="${DATABASE_URL:-postgres://postgres:postgres@localhost:5432/postgres}"
DB="bigshor_conc_$$"
psql "$ADMIN_URL" -qc "create database $DB" >/dev/null
trap 'psql "$ADMIN_URL" -qc "drop database if exists $DB with (force)" >/dev/null' EXIT
URL="${ADMIN_URL%/*}/$DB"
run() { psql "$URL" -q -v ON_ERROR_STOP=1 -f "$1" >/dev/null; }
run supabase/tests/_local_auth_stub.sql
for f in supabase/migrations/*.sql; do case "$f" in *geo_search*|*scheduled_jobs*) continue;; esac; run "$f"; done
run supabase/tests/_local_grants.sql
run supabase/seed.sql
psql "$URL" -qc "update ticket_tiers set quantity = 100, max_per_order = 4 where id = '00000000-0000-0000-0000-00000000a102'"

attempt() {
  psql "$URL" -qtA -c "select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-0000000000c3',false); set role authenticated;
    select create_order_with_hold('00000000-0000-0000-0000-00000000e101','[{\"tier_id\":\"00000000-0000-0000-0000-00000000a102\",\"quantity\":1}]');" >/dev/null 2>&1 && echo ok || echo rejected
}
export -f attempt; export URL
results=$(seq 500 | xargs -P 60 -I{} bash -c attempt)
ok=$(grep -c '^ok' <<<"$results" || true)
sold=$(psql "$URL" -qtA -c "select sold from ticket_tiers where id = '00000000-0000-0000-0000-00000000a102'")
held=$(psql "$URL" -qtA -c "select coalesce(sum(oi.quantity),0) from order_items oi join orders o on o.id = oi.order_id where oi.tier_id = '00000000-0000-0000-0000-00000000a102' and o.status = 'pending'")
echo "successful holds: $ok, tier.sold: $sold, tickets in pending orders: $held"
[[ "$ok" == 100 && "$sold" == 100 && "$held" == 100 ]] && echo PASS || { echo FAIL; exit 1; }
