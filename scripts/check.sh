#!/usr/bin/env bash
# The person's check: runs every step script under scripts/check/, each of which states its own
# step, in the order compose, shellcheck, go, lints, secrets, tests, dataset. Every step runs even
# when an earlier one fails, and the check exits 1 if any step fails. Writes nothing.
# Run it through `mise run check`.
set -uo pipefail

fail=0
for step in compose shellcheck go lints secrets tests dataset; do
  bash "$(dirname "$0")/check/$step.sh" || fail=1
done
exit "$fail"
