#!/usr/bin/env bash
# Tests for dataset tree load (lib/tree.sh, lib/source.sh, lib/mikoshi.sh), against a fixture
# definition and a stand-in copy of the real dataset/dataset.json, through tests/mikoshi.sh's curl
# stub of Mikoshi's contexts and items APIs and its uploader stub.
# shellcheck source=tests/mikoshi.sh
source "$(dirname "$0")/mikoshi.sh"

creates() {
  calls | grep -c -- '-X POST'
}

test_an_empty_store_gets_every_declared_context() {
  write_fixture
  run_dataset tree load "$definition"
  assert_equal "status" "$status" 0
  assert_equal "err" "$err" ""
  assert_equal "out" "$out" "context tour: created
context tour/docs: created
context tour/scan: created
context share: created
context share/ops: created
context share/ops/harbor: created
context views: created
context views/audio: created
context views/long: created
$(load_summary "$definition" 9 0 0 0 0 0 0 0 0)"
  assert_equal "creates" "$(creates)" 9
  assert_equal "tour" "$(context_at tour)" '{"parent":"root","kind":"explicit","filter":null}'
  assert_equal "harbor" "$(context_at share/ops/harbor)" \
    '{"parent":"ops","kind":"explicit","filter":null}'
  assert_equal "audio" "$(context_at views/audio)" \
    '{"parent":"views","kind":"query","filter":[{"field":"route","op":"eq","value":"audio"}]}'
  assert_equal "long" "$(context_at views/long | jq -c .filter)" \
    '[{"field":"route","op":"in","value":["audio","video"]},{"field":"duration","op":"gt","value":120}]'
  assert_equal "live-step context" "$(context_at share/drafts)" ""
}

test_a_second_load_creates_nothing() {
  write_fixture
  run_dataset tree load "$definition"
  : >"$tmp/calls"
  cp "$state" "$tmp/before.json"
  run_dataset tree load "$definition"
  assert_equal "status" "$status" 0
  assert_equal "creates" "$(creates)" 0
  assert_equal "exists lines" "$(grep -c ': exists$' <<<"$out")" 9
  assert_equal "summary" "$(tail -n 1 <<<"$out")" \
    "$(load_summary "$definition" 0 9 0 0 0 0 0 0 0)"
  assert_equal "state" "$(cat "$state")" "$(cat "$tmp/before.json")"
}

test_only_the_missing_contexts_are_created() {
  write_fixture
  seed a0000000-0000-0000-0000-000000000001 "$root" tour
  seed a0000000-0000-0000-0000-000000000002 a0000000-0000-0000-0000-000000000001 docs
  seed a0000000-0000-0000-0000-000000000003 "$root" views
  seed a0000000-0000-0000-0000-000000000004 a0000000-0000-0000-0000-000000000003 long \
    '[{"value":120.0,"op":"gt","field":"duration"},{"field":"route","op":"in","value":["video","audio"]}]'
  run_dataset tree load "$definition"
  assert_equal "status" "$status" 0
  assert_equal "err" "$err" ""
  assert_equal "creates" "$(creates)" 5
  assert_contains "tour" "$out" "context tour: exists"
  assert_contains "docs" "$out" "context tour/docs: exists"
  assert_contains "scan" "$out" "context tour/scan: created"
  assert_contains "long, a filter of the same conditions" "$out" "context views/long: exists"
  assert_contains "audio" "$out" "context views/audio: created"
  assert_equal "summary" "$(tail -n 1 <<<"$out")" \
    "$(load_summary "$definition" 5 4 0 0 0 0 0 0 0)"
  assert_equal "scan's parent" "$(context_at tour/scan | jq -r .parent)" tour
}

