#!/usr/bin/env bash
# The check's lints step: lint-context and lint-references pass, each run even when the other
# fails. Writes nothing.
set -uo pipefail
cd "$(dirname "$0")/../.." || exit

fail=0
for lint in lint-context lint-references; do
  echo "check: $lint"
  if ! command -v "$lint" >/dev/null; then
    echo "FAIL: $lint is not on PATH; run mise install" >&2
    fail=1
    continue
  fi
  "$lint" || fail=1
done
exit "$fail"
