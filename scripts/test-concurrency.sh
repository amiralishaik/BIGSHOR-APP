#!/usr/bin/env bash
# 500 people racing for 100 tickets must sell exactly 100, and one person tapping
# Reserve many times at once must end up with a single hold.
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
run supabase/seed.sql
psql "$URL" -qc "update ticket_tiers set quantity = 100, max_per_order = 4 where id = '00000000-0000-0000-0000-00000000a102'"
psql "$URL" -q <<'SQL'
insert into auth.users (id) select md5('buyer' || g)::uuid from generate_series(1, 500) g;
insert into profiles (id, username, full_name, date_of_birth) select md5('buyer' || g)::uuid, 'buyer' || g, 'Buyer', '1990-01-01' from generate_series(1, 500) g;
SQL

attempt() {
  psql "$URL" -qtA -c "select set_config('request.jwt.claim.sub', md5('buyer$1')::uuid::text, false); set role authenticated;
    select create_order_with_hold('00000000-0000-0000-0000-00000000e101','[{\"tier_id\":\"00000000-0000-0000-0000-00000000a102\",\"quantity\":1}]');" >/dev/null 2>&1 && echo ok || echo rejected
}
export -f attempt; export URL
results=$(seq 500 | xargs -P 60 -I{} bash -c 'attempt {}')
ok=$(grep -c '^ok' <<<"$results" || true)
sold=$(psql "$URL" -qtA -c "select sold from ticket_tiers where id = '00000000-0000-0000-0000-00000000a102'")
held=$(psql "$URL" -qtA -c "select coalesce(sum(oi.quantity),0) from order_items oi join orders o on o.id = oi.order_id where oi.tier_id = '00000000-0000-0000-0000-00000000a102' and o.status = 'pending'")
echo "successful holds: $ok, tier.sold: $sold, tickets in pending orders: $held"
[[ "$ok" == 100 && "$sold" == 100 && "$held" == 100 ]] || { echo FAIL; exit 1; }

psql "$URL" -qc "update ticket_tiers set quantity = 1000 where id = '00000000-0000-0000-0000-00000000a102'"
seq 40 | xargs -P 20 -I{} bash -c 'attempt 500' >/dev/null
mine=$(psql "$URL" -qtA -c "select count(*) from orders where status = 'pending' and buyer_id = md5('buyer500')::uuid")
sold=$(psql "$URL" -qtA -c "select sold - (select sum(oi.quantity) from order_items oi join orders o on o.id = oi.order_id where oi.tier_id = t.id and o.status = 'pending') from ticket_tiers t where id = '00000000-0000-0000-0000-00000000a102'")
echo "holds after 40 taps by one person: $mine, stock difference: $sold"
[[ "$mine" == 1 && "$sold" == 0 ]] && echo PASS || { echo FAIL; exit 1; }
