#!/usr/bin/env bash
# The harness the tree and live tests source in place of tests/lib.sh, which it sources: a curl
# stub that emulates Mikoshi's contexts API over a JSON state file of contexts, with its root, its
# children reads in pages of at most 100 by cursor, its create, and its delete confirmed by the
# descendant count, which withdraws the subtree's references; its /readyz; its items read in pages
# in creation order; its record items, whose sha256 is the posted bytes', and whose ingest moves
# through the states MIKOSHI_INGEST lists, one a read, or those MIKOSHI_INGEST_BY_NAME, a JSON
# object, lists under the item's name; its references; its item delete, which takes the item's
# references with it; and Bunrei's /readyz at BUNREI_URL, answering BUNREI_READY. A request whose
# "<method> <path>" matches the pattern MIKOSHI_FAIL names answers 503, and one matching
# MIKOSHI_IGNORE answers 204 and changes nothing. An uploader stub, which DATASET_UPLOAD names,
# emulates cmd/dataset-upload over the same state: it answers with the file item of the same name
# and sha256, or creates one, its ingest moving as a record's does. Beside them sit a fixture
# definition, a stand-in copy of the real dataset, and helpers that seed and read the state.
# shellcheck source=tests/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

root=00000000-0000-0000-0000-000000000000

# Writes the fixture definition (definition), the stub's state (state) holding the root alone and
# no items, the curl stub, and the uploader stub, with MIKOSHI_URL and BUNREI_URL naming the stubs'
# addresses, DATASET_UPLOAD the uploader stub, Bunrei ready, and every item's ingest pending then
# completed.
write_fixture() {
  definition=$tmp/fixture/dataset.json
  state=$tmp/mikoshi.json
  mkdir -p "$tmp/fixture"
  export MIKOSHI_URL=http://mikoshi.test:8080 MIKOSHI_STATE=$state
  export BUNREI_URL=http://bunrei.test:8081 BUNREI_READY=200 MIKOSHI_INGEST=completed
  export MIKOSHI_INGEST_BY_NAME='{}'
  export DATASET_UPLOAD=$stubs/dataset-upload
  jq -n --arg root "$root" '{contexts: [{id: $root, parent_id: null, name: "root",
    kind: "explicit", filter: null, created_at: "2026-01-01T00:00:00Z"}], items: [],
    records: [], uploads: 0}' >"$state"
  jq -n '{
    contexts: [
      {name: "tour", contexts: [{name: "docs"}, {name: "scan"}]},
      {name: "share", contexts: [{name: "ops", contexts: [{name: "harbor"}]}]},
      {name: "views", contexts: [
        {name: "audio", filter: [{field: "route", op: "eq", value: "audio"}]},
        {name: "long", filter: [
          {field: "route", op: "in", value: ["audio", "video"]},
          {field: "duration", op: "gt", value: 120}
        ]}
      ]}
    ],
    files: [],
    records: [],
    live_steps: [{op: "create", path: "share/drafts"}]
  }' >"$definition"
  write_stub curl "root=$root
$(cat <<'STUB'
method=GET data='' url='' disposition='' sha=''
while (($#)); do
  case $1 in
    -X) method=$2; shift ;;
    --data-raw) data=$2; sha=$(printf '%s' "$2" | sha256sum | cut -d' ' -f1); shift ;;
    --data-binary) data=$(<"${2#@}"); sha=$(sha256sum <"${2#@}" | cut -d' ' -f1); shift ;;
    -H) [[ $2 == Content-Disposition:* ]] && disposition=$2; shift ;;
    -w) shift ;;
    -*) ;;
    *) url=$1 ;;
  esac
  shift
done
if [[ $url == "$BUNREI_URL"/readyz ]]; then
  printf '{"status":"checked"}\n%s' "$BUNREI_READY"
  exit 0
