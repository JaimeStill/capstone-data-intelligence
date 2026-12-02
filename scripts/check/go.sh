#!/usr/bin/env bash
# The check's Go step: in each module of $GO_MODULES, with GOWORK=off, the gates in order (build,
# vet, gofmt, fix, tidy, test, lint), stopping at the first that fails. A go or golangci-lint
# missing from PATH fails the step. Writes nothing.
# See architecture/standards/go-elemental/principles/release-and-ci.md
set -eu
root=$(cd "$(dirname "$0")/../.." && pwd)
export GOWORK=off

[[ -n ${GO_MODULES:-} ]] || exit 0
for tool in go golangci-lint; do
  if ! command -v "$tool" >/dev/null; then
    echo "FAIL: $tool is not on PATH; run mise install" >&2
    exit 1
  fi
done
for mod in $GO_MODULES; do
  echo "check: go $mod"
  cd "$root/$mod"
  go build -o /dev/null ./...
  go vet ./...
  unformatted=$(gofmt -l .)
  if [[ -n $unformatted ]]; then
    echo "FAIL: gofmt: unformatted files:" >&2
    echo "$unformatted" >&2
    exit 1
  fi
  go fix -diff ./...
  go mod tidy -diff
  go test -race ./...
  golangci-lint run ./...
done
