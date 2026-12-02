#!/usr/bin/env bash
# Tests for scripts/ingest-live.sh, run through tests/mikoshi.sh's curl stub of Mikoshi's items API
# and of Bunrei's /readyz in place of a running stack.
# shellcheck source=tests/mikoshi.sh
source "$(dirname "$0")/mikoshi.sh"

run_ingest() {
  INGEST_POLL=0 run "$repo/scripts/ingest-live.sh"
}

items() {
  jq -c '.items' "$state"
}

test_an_ingest_that_completes_passes_and_deletes_the_item() {
  write_fixture
  MIKOSHI_INGEST="pending running running completed" run_ingest
  assert_equal "status" "$status" 0
  assert_equal "err" "$err" ""
  assert_equal "states" "$(printf '%s\n' "$out" | sed 's/ingest-live-[^ ]*\.json/<name>/')" \
    "item 00000000-0000-0000-0002-000000000001: <name> created, ingest pending
item 00000000-0000-0000-0002-000000000001: ingest running
item 00000000-0000-0000-0002-000000000001: ingest completed
ingest-live: passed, item 00000000-0000-0000-0002-000000000001 ingested through http://bunrei.test:8081
item 00000000-0000-0000-0002-000000000001: deleted"
  assert_equal "items" "$(items)" "[]"
  assert_contains "the record's name" "$(calls | grep -- '-X POST')" \
    "Content-Disposition: attachment; filename=\"ingest-live-"
}

test_an_ingest_that_fails_fails_naming_the_state_and_deletes_the_item() {
  write_fixture
  MIKOSHI_INGEST="running failed" run_ingest
  assert_equal "status" "$status" 1
  assert_equal "err" "$err" \
    "ingest-live: item 00000000-0000-0000-0002-000000000001: ingest ended failed"
  assert_contains "deleted" "$out" "item 00000000-0000-0000-0002-000000000001: deleted"
  assert_equal "items" "$(items)" "[]"
}

test_an_ingest_still_running_at_the_timeout_fails_and_deletes_the_item() {
  write_fixture
  MIKOSHI_INGEST=running INGEST_TIMEOUT=1 INGEST_POLL=1 run "$repo/scripts/ingest-live.sh"
  assert_equal "status" "$status" 1
  assert_equal "err" "$err" \
    "ingest-live: item 00000000-0000-0000-0002-000000000001: ingest still running after 1s"
  assert_contains "deleted" "$out" "item 00000000-0000-0000-0002-000000000001: deleted"
  assert_equal "items" "$(items)" "[]"
}

test_each_run_posts_content_of_its_own() {
  write_fixture
  run_ingest
  assert_equal "first status" "$status" 0
  run_ingest
  assert_equal "second status" "$status" 0
  assert_equal "records" "$(jq '.records | length' "$state")" 2
  assert_equal "distinct" "$(jq '.records | unique | length' "$state")" 2
  assert_contains "a run's content" "$(jq -r '.records[0]' "$state")" '"source":"ingest-live"'
}

test_bunrei_not_ready_is_refused_naming_bunrei() {
  write_fixture
  BUNREI_READY=503 run_ingest
  assert_equal "status" "$status" 1
  assert_equal "out" "$out" ""
  assert_equal "err" "$err" \
    "ingest-live: Bunrei is not ready at http://bunrei.test:8081: /readyz answered 503"
  assert_equal "posts" "$(calls | grep -c -- '-X POST' || true)" 0
}

test_bunrei_not_answering_is_refused_naming_bunrei() {
  write_fixture
  write_stub curl 'exit 7'
  run_ingest
  assert_equal "status" "$status" 1
  assert_equal "err" "$err" "ingest-live: Bunrei does not answer at http://bunrei.test:8081; start it with mise run stack:mikoshi, or set BUNREI_URL"
}

test_mikoshi_not_answering_is_refused_naming_mikoshi_url() {
  write_fixture
  MIKOSHI_DOWN=1 run_ingest
  assert_equal "status" "$status" 1
  assert_equal "out" "$out" ""
  assert_equal "err" "$err" "ingest-live: Mikoshi does not answer at http://mikoshi.test:8080: cannot reach Mikoshi at http://mikoshi.test:8080; start it, or set MIKOSHI_URL to its address"
  assert_equal "posts" "$(calls | grep -c -- '-X POST' || true)" 0
}

run_tests
