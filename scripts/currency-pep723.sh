#!/usr/bin/env bash
# currency-pep723 reports, or upgrades, each package pin of the PEP 723 scripts that PEP723_SCRIPTS
# names and that trails its latest release, the pins scripts/currency.sh doesn't scan. A pin is a
# script's `"<package>==<version>"` dependency, its latest read through `uv tree --outdated` against
# the script's `uv lock --script` lock. Both modes run the same scans. report prints one line for
# each trailing pin, a pin the HOLDS list names as held with its reason, and exits 1 when any it
# reports is not held; it reads the network and writes nothing. upgrade moves every trailing pin but
# a held one, printing one line for each, then locks each script again and checks its lock. A hold's
# item and pin are matched literally. A scan command that fails fails currency.
# Run it through `mise run currency` or `mise run upgrade`.
#
# usage: scripts/currency-pep723.sh <report|upgrade>
# See architecture/principles/rolling-currency.md
set -euo pipefail
cd "$MISE_PROJECT_ROOT"

if [ $# -ne 1 ] || { [ "$1" != report ] && [ "$1" != upgrade ]; }; then
	echo "usage: scripts/currency-pep723.sh <report|upgrade>" >&2
	exit 2
fi
action=$1

held() {
	local key="$1 $2: " line
	while IFS= read -r line; do
		if [[ $line == "$key"* ]]; then
			echo "${line#"$key"}"
			return
		fi
	done <<<"${HOLDS:-}"
}

outdated_script_packages() {
	uv tree -q --script "$1" --outdated --depth 0 --locked |
		sed -n 's/^\([^ ]*\) v\([^ ]*\) (latest: v\([^)]*\))$/\1 \2 \3/p'
}

stale=0
trailing() {
	local reason
	reason=$(held "$2" "$3")
	if [ -n "$reason" ]; then
		echo "$1: $2 $3 -> $4 held: $reason"
	else
		echo "$1: $2 $3 -> $4"
		stale=1
	fi
}

report() {
	local script scanned name pinned latest
	for script in ${PEP723_SCRIPTS:-}; do
		scanned=$(outdated_script_packages "$script") || return
		while read -r name pinned latest; do
			if [ -n "$name" ]; then trailing "$script" "$name" "$pinned" "$latest"; fi
		done <<<"$scanned"
	done
}

upgrade() {
	local script scanned name pinned latest
	for script in ${PEP723_SCRIPTS:-}; do
		scanned=$(outdated_script_packages "$script") || return
		while read -r name pinned latest; do
			if [ -z "$name" ] || [ -n "$(held "$name" "$pinned")" ]; then
				continue
			fi
			echo "upgrade: $script: $name $pinned -> $latest"
			sed -i "1,/^# \/\/\/\$/s/\"$name==$pinned\"/\"$name==$latest\"/" "$script"
		done <<<"$scanned"
		uv lock -q --script "$script"
		uv lock -q --script "$script" --check
	done
}

if [ "$action" = report ]; then
	report
	exit "$stale"
fi
upgrade
