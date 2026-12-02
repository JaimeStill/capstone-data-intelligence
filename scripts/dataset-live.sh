#!/usr/bin/env bash
# dataset-live proves the dataset's load, its reset, and its ingest against a real Mikoshi: it runs
# `dataset tree load`, a second `tree load` that creates nothing, `tree reset`, and a last
# `tree load` that creates every declared context, item, and reference again, asserting each
# step's summary counts. It then reads back through Mikoshi's contexts and items APIs what the last
# load left: each declared context at its path with its declared kind and filter, an item for each
# non-live file and each record matching its type, name, and sha256, and each declared reference
# placing its item in its context. Last, it reads each of those items until its ingest ends: it
# passes when every one ends completed, and fails naming the item that ends in any other state, or
# each item whose ingest has not ended when the timeout passes. It prints each step's output and
# exits non-zero at the first mismatch. The reset deletes every item matching a file or record of
# the definition, at least the ones the loads left and any live file's or duplicate besides, and
# the definition's top-level contexts with their subtrees, and leaves every other item and context
# in Mikoshi as it is.
# Run it through `mise run dataset:live`; `mise run check` never runs it.
#
# Prerequisites, none of which it starts:
# - the root's compose stack with Bunrei and Mikoshi, through `mise run stack:mikoshi`;
# - MIKOSHI_URL naming that Mikoshi, http://localhost:5000 unless set;
# - every non-live file in the cache, through `dataset source fetch`;
# - curl, jq, and git on PATH, and Go unless DATASET_UPLOAD names an uploader.
#
# INGEST_TIMEOUT sets the seconds it waits, after the read-back, for every ingest to end, 3600
# unless set, and INGEST_POLL the seconds between rounds of item reads, 5 unless set.
#
# usage: scripts/dataset-live.sh [definition], dataset/dataset.json unless given
# See context/stack.md
set -euo pipefail

root=$(cd "$(dirname "$(readlink -f -- "${BASH_SOURCE[0]}")")/.." && pwd)
# shellcheck source=lib/dataset.sh
source "$root/lib/dataset.sh"

