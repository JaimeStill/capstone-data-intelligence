#!/usr/bin/env bash
# Tests for the compose stack's configuration: docker compose config resolves the stack without
# the bunrei profile and without AI_GATEWAY_TOKEN, with one PostgreSQL server on loopback, and
# under the profile resolves the bunrei service built from compose/bunrei, whose Dockerfile pins
# capstone-bunrei's published image at an exact version, connecting to the database and role the
# server's init script creates for it, published on loopback, healthy only while its /readyz
# answers 200, starting once each service it names is healthy, with a work volume of its own, and
# with AI_GATEWAY_TOKEN passed through from the caller's environment only. Under the bunrei and
# mikoshi profiles it resolves the mikoshi service built from compose/mikoshi, whose Dockerfile pins
# capstone-mikoshi's published image at an exact version and names the stack's services and
# Bunrei's /api root, connecting to the database and role the init script creates for it,
# published on loopback, healthy only while its /readyz answers 200, starting once Bunrei and each
# service it names is healthy, with no mount and no MIKOSHI_ENV, and with MIKOSHI_GATEWAY_TOKEN,
# never AI_GATEWAY_TOKEN, as its embedding and agent tokens from the caller's environment only, but
# for either token the caller sets itself.
# shellcheck source=tests/lib.sh
source "$(dirname "$0")/lib.sh"

run_config() {
  local extra=$1
  shift
  # shellcheck disable=SC2086 # extra is a list of env assignments, split on purpose.
  run env -u AI_GATEWAY_TOKEN -u MIKOSHI_GATEWAY_TOKEN -u MIKOSHI_EMBEDDING_TOKEN \
    -u MIKOSHI_AGENT_TOKEN -u BUNREI_PORT -u MIKOSHI_PORT -u POSTGRES_PORT $extra docker compose \
    --project-directory "$repo" -f "$repo/compose.yml" "$@"
}

bunrei_service() {
  run_config "${1:-}" --profile bunrei config --format json
  stack=$out
  bunrei=$(jq -c '.services.bunrei' <<<"$stack")
}

mikoshi_service() {
  run_config "${1:-}" --profile bunrei --profile mikoshi config --format json
  stack=$out
  mikoshi=$(jq -c '.services.mikoshi' <<<"$stack")
}

dockerfile() {
  sed -e ':a' -e '/\\$/{N;s/\\\n *//;ba}' "$repo/compose/$1/Dockerfile"
}

dockerfile_env() {
  dockerfile "$1" | sed -n 's/^ENV  *//p' | tr ' ' '\n' | sed -n "s|^$2=||p"
}

bunrei_dockerfile() {
  dockerfile bunrei
}

bunrei_env() {
  dockerfile_env bunrei "$1"
}

mikoshi_env() {
  dockerfile_env mikoshi "$1"
}

