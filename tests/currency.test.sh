#!/usr/bin/env bash
# Tests for the currency script's compose Dockerfile FROM tags (scripts/currency.sh), run in a
# fixture project whose one compose Dockerfile builds from a ghcr.io image pinned at a version:
# crane ls answers from a stub, as does mise, so no test reads the network.
# shellcheck source=tests/lib.sh
source "$(dirname "$0")/lib.sh"

image=ghcr.io/example/service
pinned=0.0.9
latest=0.1.0

write_fixture() {
  project=$tmp/project
  mkdir -p "$project/compose/service"
  printf 'FROM %s:%s\n' "$image" "$1" >"$project/compose/service/Dockerfile"
  # shellcheck disable=SC2016 # The $1 is the stub's argument, expanded when the stub runs.
  write_stub mise 'case $1 in outdated) echo "{}" ;; latest) echo 1.25.1 ;; esac'
  write_stub crane "$2"
}

run_currency() {
  run env MISE_PROJECT_ROOT="$project" GO_MODULES= PEP723_SCRIPTS= HOLDS="${2:-}" \
    bash "$repo/scripts/currency.sh" "$1"
}

answers_tags() {
  printf '%s\n' "printf '%s\n' $pinned 0.1 $latest latest"
}

test_a_trailing_from_tag_is_reported() {
  write_fixture "$pinned" "$(answers_tags)"
  run_currency report
  assert_equal status "$status" 1
  assert_equal out "$out" "compose/service/Dockerfile: $image $pinned -> $latest"
  assert_contains calls "$(calls)" "crane ls $image"
}

test_a_current_from_tag_reports_nothing() {
  write_fixture "$latest" "$(answers_tags)"
  run_currency report
  assert_equal status "$status" 0
  assert_equal out "$out" ""
}

test_a_held_from_tag_is_reported_held() {
  write_fixture "$pinned" "$(answers_tags)"
  run_currency report "$image $pinned: waits on the schema change"
  assert_equal status "$status" 0
  assert_equal out "$out" "compose/service/Dockerfile: $image $pinned -> $latest held: waits on the schema change"
  run_currency upgrade "$image $pinned: waits on the schema change"
  assert_equal "upgrade status" "$status" 0
  assert_equal "held pin" "$(<"$project/compose/service/Dockerfile")" "FROM $image:$pinned"
}

test_upgrade_moves_the_from_tag_to_the_latest() {
  write_fixture "$pinned" "$(answers_tags)"
  run_currency upgrade
  assert_equal status "$status" 0
  assert_equal out "$out" "upgrade: compose/service/Dockerfile: $image $pinned -> $latest"
  assert_equal dockerfile "$(<"$project/compose/service/Dockerfile")" "FROM $image:$latest"
  run_currency report
  assert_equal "report after" "$out" ""
}

test_a_failing_crane_fails_currency() {
  write_fixture "$pinned" "echo 'UNAUTHORIZED: authentication required' >&2; exit 1"
  run_currency report
  [[ $status -ne 0 ]] || fail "currency exits 0 when crane ls fails"
  assert_contains stderr "$err" "UNAUTHORIZED: authentication required"
  run_currency upgrade
  [[ $status -ne 0 ]] || fail "upgrade exits 0 when crane ls fails"
  assert_equal "unchanged pin" "$(<"$project/compose/service/Dockerfile")" "FROM $image:$pinned"
}

run_tests