fi
[[ -z ${MIKOSHI_DOWN:-} ]] || exit 7
route=${url#"$MIKOSHI_URL"}
path=${route%%\?*}
query=${route#"$path"}
query=${query#\?}
reply() {
  printf '%s\n%s' "$2" "$1"
  exit 0
}
problem() {
  reply "$1" "$(jq -nc --argjson status "$1" --arg detail "$2" '{status: $status, detail: $detail}')"
}
param() {
  tr '&' '\n' <<<"$query" | sed -n "s/^$1=//p"
}
known() {
  jq -e --arg id "$1" 'any(.contexts[]; .id == $id)' "$MIKOSHI_STATE" >/dev/null
}
item() {
  jq -c --arg id "$1" 'first(.items[] | select(.id == $id)) | del(.next)' "$MIKOSHI_STATE"
}
[[ -z ${MIKOSHI_FAIL:-} || "$method $path" != $MIKOSHI_FAIL ]] ||
  problem 503 "the database is unreachable"
[[ -z ${MIKOSHI_IGNORE:-} || "$method $path" != $MIKOSHI_IGNORE ]] || reply 204 ""
case "$method $path" in
  "GET /readyz")
    reply 200 '{"status":"ready","checks":[]}'
    ;;
  "POST /api/items")
    name=$(sed -n 's/^Content-Disposition: attachment; filename="\(.*\)"$/\1/p' <<<"$disposition")
    [[ -n $name ]] || problem 400 "a record requires a Content-Disposition file name"
    jq -e . <<<"$data" >/dev/null 2>&1 || problem 400 "the body is not JSON"
    count=$(jq '.records | length' "$MIKOSHI_STATE")
    id=$(printf '00000000-0000-0000-0002-%012d' "$((count + 1))")
    jq --arg id "$id" --arg name "$name" --arg data "$data" --arg sha "$sha" \
      --arg next "$MIKOSHI_INGEST" --argjson named "$MIKOSHI_INGEST_BY_NAME" '.records += [$data]
      | .items += [{id: $id, type: "record", name: $name, media_type: "application/json",
      sha256: $sha, ingest: "pending", contexts: [],
      next: ($named[$name] // $next | split(" "))}]' "$MIKOSHI_STATE" >"$MIKOSHI_STATE.new"
    mv "$MIKOSHI_STATE.new" "$MIKOSHI_STATE"
    reply 201 "$(item "$id")"
    ;;
  "GET /api/items")
    size=$(param size)
    size=${size:-20}
    ((size <= 100)) || problem 400 "size must be at most 100"
    offset=0
    cursor=$(param cursor)
    page=$(param page)
    if [[ -n $cursor ]]; then
      offset=${cursor#o}
    elif [[ -n $page ]]; then
      offset=$(((page - 1) * size))
    fi
    reply 200 "$(jq -c --argjson offset "$offset" --argjson size "$size" '
      [.items[] | del(.next)] | ($offset + $size) as $end
      | {items: .[$offset:$end], size: $size, more: (length > $end)}
      + (if length > $end then {next: "o\($end)"} else {} end)' "$MIKOSHI_STATE")"
    ;;
  "PUT /api/contexts/"*/items/*)
    id=${path#/api/contexts/}
    id=${id%%/*}
    item=${path##*/}
    known "$id" || problem 404 "no context"
    jq -e --arg id "$item" 'any(.items[]; .id == $id)' "$MIKOSHI_STATE" >/dev/null ||
      problem 404 "no item"
    jq -e --arg id "$id" 'any(.contexts[]; .id == $id and .kind == "query")' \
      "$MIKOSHI_STATE" >/dev/null && problem 409 "a query context takes no reference"
    jq --arg id "$id" --arg item "$item" '.items |= map(if .id == $item
      and (.contexts | index($id) | not) then .contexts += [$id] else . end)' "$MIKOSHI_STATE" \
      >"$MIKOSHI_STATE.new"
    mv "$MIKOSHI_STATE.new" "$MIKOSHI_STATE"
    reply 204 ""
    ;;
  "GET /api/items/"*)
    id=${path#/api/items/}
    jq -e --arg id "$id" 'any(.items[]; .id == $id)' "$MIKOSHI_STATE" >/dev/null ||
      problem 404 "no item"
    jq --arg id "$id" '.items |= map(if .id == $id and (.next | length) > 0
      then .ingest = .next[0] | .next = .next[1:] else . end)' "$MIKOSHI_STATE" \
      >"$MIKOSHI_STATE.new"
    mv "$MIKOSHI_STATE.new" "$MIKOSHI_STATE"
    reply 200 "$(item "$id")"
    ;;
  "DELETE /api/items/"*)
    id=${path#/api/items/}
    jq -e --arg id "$id" 'any(.items[]; .id == $id)' "$MIKOSHI_STATE" >/dev/null ||
      problem 404 "no item"
    jq --arg id "$id" '.items |= map(select(.id != $id))' "$MIKOSHI_STATE" >"$MIKOSHI_STATE.new"
    mv "$MIKOSHI_STATE.new" "$MIKOSHI_STATE"
    reply 204 ""
    ;;
  "GET /api/contexts/"*/children)
    id=${path#/api/contexts/}
    id=${id%/children}
    known "$id" || problem 404 "no context"
    size=$(param size)
    size=${size:-20}
    ((size <= 100)) || problem 400 "size must be at most 100"
    offset=0
    cursor=$(param cursor)
    page=$(param page)
    if [[ -n $cursor ]]; then
      offset=${cursor#o}
    elif [[ -n $page ]]; then
      offset=$(((page - 1) * size))
    fi
    reply 200 "$(jq -c --arg id "$id" --argjson offset "$offset" --argjson size "$size" '
      [.contexts[] | select(.parent_id == $id)] | sort_by(.name) | ($offset + $size) as $end
      | {items: .[$offset:$end], size: $size, more: (length > $end)}
      + (if length > $end then {next: "o\($end)"} else {} end)' "$MIKOSHI_STATE")"
    ;;
  "GET /api/contexts/"*)
    id=${path#/api/contexts/}
    known "$id" || problem 404 "no context"
    reply 200 "$(jq -c --arg id "$id" 'first(.contexts[] | select(.id == $id))' "$MIKOSHI_STATE")"
    ;;
  "POST /api/contexts")
    parent=$(jq -r .parent_id <<<"$data")
    known "$parent" || problem 404 "parent not found"
    jq -e --arg id "$parent" 'any(.contexts[]; .id == $id and .kind == "query")' \
      "$MIKOSHI_STATE" >/dev/null && problem 409 "query parent"
    jq -e --arg id "$parent" --arg name "$(jq -r .name <<<"$data")" \
      'any(.contexts[]; .parent_id == $id and .name == $name)' "$MIKOSHI_STATE" >/dev/null &&
      problem 409 "name taken"
    jq -e '(.kind == "explicit" and .filter == null)
      or (.kind == "query" and (.filter | type) == "array" and length > 0)' <<<"$data" \
      >/dev/null || problem 400 "bad kind or filter"
    id=$(printf '00000000-0000-0000-0001-%012d' "$(jq '[.contexts[].id
      | select(startswith("00000000-0000-0000-0001-"))[24:] | tonumber] | max // 0 | . + 1' \
      "$MIKOSHI_STATE")")
    jq --arg id "$id" --argjson body "$data" '.contexts += [$body + {id: $id,
      created_at: "2026-01-02T00:00:00Z"}]' "$MIKOSHI_STATE" >"$MIKOSHI_STATE.new"
    mv "$MIKOSHI_STATE.new" "$MIKOSHI_STATE"
    reply 201 "$(jq -c --arg id "$id" 'first(.contexts[] | select(.id == $id))' "$MIKOSHI_STATE")"
    ;;
  "DELETE /api/contexts/"*)
    id=${path#/api/contexts/}
    [[ $id == "$root" ]] && problem 409 "the root context is fixed"
    known "$id" || problem 404 "no context"
    confirm=$(param confirm)
    [[ $query != *confirm=* || $confirm =~ ^[0-9]+$ ]] || problem 400 "bad confirm"
    subtree=$(jq -c --arg id "$id" '.contexts as $all
      | [$id | recurse(. as $p | $all[] | select(.parent_id == $p) | .id)]' "$MIKOSHI_STATE")
    count=$(($(jq length <<<"$subtree") - 1))
    if ((${confirm:-0} != count)); then
      reply 409 "$(jq -nc --argjson count "$count" '{status: 409,
        detail: "the delete is not confirmed", descendants: $count}')"
    fi
    jq --argjson subtree "$subtree" '.contexts |= map(select(.id | IN($subtree[]) | not))
      | .items[].contexts |= map(select(IN($subtree[]) | not))' \
      "$MIKOSHI_STATE" >"$MIKOSHI_STATE.new"
    mv "$MIKOSHI_STATE.new" "$MIKOSHI_STATE"
    reply 204 ""
    ;;
esac
problem 405 "the stub takes no $method $path"
STUB
)"
  write_stub dataset-upload "$(cat <<'STUB'