assert_readiness_probe() {
  local healthcheck probe target code want
  assert_equal "compose healthcheck" "$(jq -c '.healthcheck' <<<"$2")" null
  healthcheck=$(dockerfile "$1" | sed -n 's/^HEALTHCHECK .* CMD  *//p')
  assert_equal "timings" "$(dockerfile "$1" | sed -n 's/^HEALTHCHECK \(.*\) CMD .*/\1/p')" \
    "--start-period=30s --start-interval=1s --interval=5s --timeout=3s --retries=5"
  assert_equal "test head" "$(jq -c '.[0:2]' <<<"$healthcheck")" '["bash","-c"]'
  probe=$(jq -r '.[2]' <<<"$healthcheck")
  target=/dev/tcp/127.0.0.1/$(jq -r '.ports[0].target' <<<"$2")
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

services_addressed() {
  local reader=$1 variable address host port
  shift
  for variable in "$@"; do
    address=$("$reader" "$variable")
    address=${address#*://}
    address=${address%%/*}
    host=${address%%:*}
    port=${address#"$host"}
    port=${port#:}
    jq -e --arg h "$host" '.services | has($h)' <<<"$stack" >/dev/null ||
      fail "$variable names $host, which is not a service of the stack"
    if [[ -n $port ]]; then
      jq -e --arg h "$host" --argjson p "$port" \
        '.services[$h] | any(.ports[]?; .target == $p) or any(.expose[]?; tostring == ($p | tostring))' \
        <<<"$stack" >/dev/null || fail "$variable names port $port, which $host does not listen on"
    fi
    echo "$host"
  done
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

test_postgres_is_one_server_on_loopback() {
  needs_docker || return 0
  bunrei_service
  assert_equal "services built from compose/postgres" \
    "$(jq -c --arg c "$repo/compose/postgres" '[.services | to_entries[] | select(.value.build.context? == $c) | .key]' <<<"$stack")" \
    '["postgres"]'
  assert_equal ports "$(jq -c '[.services.postgres.ports[] | {host_ip, published, target}]' <<<"$stack")" \
    '[{"host_ip":"127.0.0.1","published":"5439","target":5432}]'
  bunrei_service POSTGRES_PORT=9439
  assert_equal "overridden port" "$(jq -r '.services.postgres.ports[0].published' <<<"$stack")" 9439
}

test_bunrei_connects_to_its_own_database_on_the_shared_server() {
  local name user password
  name=$(bunrei_env BUNREI_DATABASE_NAME)
  user=$(bunrei_env BUNREI_DATABASE_USER)
  password=$(bunrei_env BUNREI_DATABASE_PASSWORD)
  assert_equal host "$(bunrei_env BUNREI_DATABASE_HOST)" postgres
  assert_equal database "$name" bunrei
  grep -qx "CREATE DATABASE $name OWNER $user;" "$repo/compose/postgres/databases.sql" ||
    fail "database $name is not created owned by $user"
  grep -Eqx "CREATE ROLE $user LOGIN( SUPERUSER)? PASSWORD '$password';" "$repo/compose/postgres/databases.sql" ||
    fail "role $user is not created with the password Bunrei presents"
}

test_bunrei_is_only_under_its_profile() {
  needs_docker || return 0
  run_config "" config --services
  assert_equal status "$status" 0
  [[ $'\n'$out$'\n' != *$'\nbunrei\n'* ]] || fail "bunrei resolves without its profile"
  run_config "" --profile bunrei config --services
  assert_contains services "$out" bunrei
}

test_bunrei_builds_from_the_published_image_at_an_exact_version() {
  needs_docker || return 0
  bunrei_service
  assert_equal "build context" "$(jq -r '.build.context' <<<"$bunrei")" "$repo/compose/bunrei"
  local from
  from=$(grep '^FROM ' "$repo/compose/bunrei/Dockerfile")
  [[ $from =~ ^FROM\ ghcr\.io/jaimestill/capstone-bunrei:[0-9]+\.[0-9]+\.[0-9]+$ ]] ||
    fail "the Dockerfile does not pin capstone-bunrei's published image at an exact version: $from"
}

test_bunrei_publishes_its_api_on_loopback() {
  needs_docker || return 0
  bunrei_service
  assert_equal ports "$(jq -c '[.ports[] | {host_ip, published, target}]' <<<"$bunrei")" \
    '[{"host_ip":"127.0.0.1","published":"3000","target":8080}]'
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
  assert_readiness_probe bunrei "$bunrei"
}

test_bunrei_reaches_each_service_it_names_once_it_is_healthy() {
  needs_docker || return 0
  bunrei_service
  local hosts
  hosts=$(services_addressed bunrei_env BUNREI_DATABASE_HOST BUNREI_STORAGE_ENDPOINT BUNREI_NATS_URL \
    BUNREI_NATS_QUEUE_URL)
  assert_equal depends_on \
    "$(jq -c '.depends_on | to_entries | map({(.key): .value.condition}) | add' <<<"$bunrei")" \
    "$(sort -u <<<"$hosts" | jq -R '{(.): "service_healthy"}' | jq -sc add)"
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

test_mikoshi_is_only_under_its_profile() {
  needs_docker || return 0
  local profile
  for profile in "" "--profile bunrei"; do
    # shellcheck disable=SC2086 # profile is empty or one flag and its value, split on purpose.
    run_config "" $profile config --services
    assert_equal "status with [$profile]" "$status" 0
    [[ $'\n'$out$'\n' != *$'\nmikoshi\n'* ]] || fail "mikoshi resolves with [$profile]"
  done
  mikoshi_service
  assert_equal profiles "$(jq -c '.profiles' <<<"$mikoshi")" '["mikoshi"]'
}

test_mikoshi_builds_from_the_published_image_at_an_exact_version() {
  needs_docker || return 0
  mikoshi_service
  assert_equal "build context" "$(jq -r '.build.context' <<<"$mikoshi")" "$repo/compose/mikoshi"
  local from
  from=$(grep '^FROM ' "$repo/compose/mikoshi/Dockerfile")
  [[ $from =~ ^FROM\ ghcr\.io/jaimestill/capstone-mikoshi:[0-9]+\.[0-9]+\.[0-9]+$ ]] ||
    fail "the Dockerfile does not pin capstone-mikoshi's published image at an exact version: $from"
}

test_mikoshi_connects_to_its_own_database_on_the_shared_server() {
  local name user password
  name=$(mikoshi_env MIKOSHI_DATABASE_NAME)
  user=$(mikoshi_env MIKOSHI_DATABASE_USER)
  password=$(mikoshi_env MIKOSHI_DATABASE_PASSWORD)
  assert_equal host "$(mikoshi_env MIKOSHI_DATABASE_HOST)" postgres
  assert_equal database "$name" mikoshi
  grep -qx "CREATE DATABASE $name OWNER $user;" "$repo/compose/postgres/databases.sql" ||
    fail "database $name is not created owned by $user"
  grep -Eqx "CREATE ROLE $user LOGIN( SUPERUSER)? PASSWORD '$password';" "$repo/compose/postgres/databases.sql" ||
    fail "role $user is not created with the password Mikoshi presents"
}

test_mikoshi_reaches_bunrei_through_its_api_root() {
  local url
  url=$(mikoshi_env MIKOSHI_BUNREI_BASE_URL)
  [[ $url =~ ^http://[^/]+/api$ ]] || fail "Bunrei's base URL does not name Bunrei's /api root: $url"
}

test_mikoshi_reaches_one_gateway_outside_the_stack_for_embedding_and_agent() {
  needs_docker || return 0
  mikoshi_service
  local embedding agent origin
  embedding=$(mikoshi_env MIKOSHI_EMBEDDING_BASE_URL)
  agent=$(mikoshi_env MIKOSHI_AGENT_BASE_URL)
  [[ $embedding =~ ^https?://[^/]+ ]] || fail "the embedding base URL is not a URL: $embedding"
  origin=${BASH_REMATCH[0]}
  [[ $agent == "$origin"/* ]] || fail "the agent base URL is not on the embedding's gateway $origin: $agent"
  origin=${origin#*://}
  if jq -e --arg h "${origin%%:*}" '.services | has($h)' <<<"$stack" >/dev/null; then
    fail "the gateway ${origin%%:*} is a service of the stack"
  fi
  [[ -n $(mikoshi_env MIKOSHI_EMBEDDING_MODEL) ]] || fail "the embedding model is unset"
}

test_mikoshi_publishes_its_api_on_loopback() {
  needs_docker || return 0
  mikoshi_service
  assert_equal ports "$(jq -c '[.ports[] | {host_ip, published, target}]' <<<"$mikoshi")" \
    '[{"host_ip":"127.0.0.1","published":"5000","target":8080}]'
  mikoshi_service MIKOSHI_PORT=9500
  assert_equal "overridden port" "$(jq -r '.ports[0].published' <<<"$mikoshi")" 9500
}

test_mikoshi_is_healthy_only_while_readyz_answers_200() {
  needs_docker || return 0
  command -v python3 >/dev/null || {
    skip "python3 is not on PATH"
    return 0
  }
  mikoshi_service
  assert_readiness_probe mikoshi "$mikoshi"
}

test_mikoshi_reaches_each_service_it_names_once_it_and_bunrei_are_healthy() {
  needs_docker || return 0
  mikoshi_service
  local hosts
  hosts=$(services_addressed mikoshi_env MIKOSHI_DATABASE_HOST MIKOSHI_STORAGE_ENDPOINT MIKOSHI_NATS_URL \
    MIKOSHI_INGEST_NATS_QUEUE_URL MIKOSHI_BUNREI_NATS_URL MIKOSHI_BUNREI_BASE_URL)
  assert_contains hosts "$hosts" bunrei
  assert_equal depends_on \
    "$(jq -c '.depends_on | to_entries | map({(.key): .value.condition}) | add' <<<"$mikoshi")" \
    "$(sort -u <<<"$hosts" | jq -R '{(.): "service_healthy"}' | jq -sc add)"
}

test_mikoshi_takes_its_configuration_only_from_its_dockerfile() {
  needs_docker || return 0
  mikoshi_service
  # The one mount is the host's trusted certificates, read-only.
  assert_equal volumes "$(jq -c '[.volumes[]? | [.source, .target, .read_only]]' <<<"$mikoshi")" \
    '[["/etc/ssl/certs/ca-certificates.crt","/etc/ssl/certs/ca-certificates.crt",true]]'
  if grep -q 'MIKOSHI_ENV=' < <(dockerfile mikoshi); then
    fail "the Dockerfile sets MIKOSHI_ENV"
  fi
  assert_equal "compose environment" "$(jq -c '.environment | keys' <<<"$mikoshi")" \
    '["MIKOSHI_AGENT_TOKEN","MIKOSHI_EMBEDDING_TOKEN"]'
}

test_mikoshi_takes_the_key_only_from_the_callers_environment() {
  needs_docker || return 0
  mikoshi_service
  assert_equal "unset key" "$(jq -c '.environment' <<<"$mikoshi")" \
    '{"MIKOSHI_AGENT_TOKEN":"","MIKOSHI_EMBEDDING_TOKEN":""}'
  assert_equal "stderr" "$err" ""
  mikoshi_service AI_GATEWAY_TOKEN=fixture-bulk
  assert_equal "Bunrei's key" "$(jq -c '.environment' <<<"$mikoshi")" \
    '{"MIKOSHI_AGENT_TOKEN":"","MIKOSHI_EMBEDDING_TOKEN":""}'
  mikoshi_service MIKOSHI_GATEWAY_TOKEN=fixture-key
  assert_equal "passed key" "$(jq -c '.environment' <<<"$mikoshi")" \
    '{"MIKOSHI_AGENT_TOKEN":"fixture-key","MIKOSHI_EMBEDDING_TOKEN":"fixture-key"}'
  if grep -q 'TOKEN' < <(dockerfile mikoshi); then
    fail "the Dockerfile names a token"
  fi
}

test_mikoshi_prefers_a_role_token_the_caller_sets_over_the_key() {
  needs_docker || return 0
  mikoshi_service "MIKOSHI_GATEWAY_TOKEN=fixture-key MIKOSHI_AGENT_TOKEN=fixture-agent"
  assert_equal "agent role set" "$(jq -c '.environment' <<<"$mikoshi")" \
    '{"MIKOSHI_AGENT_TOKEN":"fixture-agent","MIKOSHI_EMBEDDING_TOKEN":"fixture-key"}'
  mikoshi_service "MIKOSHI_GATEWAY_TOKEN=fixture-key MIKOSHI_EMBEDDING_TOKEN=fixture-embedding"
  assert_equal "embedding role set" "$(jq -c '.environment' <<<"$mikoshi")" \
    '{"MIKOSHI_AGENT_TOKEN":"fixture-key","MIKOSHI_EMBEDDING_TOKEN":"fixture-embedding"}'
}

run_tests
