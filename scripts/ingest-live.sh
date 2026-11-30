#!/usr/bin/env bash
# ingest-live proves ingest through the running stack: it checks that Bunrei's /readyz answers 200
# and that Mikoshi's /readyz answers, creates a JSON record through Mikoshi whose content is unique
# to the run, so its ingest is always new, then reads the item until its ingest leaves pending and
# running. It passes when the ingest ends completed, and fails naming any other state it ends in,
# or the timeout when it ends in none in time. It deletes the item it created either way.
# Run it through `mise run ingest:live`; `mise run check` never runs it.
#
# Prerequisites, none of which it starts:
# - the root's compose stack with Bunrei, through `mise run stack:bunrei`;
# - Mikoshi running on the host against that stack, with MIKOSHI_BUNREI_BASE_URL naming
#   Bunrei's /api root;
# - BUNREI_URL naming Bunrei, http://127.0.0.1:8081 unless set;
# - MIKOSHI_URL naming Mikoshi, http://localhost:8080 unless set;
# - curl and jq on PATH.
#
# INGEST_TIMEOUT sets the seconds it waits for the ingest to end, 300 unless set, and
# INGEST_POLL the seconds between reads of the item, 5 unless set.
#
# usage: scripts/ingest-live.sh
# See context/stack.md
set -euo pipefail

root=$(cd "$(dirname "$(readlink -f -- "${BASH_SOURCE[0]}")")/.." && pwd)
# shellcheck source=lib/mikoshi.sh
source "$root/lib/mikoshi.sh"

bunrei=${BUNREI_URL:-http://127.0.0.1:8081}
url=${MIKOSHI_URL:-http://localhost:8080}
timeout=${INGEST_TIMEOUT:-300}
poll=${INGEST_POLL:-5}
item=''

fail() {
  echo "ingest-live: $1" >&2
  exit 1
}

remove() {
  local reason
  [[ -n $item ]] || return 0
  if reason=$(mikoshi_call DELETE "/api/items/$item"); then
    echo "item $item: deleted"
  else
    echo "ingest-live: item $item not deleted: $reason" >&2
  fi
}

if ! response=$(curl -s -w '\n%{http_code}' "$bunrei/readyz"); then
  fail "Bunrei does not answer at $bunrei; start it with mise run stack:bunrei, or set BUNREI_URL"
fi
[[ ${response##*$'\n'} == 200 ]] ||
  fail "Bunrei is not ready at $bunrei: /readyz answered ${response##*$'\n'}"
if ! reason=$(mikoshi_call GET /readyz); then
  fail "Mikoshi does not answer at $url: $reason"
fi

stamp=$(date -u +%Y%m%dT%H%M%SZ)
nonce=$(od -An -N8 -tx1 /dev/urandom | tr -d ' \n')
name=ingest-live-$stamp-$nonce.json
content=$(jq -nc --arg run "$stamp" --arg nonce "$nonce" \
  '{source: "ingest-live", run: $run, nonce: $nonce}')

trap remove EXIT
created=$(mikoshi_record "$name" "$content") || fail "the record was not created: $created"
item=$(jq -r .id <<<"$created")
state=$(jq -r .ingest <<<"$created")
echo "item $item: $name created, ingest $state"

deadline=$((SECONDS + timeout))
while [[ $state == pending || $state == running ]]; do
  ((SECONDS < deadline)) || fail "item $item: ingest still $state after ${timeout}s"
  sleep "$poll"
  answer=$(mikoshi_call GET "/api/items/$item") || fail "item $item: $answer"
  next=$(jq -r .ingest <<<"$answer")
  [[ $next == "$state" ]] || echo "item $item: ingest $next"
  state=$next
done

[[ $state == completed ]] || fail "item $item: ingest ended $state"
echo "ingest-live: passed, item $item ingested through $bunrei"
