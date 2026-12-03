#!/usr/bin/env bash
# Tests for the demo dataset itself, dataset/dataset.json and its records: the definition passes
# dataset tree check, keeps its tour files, share files, and records, and declares nothing live.
# shellcheck source=tests/lib.sh
source "$(dirname "$0")/lib.sh"

definition=$repo/dataset/dataset.json

count() {
  jq "[$1] | length" "$definition"
}

test_the_dataset_definition_passes_the_tree_check() {
  run_dataset tree check "$definition"
  assert_equal status "$status" 0
  assert_equal stdout "$out" \
    "$definition: valid, 18 contexts, 38 files, 8 records, 0 live steps"
  assert_equal stderr "$err" ""
}

test_the_dataset_keeps_its_tour_share_and_records_and_nothing_live() {
  assert_equal "tour files" "$(count '.files[] | select(any(.contexts[]; startswith("tour/")))')" 11
  assert_equal "share files" \
    "$(count '.files[] | select(any(.contexts[]; startswith("share/")))')" 27
  assert_equal records "$(count '.records[]')" 8
  assert_equal "live files" "$(count '.files[] | select(.live == true)')" 0
  assert_equal "live steps" "$(jq 'has("live_steps")' "$definition")" false
  assert_equal "share files in more than one branch" \
    "$(count '.files[] | select([.contexts[] | select(startswith("share/")) | split("/")[1]] | unique | length > 1)')" 4
}

run_tests
