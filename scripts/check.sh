#!/usr/bin/env bash
# The check runs its five steps in order, each runnable alone: scripts/check/compose.sh validates
# the compose stack when one exists; scripts/check/shellcheck.sh shellchecks every tracked sh or
# bash script; scripts/check/lints.sh runs lint-context and lint-references; scripts/check/tests.sh
# runs every tests/*.test.sh; and scripts/check/dataset.sh checks dataset/dataset.json when it
# exists. Every step runs even when an earlier one fails, and the check exits 1 if any step fails.
# Writes nothing.
# Run it through `mise run check`.
set -uo pipefail

fail=0
for step in compose shellcheck lints tests dataset; do
  bash "$(dirname "$0")/check/$step.sh" || fail=1
done
exit "$fail"