test_a_context_that_differs_is_reported_and_left_alone() {
  write_fixture
  seed a0000000-0000-0000-0000-000000000001 "$root" share \
    '[{"field":"route","op":"eq","value":"text"}]'
  seed a0000000-0000-0000-0000-000000000003 "$root" views
  seed a0000000-0000-0000-0000-000000000004 a0000000-0000-0000-0000-000000000003 audio \
    '[{"field":"route","op":"eq","value":"video"}]'
  seed a0000000-0000-0000-0000-000000000005 a0000000-0000-0000-0000-000000000003 long
  cp "$state" "$tmp/before.json"
  run_dataset tree load "$definition"
  assert_equal "status" "$status" 1
  assert_contains "share" "$err" \
    "dataset: $definition: context share: exists with kind query, the definition declares kind explicit"
  assert_contains "audio" "$err" \
    "dataset: $definition: context views/audio: exists with filter [{\"field\":\"route\",\"op\":\"eq\",\"value\":\"video\"}]"
  assert_contains "long" "$err" "dataset: $definition: context views/long: exists with kind explicit"
  assert_contains "under share" "$err" \
    "dataset: $definition: context share/ops: not loaded, since share differs"
  assert_contains "under share/ops" "$err" \
    "dataset: $definition: context share/ops/harbor: not loaded, since share/ops differs"
  assert_equal "summary" "$(tail -n 1 <<<"$out")" \
    "$(load_summary "$definition" 3 1 3 2 0 0 0 0 0)"
  assert_equal "seeded contexts" \
    "$(jq -c '.contexts[] | select(.id | startswith("a"))' "$state")" \
    "$(jq -c '.contexts[] | select(.id | startswith("a"))' "$tmp/before.json")"
  assert_equal "calls beyond read and create" \
    "$(calls | grep -Ev -- '-X (GET|POST) ' || true)" ""
}

test_a_parent_with_more_than_one_page_of_children_matches_by_name() {
  write_fixture
  jq --arg root "$root" '.contexts += [range(150) as $i | {
    id: ("b0000000-0000-0000-0000-\($i | tostring | ("000000000000" + .)[-12:])"),
    parent_id: $root, name: "aaa-\($i | tostring | ("000" + .)[-3:])", kind: "explicit",
    filter: null, created_at: "2026-01-01T00:00:00Z"}]' "$state" >"$state.new"
  mv "$state.new" "$state"
  seed a0000000-0000-0000-0000-000000000001 "$root" views
  run_dataset tree load "$definition"
  assert_equal "status" "$status" 0
  assert_equal "err" "$err" ""
  assert_contains "views, on the second page" "$out" "context views: exists"
  assert_contains "second page read" "$(calls)" "/children?size=100&cursor=o100"
  assert_equal "top-level views" \
    "$(jq '[.contexts[] | select(.parent_id == "'"$root"'" and .name == "views")] | length' "$state")" 1
}

test_contexts_outside_the_definition_are_untouched() {
  write_fixture
  seed a0000000-0000-0000-0000-000000000001 "$root" foreign
  seed a0000000-0000-0000-0000-000000000002 a0000000-0000-0000-0000-000000000001 inner
  seed a0000000-0000-0000-0000-000000000003 "$root" tour
  seed a0000000-0000-0000-0000-000000000004 a0000000-0000-0000-0000-000000000003 extra
  cp "$state" "$tmp/before.json"
  run_dataset tree load "$definition"
  assert_equal "status" "$status" 0
  assert_equal "seeded contexts" \
    "$(jq -c '.contexts[] | select(.id | startswith("a"))' "$state")" \
    "$(jq -c '.contexts[] | select(.id | startswith("a"))' "$tmp/before.json")"
  assert_equal "foreign in output" "$(grep -c 'foreign\|extra' <<<"$out")" 0
}

test_an_unreachable_api_is_refused_naming_mikoshi_url() {
  write_fixture
  write_stub curl 'exit 7'
  run_dataset tree load "$definition"
  assert_equal "status" "$status" 1
  assert_equal "out" "$out" ""
  assert_equal "err" "$err" "dataset: $definition: cannot reach Mikoshi at http://mikoshi.test:8080; start it, or set MIKOSHI_URL to its address"
}

test_an_invalid_definition_is_refused_before_any_call() {
  write_fixture
  jq '.contexts[0].name = "a/b"' "$definition" >"$definition.new"
  mv "$definition.new" "$definition"
  run_dataset tree load "$definition"
  assert_equal "status" "$status" 1
  assert_contains "err" "$err" "name must be a non-empty string without /"
  assert_equal "calls" "$(calls)" ""
}

items_of() {
  jq -c --arg type "$1" '[.items[] | select(.type == $type)]' "$state"
}

