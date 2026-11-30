#!/usr/bin/env bash
# Tests for the compose stack's configuration: docker compose config resolves the stack without
# the bunrei profile and without AI_GATEWAY_TOKEN, and under the profile resolves the bunrei
# service built from its pinned commit, published on loopback, health-checked on /readyz, with
# its own work volume and AI_GATEWAY_TOKEN passed through from the caller's environment only.
# shellcheck source=tests/lib.sh
source "$(dirname "$0")/lib.sh"

pin=https://github.com/JaimeStill/capstone-bunrei.git#5b7a01c9c941dae4508aef9c88d3e9db9a02c0a9

# Runs docker compose config at the root with the arguments given, without AI_GATEWAY_TOKEN or
# BUNREI_PORT unless the caller sets them in extra (an env assignment list), as run does.
run_config() {
  local extra=$1
  shift
  # shellcheck disable=SC2086 # extra is a list of env assignments, split on purpose.
  run env -u AI_GATEWAY_TOKEN -u BUNREI_PORT $extra docker compose \
    --project-directory "$repo" -f "$repo/compose.yml" "$@"
}

# Runs docker compose config under the bunrei profile and prints its bunrei service as JSON.
bunrei_service() {
  run_config "${1:-}" --profile bunrei config --format json
  bunrei=$(jq -c '.services.bunrei' <<<"$out")
}

needs_docker() {
  command -v docker >/dev/null && return 0
  skip "docker is not on PATH"
  return 1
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

test_bunrei_builds_from_its_pinned_commit() {
  needs_docker || return 0
  bunrei_service
  assert_equal context "$(jq -r '.build.context' <<<"$bunrei")" "$pin"
  assert_equal dockerfile "$(jq -r '.build.dockerfile' <<<"$bunrei")" Dockerfile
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
  bunrei_service
  assert_equal "test head" "$(jq -c '.healthcheck.test[0:3]' <<<"$bunrei")" '["CMD","bash","-c"]'
  local probe
  probe=$(jq -r '.healthcheck.test[3]' <<<"$bunrei")
  assert_contains probe "$probe" "/dev/tcp/127.0.0.1/8080"
  assert_contains probe "$probe" "GET /readyz "
  assert_contains probe "$probe" "grep -q ' 200 '"
}

test_bunrei_starts_after_its_dependencies_are_healthy() {
  needs_docker || return 0
  bunrei_service
  assert_equal depends_on \
    "$(jq -c '.depends_on | to_entries | map({(.key): .value.condition}) | add' <<<"$bunrei")" \
    '{"nats":"service_healthy","postgres-bunrei":"service_healthy","seaweedfs":"service_healthy"}'
}

test_bunrei_keeps_its_work_directory_on_its_own_volume() {
  needs_docker || return 0
  bunrei_service
  assert_equal volumes "$(jq -c '[.volumes[] | {type, source, target}]' <<<"$bunrei")" \
    '[{"type":"volume","source":"capstone-data-intelligence-bunrei-work","target":"/var/lib/bunrei/work"}]'
}

test_bunrei_reaches_the_stack_by_service_name() {
  needs_docker || return 0
  bunrei_service
  assert_equal environment "$(jq -c -S '.environment | del(.AI_GATEWAY_TOKEN)' <<<"$bunrei")" \
    "$(jq -c -S . <<<'{
      "BUNREI_DATABASE_HOST": "postgres-bunrei",
      "BUNREI_DATABASE_PASSWORD": "app",
      "BUNREI_STORAGE_ENDPOINT": "http://seaweedfs:8333",
      "BUNREI_STORAGE_ACCOUNT": "admin",
      "BUNREI_STORAGE_KEY": "secret",
      "BUNREI_NATS_URL": "nats://nats:4222",
      "BUNREI_NATS_QUEUE_URL": "nats://nats:4222"
    }')"
}

test_bunrei_takes_the_key_only_from_the_callers_environment() {
  needs_docker || return 0
  bunrei_service
  assert_equal "unset key" "$(jq -c '.environment | to_entries | map(select(.key == "AI_GATEWAY_TOKEN"))' <<<"$bunrei")" \
    '[{"key":"AI_GATEWAY_TOKEN","value":null}]'
  bunrei_service AI_GATEWAY_TOKEN=fixture-key
  assert_equal "passed key" "$(jq -r '.environment.AI_GATEWAY_TOKEN' <<<"$bunrei")" fixture-key
  grep -rn AI_GATEWAY_TOKEN "$repo/compose.yml" "$repo/compose" | grep -v ':      - AI_GATEWAY_TOKEN$' \
    && fail "AI_GATEWAY_TOKEN appears in the compose files other than as a pass-through"
}

run_tests
