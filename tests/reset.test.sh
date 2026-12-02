#!/usr/bin/env bash
# Tests for dataset tree reset (lib/tree.sh, lib/mikoshi.sh), against a fixture definition and a
# stand-in copy of the real dataset/dataset.json, through tests/mikoshi.sh's curl stub of
# Mikoshi's contexts API.
# shellcheck source=tests/mikoshi.sh
source "$(dirname "$0")/mikoshi.sh"

top_id() {
  jq -r --arg root "$root" --arg name "$1" \
    'first(.contexts[] | select(.parent_id == $root and .name == $name)) | .id' "$state"
}

tree_shape() {
  jq -c '.contexts as $all | [.contexts[] | {parent: (.parent_id as $p
    | first($all[] | select(.id == $p)).name), name, kind, filter}] | sort_by(.parent, .name)[]' \
    "$state"
}

test_reset_after_a_load_deletes_the_three_subtrees() {
  write_fixture
  seed a0000000-0000-0000-0000-000000000001 "$root" foreign
  seed a0000000-0000-0000-0000-000000000002 a0000000-0000-0000-0000-000000000001 inner
  run_dataset tree load "$definition"
  : >"$tmp/calls"
  run_dataset tree reset "$definition"
  assert_equal "status" "$status" 0
  assert_equal "err" "$err" ""
  assert_equal "out" "$out" "context tour: deleted (2 descendants)
context share: deleted (2 descendants)
context views: deleted (2 descendants)
$definition: items 0 deleted; contexts 3 deleted, 0 absent"
  assert_equal "contexts left" "$(jq -c '[.contexts[].name] | sort' "$state")" \
    '["foreign","inner","root"]'
  assert_equal "unconfirmed deletes" "$(calls | grep -c -- '-X DELETE .*/api/contexts/[^?]*$')" 3
  assert_equal "confirmed deletes" "$(calls | grep -c -- '-X DELETE .*?confirm=2$')" 3
}

test_reset_on_an_empty_store_reports_every_context_absent() {
  write_fixture
  run_dataset tree reset "$definition"
  assert_equal "status" "$status" 0
  assert_equal "err" "$err" ""
  assert_equal "out" "$out" "context tour: absent
context share: absent
context views: absent
$definition: items 0 deleted; contexts 0 deleted, 3 absent"
  assert_equal "deletes" "$(calls | grep -c -- '-X DELETE' || true)" 0
}

test_a_leaf_top_level_context_is_deleted_on_the_first_request() {
  write_fixture
  seed a0000000-0000-0000-0000-000000000001 "$root" tour
  run_dataset tree reset "$definition"
  assert_equal "status" "$status" 0
  assert_contains "tour" "$out" "context tour: deleted (0 descendants)"
  assert_equal "deletes" "$(calls | grep -c -- '-X DELETE')" 1
}

test_load_reset_load_ends_with_the_tree_of_one_load() {
  write_fixture
  run_dataset tree load "$definition"
  tree_shape >"$tmp/once"
  run_dataset tree reset "$definition"
  run_dataset tree load "$definition"
  assert_equal "status" "$status" 0
  assert_equal "summary" "$(tail -n 1 <<<"$out")" \
    "$(load_summary "$definition" 9 0 0 0 0 0 0 0 0)"
  assert_equal "tree" "$(tree_shape)" "$(cat "$tmp/once")"
}

test_a_live_step_context_goes_with_its_subtree_and_one_outside_stays() {
  write_fixture
  run_dataset tree load "$definition"
  seed a0000000-0000-0000-0000-000000000001 "$(top_id share)" drafts
  seed a0000000-0000-0000-0000-000000000002 "$root" inbox
  run_dataset tree reset "$definition"
  assert_equal "status" "$status" 0
  assert_contains "share" "$out" "context share: deleted (3 descendants)"
  assert_equal "drafts" "$(jq '[.contexts[] | select(.name == "drafts")] | length' "$state")" 0
  assert_equal "contexts left" "$(jq -c '[.contexts[].name] | sort' "$state")" \
    '["inbox","root"]'
}

test_an_unreachable_api_is_refused_naming_mikoshi_url() {
  write_fixture
  write_stub curl 'exit 7'
  run_dataset tree reset "$definition"
  assert_equal "status" "$status" 1
  assert_equal "out" "$out" ""
  assert_equal "err" "$err" "dataset: $definition: cannot reach Mikoshi at http://mikoshi.test:8080; start it, or set MIKOSHI_URL to its address"
}

