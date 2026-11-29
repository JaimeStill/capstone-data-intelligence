#!/usr/bin/env bash
# The check's compose step: docker compose validates the compose stack when compose.yml exists.
# Writes nothing.
set -uo pipefail
cd "$(dirname "$0")/../.." || exit

[[ -f compose.yml ]] || exit 0
echo "check: compose"
docker compose config -q
