#!/usr/bin/env bash
# The check's dataset step: bin/dataset tree check passes on dataset/dataset.json when it exists.
# Writes nothing.
set -uo pipefail
cd "$(dirname "$0")/../.." || exit

[[ -f dataset/dataset.json ]] || exit 0
echo "check: dataset"
bin/dataset tree check
