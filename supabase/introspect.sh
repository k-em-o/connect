#!/usr/bin/env bash
#
# Reads the current public schema from the Connect Supabase project so the new
# attendance pieces can be merged into what already exists.
#
# Usage:
#   SUPABASE_ACCESS_TOKEN=sbp_xxx ./supabase/introspect.sh
#
set -euo pipefail

REF="zvlmutdcfdtfxxjiufpj"
TOKEN="${SUPABASE_ACCESS_TOKEN:-${1:-}}"

if [ -z "$TOKEN" ]; then
  echo "Missing token. Run: SUPABASE_ACCESS_TOKEN=sbp_xxx $0" >&2
  exit 1
fi

read -r -d '' QUERY <<'SQL' || true
select table_name, column_name, data_type, is_nullable, column_default
from information_schema.columns
where table_schema = 'public'
  and table_name in ('profiles','sessions','attendance_records','qr_tokens','settings')
order by table_name, ordinal_position;
SQL

run_query() {
  local q="$1"
  local payload
  payload="$(python3 -c 'import json,sys; print(json.dumps({"query": sys.argv[1]}))' "$q")"
  curl -sS -X POST "https://api.supabase.com/v1/projects/$REF/database/query" \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    --data-binary "$payload"
  echo
}

echo "=== columns ==="
run_query "$QUERY"

echo "=== routines (public) ==="
run_query "select routine_name, routine_type from information_schema.routines where routine_schema='public' order by routine_name;"

echo "=== policies ==="
run_query "select tablename, policyname, cmd, roles::text from pg_policies where schemaname='public' order by tablename, policyname;"
