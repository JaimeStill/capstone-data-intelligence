#!/usr/bin/env bash
# The check's lints step: lint-context and lint-references pass, each run even when the other
# fails. Writes nothing.
set -uo pipefail
cd "$(dirname "$0")/../.." || exit

run_lint() {
  echo "check: $1"
  if ! command -v "$1" >/dev/null; then
    echo "FAIL: $1 is not on PATH; run mise install" >&2
    return 1
  fi
  "$1"
}

fail=0
run_lint lint-context || fail=1
run_lint lint-references || fail=1
exit "$fail"
