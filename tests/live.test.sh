#!/usr/bin/env bash
# Tests for scripts/dataset-live.sh, run against the fixture definition and a stand-in copy of the
# real dataset/dataset.json through tests/mikoshi.sh's curl stub of Mikoshi's contexts and items
# APIs, with each item's ingest scripted, and its uploader stub in place of a running Mikoshi.
# shellcheck source=tests/mikoshi.sh
source "$(dirname "$0")/mikoshi.sh"

run_live() {
  INGEST_POLL=0 run "$repo/scripts/dataset-live.sh" "$@"
}

test_a_cycle_on_an_empty_store_passes() {
  write_fixture
  run_live "$definition"
  assert_equal "status" "$status" 0
  assert_equal "err" "$err" ""
  assert_equal "summaries" "$(grep -E '^(==|dataset-live|/)' <<<"$out")" "== dataset tree load
$(load_summary "$definition" 9 0 0 0 0 0 0 0 0)
== dataset tree load
$(load_summary "$definition" 0 9 0 0 0 0 0 0 0)
== dataset tree reset
$definition: items 0 deleted; contexts 3 deleted, 0 absent
== dataset tree load
$(load_summary "$definition" 9 0 0 0 0 0 0 0 0)
== the tree through the API
== the items and references through the API
== ingest
dataset-live: passed, 9 contexts, 0 items, and 0 references against http://mikoshi.test:8080"
  assert_contains "a query context checked" "$out" "context views/long: query, as declared"
  assert_equal "long's filter" "$(context_at views/long | jq -c .filter)" \
    '[{"field":"route","op":"in","value":["audio","video"]},{"field":"duration","op":"gt","value":120}]'
}

test_a_cycle_over_a_loaded_tree_passes_and_keeps_other_contexts() {
  write_fixture
  seed a0000000-0000-0000-0000-000000000001 "$root" foreign
  run_dataset tree load "$definition"
  run_live "$definition"
  assert_equal "status" "$status" 0
  assert_contains "first load" "$out" "$(load_summary "$definition" 0 9 0 0 0 0 0 0 0)"
  assert_equal "foreign" "$(context_at foreign)" '{"parent":"root","kind":"explicit","filter":null}'
}

test_the_real_dataset_passes_a_cycle() {
  write_fixture
  write_dataset
  run_live "$dataset"
  assert_equal "status" "$status" 0
  assert_equal "err" "$err" ""
  assert_contains "first load" "$out" "$(load_summary "$dataset" 18 0 0 0 43 0 48 0 0)"
  assert_contains "second load" "$out" "$(load_summary "$dataset" 0 18 0 0 0 43 0 48 0)"
  assert_contains "reset" "$out" "$dataset: items 43 deleted; contexts 3 deleted, 0 absent"
  assert_contains "last load" "$out" "$(load_summary "$dataset" 18 0 0 0 43 0 48 0 0)"
  assert_contains "read back" "$out" "items: 43 as declared; references: 48 in place"
  assert_contains "an item read back" "$out" \
    "record tdy-travel-request: item 00000000-0000-0000-0002-000000000016, ingest pending"
  assert_contains "ingested" "$out" "every item's ingest completed, "
  assert_contains "passed" "$out" \
    "dataset-live: passed, 18 contexts, 43 items, and 48 references against http://mikoshi.test:8080"
}

test_the_real_dataset_passes_once_every_ingest_completes() {
  write_fixture
  write_dataset
  MIKOSHI_INGEST="pending running running completed" run_live "$dataset"
  assert_equal "status" "$status" 0
  assert_equal "err" "$err" ""
  assert_contains "running" "$out" \
    "file eurlex-2011-833-en (item 00000000-0000-0000-0003-000000000036): ingest running"
  assert_contains "completed" "$out" \
    "file eurlex-2011-833-en (item 00000000-0000-0000-0003-000000000036): ingest completed"
  assert_equal "completed items" "$(jq '[.items[] | select(.ingest == "completed")] | length' \
    "$state")" 43
  assert_contains "passed" "$out" "dataset-live: passed, 18 contexts, 43 items"
}