test_an_invalid_definition_is_refused_before_any_call() {
  write_fixture
  jq '.contexts[0].name = "a/b"' "$definition" >"$definition.new"
  mv "$definition.new" "$definition"
  run_dataset tree reset "$definition"
  assert_equal "status" "$status" 1
  assert_contains "err" "$err" "name must be a non-empty string without /"
  assert_equal "calls" "$(calls)" ""
}

test_the_root_is_never_targeted() {
  write_fixture
  run_dataset tree load "$definition"
  run_dataset tree reset "$definition"
  assert_equal "deletes of the root" "$(calls | grep -c -- "-X DELETE .*/$root" || true)" 0
  assert_equal "root" "$(jq -r --arg root "$root" '.contexts[] | select(.id == $root) | .name' \
    "$state")" root
  : >"$tmp/calls"
  write_command probe delete 'Deletes the root' "mikoshi_delete $root"
  run "$clone/bin/dataset-probe-delete"
  assert_equal "status" "$status" 1
  assert_equal "out" "$out" "the root context is never deleted"
  assert_equal "calls" "$(calls)" ""
}

sha_of() {
  printf '%s\n' "$1" | sha256sum | cut -d' ' -f1
}

# Adds an item to the stub's state: seed_item <id> <type> <name> <sha256> [context id...].
seed_item() {
  jq --arg id "$1" --arg type "$2" --arg name "$3" --arg sha "$4" \
    --args '.items += [{id: $id, type: $type, name: $name, sha256: $sha, ingest: "completed",
    contexts: $ARGS.positional}]' "${@:5}" <"$state" >"$state.new"
  mv "$state.new" "$state"
}

test_the_real_dataset_resets_after_its_load() {
  write_fixture
  write_dataset
  run_dataset tree load "$dataset"
  fm=$(jq -r '.items[] | select(.name == "fm-5-0.pdf") | .id' "$state")
  : >"$tmp/calls"
  run_dataset tree reset "$dataset"
  assert_equal "status" "$status" 0
  assert_equal "err" "$err" ""
  assert_equal "summary" "$(tail -n 1 <<<"$out")" \
    "$dataset: items 43 deleted; contexts 3 deleted, 0 absent"
  assert_equal "file lines" "$(grep -c '^file .*: deleted (item .*)$' <<<"$out")" 35
  assert_equal "record lines" "$(grep -c '^record .*: deleted (item .*)$' <<<"$out")" 8
  assert_contains "a file's line" "$out" "file fm-5-0: deleted (item $fm)"
  assert_equal "order" "$(grep -o '^[a-z]*' <<<"$out" | uniq | tr '\n' ' ')" \
    "file record context "
  assert_equal "items left" "$(jq '.items | length' "$state")" 0
  assert_equal "item deletes" "$(calls | grep -c -- '-X DELETE .*/api/items/')" 43
  assert_equal "contexts left" "$(jq -c '[.contexts[].name]' "$state")" '["root"]'
}

test_a_live_files_item_and_a_duplicate_are_deleted() {
  write_fixture
  write_dataset
  run_dataset tree load "$dataset"
  psyops=$(jq -r '.contexts[] | select(.name == "psyops") | .id' "$state")
  seed_item c0000000-0000-0000-0000-000000000001 file ghost-tape-no-10.ogg \
    "$(sha_of ghost-tape-no-10)" "$psyops"
  seed_item c0000000-0000-0000-0000-000000000002 file ghost-tape-no-10.ogg \
    "$(sha_of ghost-tape-no-10)"
  seed_item c0000000-0000-0000-0000-000000000003 file opord-26-03-v2.docx \
    "$(sha_of opord-26-03-v2)"
  seed_item c0000000-0000-0000-0000-000000000004 file fm-5-0.pdf "$(sha_of fm-5-0)"
  seed_item c0000000-0000-0000-0000-000000000005 record leaflet-catalog.json \
    "$(sha256sum <"$tmp/dataset/records/leaflet-catalog.json" | cut -d' ' -f1)"
  run_dataset tree reset "$dataset"
  assert_equal "status" "$status" 0
  assert_equal "err" "$err" ""
  assert_contains "the live file" "$out" \
    "file ghost-tape-no-10: deleted (item c0000000-0000-0000-0000-000000000001)
file ghost-tape-no-10: deleted (item c0000000-0000-0000-0000-000000000002)"
  assert_contains "the other live file" "$out" \
    "file opord-26-03-v2: deleted (item c0000000-0000-0000-0000-000000000003)"
  assert_contains "a loaded file's duplicate" "$out" \
    "file fm-5-0: deleted (item c0000000-0000-0000-0000-000000000004)"
  assert_contains "a loaded record's duplicate" "$out" \
    "record leaflet-catalog: deleted (item c0000000-0000-0000-0000-000000000005)"
  assert_equal "fm-5-0 lines" "$(grep -c '^file fm-5-0: deleted' <<<"$out")" 2
  assert_equal "summary" "$(tail -n 1 <<<"$out")" \
    "$dataset: items 48 deleted; contexts 3 deleted, 0 absent"
  assert_equal "items left" "$(jq '.items | length' "$state")" 0
}

