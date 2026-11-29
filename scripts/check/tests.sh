#!/usr/bin/env bash
# The check's tests step: every tests/*.test.sh passes, each run even when another fails. Writes
# nothing.
set -uo pipefail
cd "$(dirname "$0")/../.." || exit

echo "check: tests"
fail=0
for test in tests/*.test.sh; do
  [[ -e $test ]] || continue
  bash "$test" || fail=1
done
exit "$fail"
