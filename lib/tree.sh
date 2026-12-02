#!/usr/bin/env bash
# The dataset definition's check, its load, and its reset, sourced by lib/dataset.sh: lib/tree.jq
# validates the definition and documents its format, this library adds the record bodies beside
# it, which jq can't see, loads the declared contexts, the files and records as items, and their
# references into Mikoshi through lib/mikoshi.sh and cmd/dataset-upload, and deletes the items
# that match the files and records and the declared contexts.

# Runs jq with the program given, which may call lib/tree.jq's definitions, and the remaining
# arguments, printing raw strings.
dataset_tree_jq() {
  jq -r -L "$(dirname "${BASH_SOURCE[0]}")" "include \"tree\"; $1" "${@:2}"
}

# Validates the definition at the path given, named in its output as the second argument, or as
# the path when there is none: prints each refusal to stderr as
# "dataset: <name>: <entry>: <message>", every one at once, and fails if it has any; otherwise
# prints "<name>: valid, <counts>". Writes nothing.
dataset_tree_check() {
  local path=$1 name=${2:-$1} dir id body output
  local -a refusals=()
  if [[ ! -f $path ]]; then
    echo "dataset: $name: no such file; give the path of a dataset definition" >&2
    return 1
  fi
  if ! output=$(jq empty "$path" 2>&1); then
    echo "dataset: $name: not valid JSON; fix it: ${output#jq: error }" >&2
    return 1
  fi
  output=$(dataset_tree_jq 'tree_errors | "\(.entry): \(.message)"' "$path") || return
  [[ -n $output ]] && mapfile -t refusals <<<"$output"
  dir=$(dirname "$path")
  output=$(dataset_tree_jq 'record_ids[]' "$path") || return
  while IFS= read -r id; do
    [[ -n $id ]] || continue
    body=records/$id.json
    if [[ ! -f $dir/$body ]]; then
      refusals+=("record $id: no body at $body beside the definition; write it")
    elif ! jq empty "$dir/$body" 2>/dev/null; then
      refusals+=("record $id: $body is not valid JSON; fix it")
    fi
  done <<<"$output"
  if ((${#refusals[@]})); then
    for output in "${refusals[@]}"; do
      echo "dataset: $name: $output" >&2
    done
    return 1
  fi
  echo "$name: valid, $(dataset_tree_jq tree_summary "$path")"
}

# Sets dataset_tree_upload to the command that uploads one file as a file item, taking
# cmd/dataset-upload's flags: the command DATASET_UPLOAD names, when set, or else
# cmd/dataset-upload built with the Go on PATH into a scratch directory removed on exit. Prints why
# it can't build it to stderr, as "dataset: <name>: <reason>" with the definition's name given, and
# fails.
dataset_tree_uploader() {
  local output
  if [[ -n ${DATASET_UPLOAD:-} ]]; then
    dataset_tree_upload=$DATASET_UPLOAD
    return 0
  fi
  if ! command -v go >/dev/null; then
    echo "dataset: $1: loading a file needs Go to build cmd/dataset-upload; run the load through mise, or set DATASET_UPLOAD to an uploader" >&2
    return 1
  fi
  dataset_tree_scratch=$(mktemp -d)
  trap 'rm -rf -- "$dataset_tree_scratch"' EXIT
  dataset_tree_upload=$dataset_tree_scratch/dataset-upload
  if ! output=$(go build -C "$(dirname "${BASH_SOURCE[0]}")/.." -o "$dataset_tree_upload" \
    ./cmd/dataset-upload 2>&1); then
    echo "dataset: $1: building cmd/dataset-upload failed: $output" >&2
    return 1
  fi
}

# Loads the definition at the path given, named in its output as the second argument, or as the
# path when there is none, into Mikoshi, after validating it as dataset_tree_check does: its
# context tree, then each non-live file as a file item, each record as a record item, and each
# declared reference. First checks that every non-live file is in the cache, as
# dataset_source_cached does, and refuses before any call to Mikoshi when one isn't. Never loads a
# live file, nor creates a context a live step creates.
#
# Walks the declared contexts top-down, matching each by name among every child of its parent:
# creates a missing one, printing "context <path>: created", and leaves an existing one as it is,
# printing "context <path>: exists". An existing context whose kind or filter, compared as
# conditions, differs from its declaration is reported to stderr as
# "dataset: <name>: context <path>: <difference>", and the contexts under it are not loaded.
#
# Matches each item by type, name, and sha256 among every item Mikoshi holds, read once before the
# contexts: a file by its name and pinned sha256, a record by the name <id>.json and the sha256 of
# its body. Leaves a match as it is, printing "file <id>: exists" or "record <id>: exists";
# otherwise uploads the file from the cache, through dataset_tree_uploader's command, or posts the
# record's body byte for byte, printing "file <id>: created" or "record <id>: created". Then places
# each item in each context its entry lists: leaves a reference already in place as it is,
# printing "reference <file|record> <id> in <path>: exists", and places a missing one, printing
# "reference <file|record> <id> in <path>: created". A reference into a context the load didn't
# load is reported to stderr as "dataset: <name>: reference <file|record> <id> in <path>: not
# placed, since the context was not loaded", and not placed.
#
# Then prints "<name>: contexts <n> created, <n> exists, <n> differ, <n> skipped; items <n>
# created, <n> exists; references <n> created, <n> exists, <n> skipped", and fails when any
# context differs. Never edits, renames, moves, or deletes a context or an item; refuses when
# Mikoshi is unreachable, and stops at the first call Mikoshi or the uploader refuses.
dataset_tree_load() {
  local path=$1 name=${2:-$1} rows files records refs root reason context parent cname kind filter
  local parent_id found items type id fname sha file key item_id placed url
  local created=0 exists=0 differ=0 skipped=0 items_created=0 items_exist=0
  local refs_created=0 refs_exist=0 refs_skipped=0
  local -A ids=() children=() blocked=() known=() item_ids=() item_contexts=()
  dataset_tree_check "$path" "$name" >/dev/null || return
  rows=$(dataset_tree_jq load_rows "$path") || return
  records=$(dataset_tree_jq 'list("records")[] | .id' "$path") || return
  refs=$(dataset_tree_jq load_references "$path") || return
  files=$(dataset_source_cached "$path" "$name") || return
  root=$(mikoshi_root)
  url=${MIKOSHI_URL:-http://localhost:5000}
  if ! reason=$(mikoshi_call GET "/api/contexts/$root"); then
    echo "dataset: $name: $reason" >&2
    return 1
  fi
  if ! items=$(mikoshi_items); then
    echo "dataset: $name: $items" >&2
    return 1
  fi
  items=$(jq -r '.[] | [.type, .name, .sha256, .id, (.contexts // [] | join(" "))]
    | join("\u001f")' <<<"$items") || return
  while IFS=$'\x1f' read -r type fname sha id placed; do
    [[ -n $type ]] || continue
    key=$type$'\x1f'$fname$'\x1f'$sha
    [[ -n ${known[$key]:-} ]] && continue
    known[$key]=$id
    item_contexts[$id]=$placed
  done <<<"$items"
  while IFS=$'\x1f' read -r id fname sha file; do
    [[ -n $id ]] || continue
    if [[ -z ${known[file$'\x1f'$fname$'\x1f'$sha]:-} ]]; then
      dataset_tree_uploader "$name" || return
      break
    fi
  done <<<"$files"
  ids[/]=$root

  while IFS=$'\x1f' read -r context parent cname kind filter <&3; do
    [[ -n $context ]] || continue
    if [[ -n ${blocked[/$parent]:-} ]]; then
      echo "dataset: $name: context $context: not loaded, since $parent differs" >&2
      blocked[/$context]=1
      skipped=$((skipped + 1))
      continue
    fi
    parent_id=${ids[/$parent]}
    if [[ -z ${children[$parent_id]:-} ]]; then
      if ! found=$(mikoshi_children "$parent_id"); then
        echo "dataset: $name: context $context: $found" >&2
        return 1
      fi
      children[$parent_id]=$found
    fi
    found=$(jq -c --arg name "$cname" 'first(.[] | select(.name == $name)) // empty' \
      <<<"${children[$parent_id]}") || return
    if [[ -z $found ]]; then
      if ! found=$(mikoshi_create "$parent_id" "$cname" "$kind" "$filter"); then
        echo "dataset: $name: context $context: $found" >&2
        return 1
      fi
      ids[/$context]=$(jq -r .id <<<"$found")
      children[${ids[/$context]}]='[]'
      echo "context $context: created"
      created=$((created + 1))
      continue
    fi
    # shellcheck disable=SC2016 # The $ names are jq's variables, not the shell's.
    reason=$(dataset_tree_jq 'context_difference($kind; $filter)' --arg kind "$kind" \
      --argjson filter "$filter" <<<"$found") || return
    if [[ -n $reason ]]; then
      echo "dataset: $name: context $context: $reason;" \
        "the load changes no context, so change it in Mikoshi or in the definition" >&2
      blocked[/$context]=1
      differ=$((differ + 1))
      continue
    fi
    ids[/$context]=$(jq -r .id <<<"$found")
    echo "context $context: exists"
    exists=$((exists + 1))
  done 3<<<"$rows"

  while IFS=$'\x1f' read -r id fname sha file <&3; do
    [[ -n $id ]] || continue
    item_id=${known[file$'\x1f'$fname$'\x1f'$sha]:-}
    if [[ -n $item_id ]]; then
      echo "file $id: exists"
      items_exist=$((items_exist + 1))
    else
      if ! found=$("$dataset_tree_upload" -url "$url" -file "$file" -name "$fname" 2>&1); then
        echo "dataset: $name: file $id: $found" >&2
        return 1
      fi
      item_id=$(jq -r .id <<<"$found") || return
      item_contexts[$item_id]=$(jq -r '.contexts // [] | join(" ")' <<<"$found") || return
      echo "file $id: created"
      items_created=$((items_created + 1))
    fi
    item_ids[file/$id]=$item_id
  done 3<<<"$files"

  while IFS= read -r id <&3; do
    [[ -n $id ]] || continue
    file=$(dirname "$path")/records/$id.json
    sha=$(sha256sum "$file" | cut -d' ' -f1)
    item_id=${known[record$'\x1f'$id.json$'\x1f'$sha]:-}
    if [[ -n $item_id ]]; then
      echo "record $id: exists"
      items_exist=$((items_exist + 1))
    else
      if ! found=$(mikoshi_record "$id.json" "$file"); then
        echo "dataset: $name: record $id: $found" >&2
        return 1
      fi
      item_id=$(jq -r .id <<<"$found") || return
      item_contexts[$item_id]=$(jq -r '.contexts // [] | join(" ")' <<<"$found") || return
      echo "record $id: created"
      items_created=$((items_created + 1))
    fi
    item_ids[record/$id]=$item_id
  done 3<<<"$records"

  while IFS=$'\x1f' read -r type id context <&3; do
    [[ -n $type ]] || continue
    if [[ -n ${blocked[/$context]:-} ]]; then
      echo "dataset: $name: reference $type $id in $context: not placed," \
        "since the context was not loaded" >&2
      refs_skipped=$((refs_skipped + 1))
      continue
    fi
    item_id=${item_ids[$type/$id]}
    parent_id=${ids[/$context]}
    if [[ " ${item_contexts[$item_id]:-} " == *" $parent_id "* ]]; then
      echo "reference $type $id in $context: exists"
      refs_exist=$((refs_exist + 1))
      continue
    fi
    if ! reason=$(mikoshi_place "$parent_id" "$item_id"); then
      echo "dataset: $name: reference $type $id in $context: $reason" >&2
      return 1
    fi
    item_contexts[$item_id]+=" $parent_id"
    echo "reference $type $id in $context: created"
    refs_created=$((refs_created + 1))
  done 3<<<"$refs"

  echo "$name: contexts $created created, $exists exists, $differ differ, $skipped skipped;" \
    "items $items_created created, $items_exist exists;" \
    "references $refs_created created, $refs_exist exists, $refs_skipped skipped"
  ((differ == 0))
}

# Resets Mikoshi from the definition at the path given, named in its output as the second
# argument, or as the path when there is none, after validating it as dataset_tree_check does.
# First reads every file's sha256, the live files' included, as dataset_source_pins does, and
# refuses before any call to Mikoshi when one can't be read; never reads the cache.
#
# Deletes every item that matches a file or a record by type, name, and sha256 among every item
# Mikoshi holds: a file by its name and pinned sha256, a record by the name <id>.json and the
# sha256 of its body. Each match goes, duplicates included, with its references, in the
# definition's order, printing "file <id>: deleted (item <item id>)" or "record <id>: deleted (item
# <item id>)".
#
# Then deletes each top-level context the definition declares, with its whole subtree, matching it
# by name among every child of Mikoshi's root, printing "context <name>: deleted (<n>
# descendants)", or "context <name>: absent" when there is none. Then prints "<name>: items <n>
# deleted; contexts <n> deleted, <n> absent". Leaves every other item and context, and the root,
# as it is; refuses when Mikoshi is unreachable, and stops at the first call Mikoshi refuses.
dataset_tree_reset() {
  local path=$1 name=${2:-$1} names pins records root reason children items top found count
  local id fname sha file type item_id key
  local deleted=0 absent=0 items_deleted=0
  local -a identities=()
  local -A matches=()
  dataset_tree_check "$path" "$name" >/dev/null || return
  names=$(dataset_tree_jq '.contexts[].name' "$path") || return
  pins=$(dataset_source_pins "$path" "$name" live) || return
  records=$(dataset_tree_jq 'list("records")[] | .id' "$path") || return
  root=$(mikoshi_root)
  if ! reason=$(mikoshi_call GET "/api/contexts/$root"); then
    echo "dataset: $name: $reason" >&2
    return 1
  fi
  if ! items=$(mikoshi_items); then
    echo "dataset: $name: $items" >&2
    return 1
  fi
  items=$(jq -r '.[] | [.type, .name, .sha256, .id] | join("\u001f")' <<<"$items") || return
  while IFS=$'\x1f' read -r type fname sha id; do
    [[ -n $type ]] || continue
    matches[$type$'\x1f'$fname$'\x1f'$sha]+=" $id"
  done <<<"$items"
  while IFS=$'\x1f' read -r id fname sha; do
    [[ -n $id ]] || continue
    identities+=("file"$'\x1f'"$id"$'\x1f'"$fname"$'\x1f'"$sha")
  done <<<"$pins"
  while IFS= read -r id; do
    [[ -n $id ]] || continue
    sha=$(sha256sum "$(dirname "$path")/records/$id.json" | cut -d' ' -f1)
    identities+=("record"$'\x1f'"$id"$'\x1f'"$id.json"$'\x1f'"$sha")
  done <<<"$records"

  for file in "${identities[@]}"; do
    IFS=$'\x1f' read -r type id fname sha <<<"$file"
    key=$type$'\x1f'$fname$'\x1f'$sha
    found=${matches[$key]:-}
    unset 'matches[$key]'
    for item_id in $found; do
      if ! reason=$(mikoshi_delete_item "$item_id"); then
        echo "dataset: $name: $type $id: $reason" >&2
        return 1
      fi
      echo "$type $id: deleted (item $item_id)"
      items_deleted=$((items_deleted + 1))
    done
  done

  if ! children=$(mikoshi_children "$root"); then
    echo "dataset: $name: $children" >&2
    return 1
  fi
  while IFS= read -r top <&3; do
    [[ -n $top ]] || continue
    found=$(jq -r --arg name "$top" 'first(.[] | select(.name == $name) | .id) // empty' \
      <<<"$children") || return
    if [[ -z $found ]]; then
      echo "context $top: absent"
      absent=$((absent + 1))
      continue
    fi
    if ! count=$(mikoshi_delete "$found"); then
      echo "dataset: $name: context $top: $count" >&2
      return 1
    fi
    echo "context $top: deleted ($count descendants)"
    deleted=$((deleted + 1))
  done 3<<<"$names"

  echo "$name: items $items_deleted deleted; contexts $deleted deleted, $absent absent"
}