test_the_real_dataset_loads_every_context_item_and_reference() {
  write_fixture
  write_dataset
  run_dataset tree load "$dataset"
  assert_equal "status" "$status" 0
  assert_equal "err" "$err" ""
  assert_equal "summary" "$(tail -n 1 <<<"$out")" \
    "$(load_summary "$dataset" 18 0 0 0 43 0 48 0 0)"
  assert_equal "file lines" "$(grep -c '^file .*: created$' <<<"$out")" 35
  assert_equal "record lines" "$(grep -c '^record .*: created$' <<<"$out")" 8
  assert_equal "reference lines" "$(grep -c '^reference .*: created$' <<<"$out")" 48
  assert_equal "order" "$(grep -o '^[a-z]*' <<<"$out" | uniq | tr '\n' ' ')" \
    "context file record reference "
  assert_equal "file items" "$(items_of file | jq length)" 35
  assert_equal "record items" "$(items_of record | jq length)" 8
  assert_equal "uploads" "$(calls | grep -c '^dataset-upload ')" 35
  assert_equal "live-step context" "$(context_at share/intelligence/vlf-channel-shift)" ""
  assert_equal "information-operations" \
    "$(context_at share/information-operations | jq -r .parent)" share
  assert_equal "references placed" "$(jq '[.items[].contexts | length] | add' "$state")" 48
  assert_equal "the collection plan's contexts" \
    "$(jq -r '.items[] | select(.name == "collection-plan.xlsx") | .contexts | length' "$state")" 2
  assert_equal "the memo in intelligence" "$(jq -r --arg id "$(jq -r '.contexts[]
    | select(.name == "intelligence") | .id' "$state")" '.items[]
    | select(.name == "marking-guidance-memo.json") | .contexts | index($id) != null' "$state")" \
    true
}

test_the_live_files_are_never_uploaded() {
  write_fixture
  write_dataset
  run_dataset tree load "$dataset"
  assert_equal "status" "$status" 0
  assert_equal "live names" "$(jq '[.items[] | select(.name | IN("ghost-tape-no-10.ogg",
    "opord-26-03-v2.docx"))] | length' "$state")" 0
  assert_equal "live uploads" \
    "$(calls | grep -c 'ghost-tape-no-10\|opord-26-03-v2' || true)" 0
  assert_contains "the live file's record loads" "$out" "record ghost-tape-provenance: created"
}

test_a_record_is_stored_byte_for_byte() {
  write_fixture
  write_dataset
  run_dataset tree load "$dataset"
  assert_equal "status" "$status" 0
  for id in leaflet-catalog marking-guidance-memo; do
    assert_equal "$id's sha256" \
      "$(jq -r --arg name "$id.json" '.items[] | select(.name == $name) | .sha256' "$state")" \
      "$(sha256sum "$tmp/dataset/records/$id.json" | cut -d' ' -f1)"
  done
  assert_equal "trailing newline" "$(tail -c 1 "$tmp/dataset/records/leaflet-catalog.json" | od -An -c | tr -d ' ')" '\n'
}

test_a_second_load_of_the_real_dataset_creates_nothing() {
  write_fixture
  write_dataset
  run_dataset tree load "$dataset"
  cp "$state" "$tmp/before.json"
  : >"$tmp/calls"
  run_dataset tree load "$dataset"
  assert_equal "status" "$status" 0
  assert_equal "err" "$err" ""
  assert_equal "summary" "$(tail -n 1 <<<"$out")" \
    "$(load_summary "$dataset" 0 18 0 0 0 43 0 48 0)"
  assert_equal "writes" "$(calls | grep -Ec -- '-X (POST|PUT|DELETE) |^dataset-upload ' || true)" 0
  assert_equal "state" "$(cat "$state")" "$(cat "$tmp/before.json")"
}

test_a_file_already_uploaded_is_matched_by_name_and_sha256() {
  write_fixture
  write_dataset
  sha=$(printf 'fm-5-0\n' | sha256sum | cut -d' ' -f1)
  jq --arg sha "$sha" '.items += [{id: "c0000000-0000-0000-0000-000000000001", type: "file",
    name: "fm-5-0.pdf", sha256: $sha, ingest: "completed", contexts: []},
    {id: "c0000000-0000-0000-0000-000000000002", type: "file", name: "fm-2-0.pdf",
    sha256: $sha, ingest: "completed", contexts: []}]' "$state" >"$state.new"
  mv "$state.new" "$state"
  run_dataset tree load "$dataset"
  assert_equal "status" "$status" 0
  assert_contains "fm-5-0" "$out" "file fm-5-0: exists"
  assert_contains "fm-2-0, another sha256" "$out" "file fm-2-0: created"
  assert_equal "uploads" "$(calls | grep -c '^dataset-upload ')" 34
  assert_equal "summary" "$(tail -n 1 <<<"$out")" \
    "$(load_summary "$dataset" 18 0 0 0 42 1 48 0 0)"
  assert_equal "fm-5-0 placed" \
    "$(jq '.items[] | select(.id == "c0000000-0000-0000-0000-000000000001") | .contexts | length' "$state")" 1
}