file='' name=''
while (($#)); do
  case $1 in
    -file) file=$2; shift ;;
    -name) name=$2; shift ;;
    -url) shift ;;
  esac
  shift
done
[[ -f $file ]] || { echo "dataset-upload: open $file: no such file" >&2; exit 1; }
name=${name:-${file##*/}}
sha=$(sha256sum <"$file" | cut -d' ' -f1)
found=$(jq -c --arg name "$name" --arg sha "$sha" 'first(.items[] | select(.type == "file"
  and .name == $name and .sha256 == $sha)) // empty | del(.next)' "$MIKOSHI_STATE")
if [[ -n $found ]]; then
  echo "$found"
  exit 0
fi
id=$(printf '00000000-0000-0000-0003-%012d' "$(($(jq .uploads "$MIKOSHI_STATE") + 1))")
jq --arg id "$id" --arg name "$name" --arg sha "$sha" --arg next "$MIKOSHI_INGEST" \
  --argjson named "$MIKOSHI_INGEST_BY_NAME" '.uploads += 1 | .items += [{id: $id, type: "file",
  name: $name, sha256: $sha, ingest: "pending", contexts: [],
  next: ($named[$name] // $next | split(" "))}]' "$MIKOSHI_STATE" \
  >"$MIKOSHI_STATE.new"
mv "$MIKOSHI_STATE.new" "$MIKOSHI_STATE"
jq -c --arg id "$id" 'first(.items[] | select(.id == $id)) | del(.next)' "$MIKOSHI_STATE"
STUB
)"
}