test_items_that_differ_from_every_identity_survive() {
  write_fixture
  write_dataset
  run_dataset tree load "$dataset"
  psyops=$(jq -r '.contexts[] | select(.name == "psyops") | .id' "$state")
  seed a0000000-0000-0000-0000-000000000001 "$root" foreign
  foreign=a0000000-0000-0000-0000-000000000001
  seed_item c0000000-0000-0000-0000-000000000001 file fm-5-0.pdf "$(sha_of other)" \
    "$psyops" "$foreign"
  seed_item c0000000-0000-0000-0000-000000000002 file fm-5-0-copy.pdf "$(sha_of fm-5-0)" \
    "$foreign"
  seed_item c0000000-0000-0000-0000-000000000003 file ghost-tape-no-10.ogg "$(sha_of other)"
  seed_item c0000000-0000-0000-0000-000000000004 record notes.json "$(sha_of notes)" "$psyops"
  seed_item c0000000-0000-0000-0000-000000000005 record fm-5-0.pdf "$(sha_of fm-5-0)"
  seed_item c0000000-0000-0000-0000-000000000006 file leaflet-catalog.json \
    "$(sha256sum <"$tmp/dataset/records/leaflet-catalog.json" | cut -d' ' -f1)"
  run_dataset tree reset "$dataset"
  assert_equal "status" "$status" 0
  assert_equal "err" "$err" ""
  assert_equal "summary" "$(tail -n 1 <<<"$out")" \
    "$dataset: items 43 deleted; contexts 3 deleted, 0 absent"
  assert_equal "survivors" "$(jq -c '[.items[] | {id: .id[-1:], contexts}]' "$state")" \
    '[{"id":"1","contexts":["'"$foreign"'"]},{"id":"2","contexts":["'"$foreign"'"]},{"id":"3","contexts":[]},{"id":"4","contexts":[]},{"id":"5","contexts":[]},{"id":"6","contexts":[]}]'
  assert_equal "survivor lines" "$(grep -c 'c0000000' <<<"$out" || true)" 0
}

test_reset_needs_no_cache_but_reads_the_corpus_manifest() {
  write_fixture
  write_dataset
  run_dataset tree load "$dataset"
  rm -rf "$DATASET_CACHE"
  run_dataset tree reset "$dataset"
  assert_equal "status" "$status" 0
  assert_equal "summary" "$(tail -n 1 <<<"$out")" \
    "$dataset: items 43 deleted; contexts 3 deleted, 0 absent"
}

test_an_unreadable_corpus_manifest_is_refused_before_any_call() {
  write_fixture
  write_dataset
  run_dataset tree load "$dataset"
  cp "$state" "$tmp/before.json"
  : >"$tmp/calls"
  export DOCS_CORPUS=$tmp/nowhere
  run_dataset tree reset "$dataset"
  assert_equal "status" "$status" 1
  assert_equal "out" "$out" ""
  assert_contains "err" "$err" \
    "dataset: $dataset: file eurlex-2011-833-en: no docs-corpus checkout at $tmp/nowhere; clone docs-corpus there, or set DOCS_CORPUS to its checkout"
  assert_equal "calls" "$(calls)" ""
  assert_equal "state" "$(cat "$state")" "$(cat "$tmp/before.json")"
}

test_an_item_delete_mikoshi_refuses_stops_the_reset() {
  write_fixture
  write_dataset
  run_dataset tree load "$dataset"
  sed -i 's/^  "DELETE \/api\/items\/"\*)$/&\n    problem 503 "the database is unreachable"/' "$stubs/curl"
  run_dataset tree reset "$dataset"
  assert_equal "status" "$status" 1
  assert_equal "out" "$out" ""
  assert_equal "err" "$err" "dataset: $dataset: file eurlex-2011-833-en: DELETE /api/items/$(jq -r \
    '.items[0].id' "$state") answered 503: the database is unreachable"
  assert_equal "context deletes" "$(calls | grep -c -- '-X DELETE .*/api/contexts/' || true)" 0
}

run_tests
