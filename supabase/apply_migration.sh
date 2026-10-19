#!/usr/bin/env bash
#
# Runs a .sql file against the Connect Supabase project through the Supabase
# Management API (no DB password needed, only a Personal Access Token).
#
# Usage:
#   SUPABASE_ACCESS_TOKEN=sbp_xxx ./supabase/apply_migration.sh path/to/file.sql
#   ./supabase/apply_migration.sh sbp_xxx path/to/file.sql
#
# Note: the app's attendance schema is already applied in the project; this is
# only here for future additive changes.
#
set -euo pipefail

REF="zvlmutdcfdtfxxjiufpj"
OUT="/tmp/opencode/supabase_apply.out"
TOKEN_FILE="$(cd "$(dirname "$0")" && pwd)/.access_token"

TOKEN="${SUPABASE_ACCESS_TOKEN:-}"
SQL_FILE=""

for arg in "$@"; do
  case "$arg" in
    sbp_*) TOKEN="${TOKEN:-$arg}" ;;
    *)     SQL_FILE="${SQL_FILE:-$arg}" ;;
  esac
done

# Fall back to the locally stored token (kept out of version control).
if [ -z "$TOKEN" ] && [ -f "$TOKEN_FILE" ]; then
  TOKEN="$(tr -d '[:space:]' < "$TOKEN_FILE")"
fi

if [ -z "$TOKEN" ]; then
  echo "Missing token. Run: SUPABASE_ACCESS_TOKEN=sbp_xxx $0 <file.sql>" >&2
  exit 1
fi
if [ -z "$SQL_FILE" ] || [ ! -f "$SQL_FILE" ]; then
  echo "SQL file not found: ${SQL_FILE:-<none>}" >&2
  echo "Usage: SUPABASE_ACCESS_TOKEN=sbp_xxx $0 <file.sql>" >&2
  exit 1
fi

PAYLOAD="$(python3 -c 'import json,sys; print(json.dumps({"query": open(sys.argv[1]).read()}))' "$SQL_FILE")"

echo "Applying $SQL_FILE to project $REF ..."
HTTP_CODE="$(curl -sS -o "$OUT" -w '%{http_code}' \
  -X POST "https://api.supabase.com/v1/projects/$REF/database/query" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  --data-binary "$PAYLOAD")"

echo "HTTP $HTTP_CODE"
cat "$OUT"
echo
[ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "201" ]