# Writes a stand-in copy of dataset/dataset.json and its records (dataset), in which each file's
# content is its id and a newline, and its pinned sha256 and size are that content's; a
# docs-corpus checkout pinning the corpus files' stand-ins in its MANIFEST.json at tag v0.2.0
# (DOCS_CORPUS); and a cache (DATASET_CACHE) holding every non-live file's stand-in. The jq filter
# given, if any, rewrites the stand-in definition before the cache is filled.
write_dataset() {
  local id sha pins='{}' edit=${1:-.}
  dataset=$tmp/dataset/dataset.json
  mkdir -p "$tmp/dataset" "$tmp/corpus" "$tmp/cache"
  export DATASET_CACHE=$tmp/cache DOCS_CORPUS=$tmp/corpus
  cp -R "$repo/dataset/records" "$tmp/dataset/"
  while IFS= read -r id; do
    sha=$(printf '%s\n' "$id" | sha256sum | cut -d' ' -f1)
    pins=$(jq -c --arg id "$id" --arg sha "$sha" --argjson bytes "$((${#id} + 1))" \
      '.[$id] = {sha256: $sha, bytes: $bytes}' <<<"$pins")
  done < <(jq -r '.files[].id' "$repo/dataset/dataset.json")
  jq --argjson pins "$pins" '.files |= map($pins[.id] as $pin
    | if has("corpus") then . elif has("bytes") then . + $pin else .sha256 = $pin.sha256 end)
    | '"$edit" "$repo/dataset/dataset.json" >"$dataset"
  jq --argjson pins "$pins" '{version: 1, files: [.files[] | select(has("corpus"))
    | {path: .corpus} + $pins[.id]]}' "$dataset" >"$tmp/corpus/MANIFEST.json"
  git -C "$tmp/corpus" init -q
  git -C "$tmp/corpus" add .
  git -C "$tmp/corpus" -c user.name=test -c user.email=test@example.org commit -qm corpus
  git -C "$tmp/corpus" tag v0.2.0
  while IFS= read -r id; do
    printf '%s\n' "$id" >"$tmp/cache/$(jq -r --arg id "$id" '.[$id].sha256' <<<"$pins")"
  done < <(jq -r '.files[] | select(.live != true) | .id' "$dataset")
}

# Writes the stand-in dataset as write_dataset does, with Ghost Tape No. 10 and OPORD v2 flagged
# live.
write_live_dataset() {
  write_dataset '.files |= map(if .id | IN("ghost-tape-no-10", "opord-26-03-v2")
    then .live = true else . end)'
}

# Prints the summary line of a load: load_summary <name> followed by the counts of contexts
# created, existing, differing, and skipped, of items created and existing, and of references
# created, existing, and skipped.
load_summary() {
  echo "$1: contexts $2 created, $3 exists, $4 differ, $5 skipped; items $6 created, $7 exists;" \
    "references $8 created, $9 exists, ${10} skipped"
}

# Adds a context to the stub's state and prints its id: seed <id> <parent id> <name> [filter].
seed() {
  local kind=explicit filter=${4:-null}
  [[ $filter == null ]] || kind=query
  jq --arg id "$1" --arg parent "$2" --arg name "$3" --arg kind "$kind" --argjson filter "$filter" \
    '.contexts += [{id: $id, parent_id: $parent, name: $name, kind: $kind, filter: $filter,
    created_at: "2026-01-01T00:00:00Z"}]' "$state" >"$state.new"
  mv "$state.new" "$state"
}

# Prints the sha256 of the stand-in content write_dataset gives the file with the id given.
sha_of() {
  printf '%s\n' "$1" | sha256sum | cut -d' ' -f1
}

# Adds an item to the stub's state, its ingest completed:
# seed_item <id> <type> <name> <sha256> [context id...].
seed_item() {
  jq --arg id "$1" --arg type "$2" --arg name "$3" --arg sha "$4" \
    --args '.items += [{id: $id, type: $type, name: $name, sha256: $sha, ingest: "completed",
    contexts: $ARGS.positional}]' "${@:5}" <"$state" >"$state.new"
  mv "$state.new" "$state"
}

# Prints the context at the path given in the stub's state, as {parent, kind, filter}, the parent
# as its name, or nothing when there is none.
context_at() {
  jq -c --arg path "$1" '.contexts as $all
    | def at($id; $names): if $names == [] then first($all[] | select(.id == $id))
        else first($all[] | select(.parent_id == $id and .name == $names[0])) as $c
        | at($c.id; $names[1:]) end;
    (at("'"$root"'"; $path | split("/")) // empty)
    | {parent: (.parent_id as $p | first($all[] | select(.id == $p)).name), kind, filter}' "$state"
}