definition=${1:-$root/dataset/dataset.json}
url=${MIKOSHI_URL:-http://localhost:5000}
timeout=${INGEST_TIMEOUT:-3600}
poll=${INGEST_POLL:-5}

fail() {
  echo "dataset-live: $1" >&2
  exit 1
}

step() {
  local want=$1 output status=0
  shift
  echo "== dataset $*"
  output=$("$root/bin/dataset" "$@" "$definition") || status=$?
  printf '%s\n' "$output"
  ((status == 0)) || fail "dataset $* exited $status"
  [[ ${output##*$'\n'} == "$definition: $want" ]] ||
    fail "dataset $* summary is [${output##*$'\n'}], want [$definition: $want]"
}

if ! reason=$(mikoshi_call GET "/api/contexts/$(mikoshi_root)"); then
  fail "Mikoshi does not answer at $url: $reason"
fi
"$root/bin/dataset" tree check "$definition" >/dev/null || fail "$definition is not valid"

total=$(dataset_tree_jq '[load_rows] | length' "$definition")
tops=$(dataset_tree_jq '.contexts | length' "$definition")
items=$(dataset_tree_jq '[list("files")[] | select(.live != true)] + list("records") | length' \
  "$definition")
refs=$(dataset_tree_jq '[load_references] | length' "$definition")

began=$SECONDS
echo "== dataset tree load"
first=$("$root/bin/dataset" tree load "$definition") || fail "dataset tree load exited $?"
printf '%s\n' "$first"
summary=${first##*$'\n'}
pattern='^.*: contexts ([0-9]+) created, ([0-9]+) exists, 0 differ, 0 skipped; items ([0-9]+)'
pattern+=' created, ([0-9]+) exists; references ([0-9]+) created, ([0-9]+) exists, 0 skipped$'
if ! [[ $summary =~ $pattern ]] || ((BASH_REMATCH[1] + BASH_REMATCH[2] != total)) ||
  ((BASH_REMATCH[3] + BASH_REMATCH[4] != items)) || ((BASH_REMATCH[5] + BASH_REMATCH[6] != refs)); then
  fail "dataset tree load summary is [$summary], want $total contexts, $items items, and $refs references created or existing, none differing or skipped"
fi

step "contexts 0 created, $total exists, 0 differ, 0 skipped; items 0 created, $items exists; references 0 created, $refs exists, 0 skipped" tree load
echo "== dataset tree reset"
reset=$("$root/bin/dataset" tree reset "$definition") || fail "dataset tree reset exited $?"
printf '%s\n' "$reset"
summary=${reset##*$'\n'}
pattern="^.*: items ([0-9]+) deleted; contexts $tops deleted, 0 absent\$"
if ! [[ $summary =~ $pattern ]] || ((BASH_REMATCH[1] < items)); then
  fail "dataset tree reset summary is [$summary], want at least $items items and $tops contexts deleted, none absent"
fi
step "contexts $total created, 0 exists, 0 differ, 0 skipped; items $items created, 0 exists; references $refs created, 0 exists, 0 skipped" tree load

echo "== the tree through the API"
declare -A ids=([/]=$(mikoshi_root)) children=()
rows=$(dataset_tree_jq load_rows "$definition")
while IFS=$'\x1f' read -r context parent cname kind filter <&3; do
  [[ -n $context ]] || continue
  parent_id=${ids[/$parent]}
  if [[ -z ${children[$parent_id]:-} ]]; then
    children[$parent_id]=$(mikoshi_children "$parent_id") ||
      fail "context $context: ${children[$parent_id]}"
  fi
  found=$(jq -c --arg name "$cname" 'first(.[] | select(.name == $name)) // empty' \
    <<<"${children[$parent_id]}")
  [[ -n $found ]] || fail "context $context: absent after the load"
  # shellcheck disable=SC2016 # The $ names are jq's variables, not the shell's.
  reason=$(dataset_tree_jq 'context_difference($kind; $filter)' --arg kind "$kind" \
    --argjson filter "$filter" <<<"$found")
  [[ -z $reason ]] || fail "context $context: $reason"
  ids[/$context]=$(jq -r .id <<<"$found")
  echo "context $context: $kind, as declared"
done 3<<<"$rows"


echo "== the items and references through the API"
listed=$(mikoshi_items) || fail "$listed"
pins=$(dataset_source_pins "$definition") || fail "the files' sha256s can't be read"
identities=()
while IFS=$'\x1f' read -r id fname sha; do
  [[ -n $id ]] || continue
  identities+=("file"$'\x1f'"$id"$'\x1f'"$fname"$'\x1f'"$sha")
done <<<"$pins"
while IFS= read -r id; do
  [[ -n $id ]] || continue
  sha=$(sha256sum "$(dirname "$definition")/records/$id.json" | cut -d' ' -f1)
  identities+=("record"$'\x1f'"$id"$'\x1f'"$id.json"$'\x1f'"$sha")
done < <(dataset_tree_jq 'list("records")[] | .id' "$definition")
declare -A item_ids=() item_contexts=() states=()
order=()
for identity in "${identities[@]}"; do
  IFS=$'\x1f' read -r type id fname sha <<<"$identity"
  # shellcheck disable=SC2016 # The $ names are jq's variables, not the shell's.
  found=$(jq -r --arg type "$type" --arg name "$fname" --arg sha "$sha" 'first(.[]
    | select(.type == $type and .name == $name and .sha256 == $sha))
    | [.id, .ingest, (.contexts // [] | join(" "))] | join("\u001f")' <<<"$listed")
  [[ -n $found ]] || fail "$type $id: no item named $fname with sha256 $sha after the load"
  IFS=$'\x1f' read -r item_id state placed <<<"$found"
  item_ids[$type/$id]=$item_id
  item_contexts[$type/$id]=$placed
  states[$type/$id]=$state
  order+=("$type/$id")
  echo "$type $id: item $item_id, ingest $state"
done
while IFS=$'\x1f' read -r type id context; do
  [[ -n $type ]] || continue
  [[ " ${item_contexts[$type/$id]} " == *" ${ids[/$context]} "* ]] ||
    fail "reference $type $id in $context: absent after the load"
done < <(dataset_tree_jq load_references "$definition")
echo "items: ${#order[@]} as declared; references: $refs in place"

echo "== ingest"
deadline=$((SECONDS + timeout))
waiting=("${order[@]}")
while ((${#waiting[@]})); do
  left=()
  for key in "${waiting[@]}"; do
    item_id=${item_ids[$key]}
    answer=$(mikoshi_call GET "/api/items/$item_id") || fail "${key/\// } (item $item_id): $answer"
    state=$(jq -r .ingest <<<"$answer")
    [[ $state == "${states[$key]}" ]] || echo "${key/\// } (item $item_id): ingest $state"
    states[$key]=$state
    case $state in
      completed) ;;
      pending | running) left+=("$key") ;;
      *) fail "${key/\// } (item $item_id): ingest ended $state" ;;
    esac
  done
  waiting=("${left[@]}")
  ((${#waiting[@]})) || break
  if ((SECONDS >= deadline)); then
    for key in "${waiting[@]}"; do
      echo "dataset-live: ${key/\// } (item ${item_ids[$key]}): ingest still ${states[$key]} after ${timeout}s" >&2
    done
    exit 1
  fi
  sleep "$poll"
done
echo "every item's ingest completed, $((SECONDS - began))s after the first load began"

echo "dataset-live: passed, $total contexts, ${#order[@]} items, and $refs references against $url"