test_a_file_missing_from_the_cache_is_refused_before_any_call() {
  write_fixture
  write_dataset
  rm "$DATASET_CACHE/$(printf 'fm-5-0\n' | sha256sum | cut -d' ' -f1)"
  cp "$state" "$tmp/before.json"
  run_dataset tree load "$dataset"
  assert_equal "status" "$status" 1
  assert_equal "out" "$out" ""
  assert_equal "err" "$err" "dataset: $dataset: file fm-5-0: fm-5-0.pdf is not in the cache at $DATASET_CACHE/$(printf 'fm-5-0\n' | sha256sum | cut -d' ' -f1); run \`dataset source fetch\`"
  assert_equal "calls" "$(calls)" ""
  assert_equal "state" "$(cat "$state")" "$(cat "$tmp/before.json")"
}

test_a_missing_live_file_is_not_needed() {
  write_fixture
  write_dataset
  run_dataset tree load "$dataset"
  assert_equal "status" "$status" 0
  assert_equal "live files cached" "$(find "$DATASET_CACHE" -type f | wc -l)" 35
}

test_a_reference_into_a_context_that_differs_is_reported_and_not_placed() {
  write_fixture
  write_dataset
  seed a0000000-0000-0000-0000-000000000001 "$root" share
  seed a0000000-0000-0000-0000-000000000002 a0000000-0000-0000-0000-000000000001 admin \
    '[{"field":"route","op":"eq","value":"text"}]'
  run_dataset tree load "$dataset"
  assert_equal "status" "$status" 1
  assert_contains "admin" "$err" "dataset: $dataset: context share/admin: exists with kind query"
  assert_contains "a file's reference" "$err" \
    "dataset: $dataset: reference file tc-7-0-2 in share/admin: not placed, since the context was not loaded"
  assert_contains "a record's reference" "$err" \
    "dataset: $dataset: reference record marking-guidance-memo in share/admin: not placed, since the context was not loaded"
  assert_contains "its other reference" "$out" \
    "reference record marking-guidance-memo in share/intelligence: created"
  assert_equal "summary" "$(tail -n 1 <<<"$out")" \
    "$(load_summary "$dataset" 16 1 1 0 43 0 42 0 6)"
  assert_equal "references to admin" "$(jq '[.items[].contexts[]
    | select(. == "a0000000-0000-0000-0000-000000000002")] | length' "$state")" 0
  assert_equal "places into admin" \
    "$(calls | grep -c -- '/api/contexts/a0000000-0000-0000-0000-000000000002/items/' || true)" 0
}

test_a_reference_already_in_place_is_left_as_it_is() {
  write_fixture
  write_dataset
  run_dataset tree load "$dataset"
  id=$(jq -r '.items[] | select(.name == "tc-7-0-2.pdf") | .id' "$state")
  admin=$(jq -r '.contexts[] | select(.name == "admin") | .id' "$state")
  jq --arg id "$id" '.items |= map(if .id == $id then .contexts = [] else . end)' "$state" \
    >"$state.new"
  mv "$state.new" "$state"
  : >"$tmp/calls"
  run_dataset tree load "$dataset"
  assert_equal "status" "$status" 0
  assert_contains "re-placed" "$out" "reference file tc-7-0-2 in share/admin: created"
  assert_equal "places" "$(calls | grep -c -- '-X PUT ')" 1
  assert_contains "the one place" "$(calls | grep -- '-X PUT ')" "/api/contexts/$admin/items/$id"
  assert_equal "summary" "$(tail -n 1 <<<"$out")" \
    "$(load_summary "$dataset" 0 18 0 0 0 43 1 47 0)"
}

test_an_uploader_refusal_stops_the_load_naming_the_file() {
  write_fixture
  write_dataset
  write_stub dataset-upload 'echo "dataset-upload: POST /api/uploads answered 413" >&2; exit 1'
  run_dataset tree load "$dataset"
  assert_equal "status" "$status" 1
  assert_equal "err" "$err" \
    "dataset: $dataset: file eurlex-2011-833-en: dataset-upload: POST /api/uploads answered 413"
  assert_equal "uploads" "$(calls | grep -c '^dataset-upload ')" 1
  assert_equal "records" "$(calls | grep -c -- '-X POST .*/api/items$' || true)" 0
}

run_tests