test_an_item_whose_ingest_fails_fails_naming_the_item() {
  write_fixture
  write_dataset
  MIKOSHI_INGEST="running completed" MIKOSHI_INGEST_BY_NAME='{"leaflet-catalog.json": "running failed"}' \
    run_live "$dataset"
  assert_equal "status" "$status" 1
  assert_equal "err" "$err" \
    "dataset-live: record leaflet-catalog (item 00000000-0000-0000-0002-000000000009): ingest ended failed"
}

test_an_ingest_still_running_at_the_timeout_fails_naming_each_item() {
  write_fixture
  write_dataset
  MIKOSHI_INGEST=completed MIKOSHI_INGEST_BY_NAME='{"leaflet-catalog.json": "running",
    "tdy-travel-request.json": "pending"}' INGEST_TIMEOUT=0 run_live "$dataset"
  assert_equal "status" "$status" 1
  assert_equal "err" "$err" \
    "dataset-live: record leaflet-catalog (item 00000000-0000-0000-0002-000000000009): ingest still running after 0s
dataset-live: record tdy-travel-request (item 00000000-0000-0000-0002-000000000016): ingest still pending after 0s"
}

test_a_reference_the_last_load_did_not_place_fails_the_read_back() {
  write_fixture
  write_dataset
  # shellcheck disable=SC2016 # The $path is the stub's variable, not the shell's.
  sed -i 's|  "PUT /api/contexts/"\*/items/\*)|&\n    [[ $path == */00000000-0000-0000-0002-000000000016 ]] \&\& reply 204 ""|' \
    "$stubs/curl"
  run_live "$dataset"
  assert_equal "status" "$status" 1
  assert_contains "last load" "$out" "$(load_summary "$dataset" 18 0 0 0 43 0 48 0 0)"
  assert_equal "err" "$err" \
    "dataset-live: reference record tdy-travel-request in share/admin: absent after the load"
}

test_a_live_files_item_is_reset_with_the_rest() {
  write_fixture
  write_dataset
  jq --arg sha "$(printf 'ghost-tape-no-10\n' | sha256sum | cut -d' ' -f1)" '.items += [{
    id: "c0000000-0000-0000-0000-000000000001", type: "file", name: "ghost-tape-no-10.ogg",
    sha256: $sha, ingest: "completed", contexts: []}]' "$state" >"$state.new"
  mv "$state.new" "$state"
  run_live "$dataset"
  assert_equal "status" "$status" 0
  assert_contains "reset" "$out" "$dataset: items 44 deleted; contexts 3 deleted, 0 absent"
  assert_contains "last load" "$out" "$(load_summary "$dataset" 18 0 0 0 43 0 48 0 0)"
}

test_a_reset_that_leaves_the_items_fails_the_last_load() {
  write_fixture
  write_dataset
  sed -i "s/'.items |= map(select(.id != \$id))'/'.'/" "$stubs/curl"
  run_live "$dataset"
  assert_equal "status" "$status" 1
  assert_contains "reset" "$out" "$dataset: items 43 deleted; contexts 3 deleted, 0 absent"
  assert_equal "err" "$err" "dataset-live: dataset tree load summary is [$(load_summary "$dataset" \
    18 0 0 0 0 43 48 0 0)], want [$(load_summary "$dataset" 18 0 0 0 43 0 48 0 0)]"
}

test_a_context_that_differs_fails_the_first_load() {
  write_fixture
  seed a0000000-0000-0000-0000-000000000001 "$root" views
  seed a0000000-0000-0000-0000-000000000002 a0000000-0000-0000-0000-000000000001 audio \
    '[{"field":"route","op":"eq","value":"video"}]'
  run_live "$definition"
  assert_equal "status" "$status" 1
  assert_contains "err" "$err" "dataset-live: dataset tree load exited 1"
  assert_equal "deletes" "$(calls | grep -c -- '-X DELETE' || true)" 0
}

test_mikoshi_not_answering_is_refused_naming_mikoshi_url() {
  write_fixture
  write_stub curl 'exit 7'
  run_live "$definition"
  assert_equal "status" "$status" 1
  assert_equal "out" "$out" ""
  assert_equal "err" "$err" "dataset-live: Mikoshi does not answer at http://mikoshi.test:8080: cannot reach Mikoshi at http://mikoshi.test:8080; start it, or set MIKOSHI_URL to its address"
}

run_tests
