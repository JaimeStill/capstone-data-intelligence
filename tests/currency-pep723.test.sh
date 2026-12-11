#!/usr/bin/env bash
# Tests for the PEP 723 script currency script (scripts/currency-pep723.sh), run in a fixture
# project whose one script pins a package at a version: uv answers from a stub, so no test reads
# the network.
# shellcheck source=tests/lib.sh
source "$(dirname "$0")/lib.sh"

package=openpyxl
pinned=3.1.5
latest=3.1.6

write_fixture() {
  project=$tmp/project
  mkdir -p "$project/lib"
  printf '# /// script\n# dependencies = ["%s==%s"]\n# ///\n"%s==%s"\n' \
    "$package" "$1" "$package" "$1" >"$project/lib/script.py"
  write_stub uv "$2"
}

run_currency() {
  run env MISE_PROJECT_ROOT="$project" PEP723_SCRIPTS=lib/script.py HOLDS="${2:-}" \
    bash "$repo/scripts/currency-pep723.sh" "$1"
}

answers_outdated() {
  # shellcheck disable=SC2016 # The $1 is the stub's argument, expanded when the stub runs.
  printf 'case $1 in tree) echo "%s v%s (latest: v%s)" ;; esac\n' "$package" "$pinned" "$latest"
}

test_a_trailing_package_is_reported() {
  write_fixture "$pinned" "$(answers_outdated)"
  run_currency report
  assert_equal status "$status" 1
  assert_equal out "$out" "lib/script.py: $package $pinned -> $latest"
  assert_contains calls "$(calls)" "uv tree -q --script lib/script.py --outdated --depth 0 --locked"
}

test_a_current_package_reports_nothing() {
  write_fixture "$latest" ""
  run_currency report
  assert_equal status "$status" 0
  assert_equal out "$out" ""
}

test_a_held_package_is_reported_held() {
  write_fixture "$pinned" "$(answers_outdated)"
  run_currency report "$package $pinned: waits on the new layout"
  assert_equal status "$status" 0
  assert_equal out "$out" "lib/script.py: $package $pinned -> $latest held: waits on the new layout"
  run_currency upgrade "$package $pinned: waits on the new layout"
  assert_equal "upgrade status" "$status" 0
  assert_contains "held pin" "$(<"$project/lib/script.py")" "# dependencies = [\"$package==$pinned\"]"
}

test_upgrade_moves_the_pin_in_the_header_and_locks_again() {
  write_fixture "$pinned" "$(answers_outdated)"
  run_currency upgrade
  assert_equal status "$status" 0
  assert_equal out "$out" "upgrade: lib/script.py: $package $pinned -> $latest"
  assert_equal script "$(<"$project/lib/script.py")" \
    "$(printf '# /// script\n# dependencies = ["%s==%s"]\n# ///\n"%s==%s"' \
      "$package" "$latest" "$package" "$pinned")"
  assert_contains calls "$(calls)" "uv lock -q --script lib/script.py --check"
}

test_a_failing_uv_fails_currency() {
  write_fixture "$pinned" "echo 'error: lockfile needs to be updated' >&2; exit 1"
  run_currency report
  [[ $status -ne 0 ]] || fail "currency exits 0 when uv tree fails"
  assert_contains stderr "$err" "error: lockfile needs to be updated"
  run_currency upgrade
  [[ $status -ne 0 ]] || fail "upgrade exits 0 when uv tree fails"
  assert_contains "unchanged pin" "$(<"$project/lib/script.py")" "\"$package==$pinned\"]"
}

run_tests
