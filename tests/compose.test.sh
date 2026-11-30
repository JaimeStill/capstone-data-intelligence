#!/usr/bin/env bash
# Tests for the compose stack's configuration: docker compose config resolves the stack without
# the bunrei profile and without AI_GATEWAY_TOKEN, and under the profile resolves the bunrei
# service built from capstone-bunrei at a pinned commit, published on loopback, healthy only while
# its /readyz answers 200, starting once each service it names is healthy, with a work volume of
# its own, and with AI_GATEWAY_TOKEN passed through from the caller's environment only.
# shellcheck source=tests/lib.sh
source "$(dirname "$0")/lib.sh"

run_config() {
  local extra=$1
  shift
  # shellcheck disable=SC2086 # extra is a list of env assignments, split on purpose.
  run env -u AI_GATEWAY_TOKEN -u BUNREI_PORT $extra docker compose \
    --project-directory "$repo" -f "$repo/compose.yml" "$@"
}

bunrei_service() {
  run_config "${1:-}" --profile bunrei config --format json
  stack=$out
  bunrei=$(jq -c '.services.bunrei' <<<"$stack")
}

needs_docker() {
  command -v docker >/dev/null && return 0
  skip "docker is not on PATH"
  return 1
}

serve_readyz() {
  rm -f "$tmp/port"
  python3 -c '
import http.server, sys
code = int(sys.argv[1])
class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(code if self.path == "/readyz" else 404)
        self.end_headers()
    def log_message(self, *args):
        pass
server = http.server.HTTPServer(("127.0.0.1", 0), Handler)
print(server.server_address[1], flush=True)
server.serve_forever()
' "$1" >"$tmp/port" &
  server=$!
  local tries
  for ((tries = 0; tries < 50; tries++)); do
    [[ -s $tmp/port ]] && break
    sleep 0.1
  done
  port=$(<"$tmp/port")
}

test_the_stack_resolves_without_a_key() {
  needs_docker || return 0
  run_config "" config -q
  assert_equal status "$status" 0
  assert_equal stderr "$err" ""
}

test_bunrei_is_only_under_its_profile() {
  needs_docker || return 0
  run_config "" config --services
  assert_equal status "$status" 0
  [[ $'\n'$out$'\n' != *$'\nbunrei\n'* ]] || fail "bunrei resolves without its profile"
  run_config "" --profile bunrei config --services
  assert_contains services "$out" bunrei
}

test_bunrei_builds_from_capstone_bunrei_at_a_pinned_commit() {
  needs_docker || return 0
  bunrei_service
  [[ $(jq -r '.build.context' <<<"$bunrei") =~ ^https://github\.com/JaimeStill/capstone-bunrei\.git#[0-9a-f]{40}$ ]] ||
    fail "the build context is not capstone-bunrei's repository at a commit: $(jq -r '.build.context' <<<"$bunrei")"
}

test_bunrei_publishes_its_api_on_loopback() {
  needs_docker || return 0
  bunrei_service
  assert_equal ports "$(jq -c '[.ports[] | {host_ip, published, target}]' <<<"$bunrei")" \
    '[{"host_ip":"127.0.0.1","published":"8081","target":8080}]'
  bunrei_service BUNREI_PORT=9181
  assert_equal "overridden port" "$(jq -r '.ports[0].published' <<<"$bunrei")" 9181
}

test_bunrei_is_healthy_only_while_readyz_answers_200() {
  needs_docker || return 0
  command -v python3 >/dev/null || {
    skip "python3 is not on PATH"
    return 0
  }
  bunrei_service
  assert_equal "test head" "$(jq -c '.healthcheck.test[0:3]' <<<"$bunrei")" '["CMD","bash","-c"]'
  local probe target code want
  probe=$(jq -r '.healthcheck.test[3]' <<<"$bunrei")
  target=/dev/tcp/127.0.0.1/$(jq -r '.ports[0].target' <<<"$bunrei")
  assert_contains "probed address" "$probe" "$target"
  for code in 200 503; do
    serve_readyz "$code"
    run timeout 5 bash -c "${probe//"$target"//dev/tcp/127.0.0.1/$port}"
    kill "$server"
    wait "$server" 2>/dev/null
    want=1
    [[ $code == 200 ]] && want=0
    assert_equal "probe status on $code" "$status" "$want"
    assert_equal "probe stderr on $code" "$err" ""
  done
}

test_bunrei_reaches_each_service_it_names_once_it_is_healthy() {
  needs_docker || return 0
  bunrei_service
  local variable address host port hosts=()
  for variable in BUNREI_DATABASE_HOST BUNREI_STORAGE_ENDPOINT BUNREI_NATS_URL BUNREI_NATS_QUEUE_URL; do
    address=$(jq -r --arg v "$variable" '.environment[$v]' <<<"$bunrei")
    address=${address#*://}
    host=${address%%:*}
    port=${address#"$host"}
    port=${port#:}
    jq -e --arg h "$host" '.services | has($h)' <<<"$stack" >/dev/null ||
      fail "$variable names $host, which is not a service of the stack"
    if [[ -n $port ]]; then
      jq -e --arg h "$host" --argjson p "$port" 'any(.services[$h].ports[]?; .target == $p)' \
        <<<"$stack" >/dev/null || fail "$variable names port $port, which $host does not listen on"
    fi
    hosts+=("$host")
  done
  assert_equal depends_on \
    "$(jq -c '.depends_on | to_entries | map({(.key): .value.condition}) | add' <<<"$bunrei")" \
    "$(printf '%s\n' "${hosts[@]}" | sort -u | jq -R '{(.): "service_healthy"}' | jq -sc add)"
}

test_bunrei_keeps_its_work_directory_on_a_volume_of_its_own() {
  needs_docker || return 0
  bunrei_service
  local source
  source=$(jq -r '.volumes[] | select(.target == "/var/lib/bunrei/work" and .type == "volume") | .source' <<<"$bunrei")
  [[ -n $source ]] || fail "bunrei keeps /var/lib/bunrei/work on no volume"
  assert_equal "services mounting $source" \
    "$(jq -c --arg s "$source" '[.services | to_entries[] | select(any(.value.volumes[]?; .source == $s)) | .key]' <<<"$stack")" \
    '["bunrei"]'
}

test_bunrei_takes_the_key_only_from_the_callers_environment() {
  needs_docker || return 0
  bunrei_service
  assert_equal "unset key" "$(jq -c '.environment | to_entries | map(select(.key == "AI_GATEWAY_TOKEN"))' <<<"$bunrei")" \
    '[{"key":"AI_GATEWAY_TOKEN","value":null}]'
  bunrei_service AI_GATEWAY_TOKEN=fixture-key
  assert_equal "passed key" "$(jq -r '.environment.AI_GATEWAY_TOKEN' <<<"$bunrei")" fixture-key
}

run_tests
