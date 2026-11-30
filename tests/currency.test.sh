#!/usr/bin/env bash
# Tests for the currency script's compose build contexts (scripts/currency.sh), run in a fixture
# project whose one compose file builds from a git URL pinned at a commit: git ls-remote answers
# from a stub, as does mise, so no test reads the network, and every other git call passes
# through to the real git.
# shellcheck source=tests/lib.sh
source "$(dirname "$0")/lib.sh"

url=https://github.com/example/service.git
pinned=1111111111111111111111111111111111111111
head=2222222222222222222222222222222222222222
real_git=$(command -v git)

# Writes the fixture project's compose file, building from $url at the commit given, and the
# mise and git stubs, git ls-remote printing the body given for main's head.
write_fixture() {
  project=$tmp/project
  mkdir -p "$project/compose"
  printf 'services:\n  service:\n    build:\n      context: %s#%s\n' "$url" "$1" \
    >"$project/compose/service.yml"
  # shellcheck disable=SC2016 # The $1 is the stub's argument, expanded when the stub runs.
  write_stub mise 'case $1 in outdated) echo "{}" ;; latest) echo 1.25.1 ;; esac'
  write_stub git "if [ \"\$1\" = ls-remote ]; then $2; else exec $real_git \"\$@\"; fi"
}

# Runs the currency script in the fixture project with the mode and HOLDS given, as run does.
run_currency() {
  run env MISE_PROJECT_ROOT="$project" GO_MODULES= PEP723_SCRIPTS= HOLDS="${2:-}" \
    bash "$repo/scripts/currency.sh" "$1"
}

answers_head() {
  printf '%s\n' "printf '%s\trefs/heads/main\n' $head"
}

test_a_trailing_build_context_is_reported() {
  write_fixture "$pinned" "$(answers_head)"
  run_currency report
  assert_equal status "$status" 1
  assert_equal out "$out" "compose/service.yml: $url $pinned -> $head"
  assert_contains calls "$(calls)" "git ls-remote $url refs/heads/main"
}

test_a_current_build_context_reports_nothing() {
  write_fixture "$head" "$(answers_head)"
  run_currency report
  assert_equal status "$status" 0
  assert_equal out "$out" ""
}

test_a_held_build_context_is_reported_held() {
  write_fixture "$pinned" "$(answers_head)"
  run_currency report "$url $pinned: waits on the schema change"
  assert_equal status "$status" 0
  assert_equal out "$out" "compose/service.yml: $url $pinned -> $head held: waits on the schema change"
  run_currency upgrade "$url $pinned: waits on the schema change"
  assert_equal "upgrade status" "$status" 0
  assert_contains "held pin" "$(<"$project/compose/service.yml")" "context: $url#$pinned"
}

test_upgrade_moves_the_pin_to_the_head() {
  write_fixture "$pinned" "$(answers_head)"
  run_currency upgrade
  assert_equal status "$status" 0
  assert_equal out "$out" "upgrade: compose/service.yml: $url $pinned -> $head"
  assert_equal compose "$(<"$project/compose/service.yml")" \
    "$(printf 'services:\n  service:\n    build:\n      context: %s#%s' "$url" "$head")"
  run_currency report
  assert_equal "report after" "$out" ""
}

test_a_failing_ls_remote_fails_currency() {
  write_fixture "$pinned" "echo 'fatal: repository not found' >&2; exit 128"
  run_currency report
  [[ $status -ne 0 ]] || fail "currency exits 0 when git ls-remote fails"
  assert_contains stderr "$err" "fatal: repository not found"
  run_currency upgrade
  [[ $status -ne 0 ]] || fail "upgrade exits 0 when git ls-remote fails"
  assert_contains "unchanged pin" "$(<"$project/compose/service.yml")" "context: $url#$pinned"
}

run_tests
