#!/usr/bin/env bash
# Tests for the check's secrets step (scripts/check/secrets.sh), run in fixture git repositories:
# each test writes a repository whose fnox.toml and .gitignore pass, makes the one change it
# names, and asserts the step's refusals are exactly the lines it lists.
# shellcheck source=tests/lib.sh
source "$(dirname "$0")/lib.sh"

mise_data=${MISE_DATA_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/mise}
ciphertext=YWdlLWVuY3J5cHRpb24ub3JnL3YxCi0+IFgyNTUxOSBPQi9OcXd2WTcxZzdlekl0TWI0ZkRhVEJRYUhreUZCZzVMcWYwUU5jV1FzClg2MjJpYW5jWjJKeS9wbDlXL1dqUmQ4WGgwVTVpTG5ieXZmd2tOSEFHeHMKLS0tIFdpc2VyOUF1dXBYS1F0ZDhTMHh5cEFIeTREUzdVU1E3R1FFWnl1VkIvNHMKKmeggq60hJUJ+HLp6iNtBWp8see63JtLpV3Qq8jj2KtzP8TbuVMN
classic_recipient=age1$(printf 'q%.0s' {1..58})
post_quantum_recipient=age1pq1$(printf 'q%.0s' {1..1952})

providers="root = true

[providers.age]
type = \"age\"

[providers.age.recipients]
laptop = \"$post_quantum_recipient\"
"

write_fixture() {
  fixture=$tmp/fixture
  mkdir -p "$fixture"
  git init -q "$fixture"
  printf '%s' "${1:-$providers}" >"$fixture/fnox.toml"
  printf 'fnox.local.toml\n.fnox.local.toml\n' >"$fixture/.gitignore"
  git -C "$fixture" add fnox.toml .gitignore
  export MISE_DATA_DIR=$mise_data MISE_TRUSTED_CONFIG_PATHS=$repo
}

run_secrets() {
  mkdir -p "$fixture/sub"
  run bash -c 'cd "$1" && bash "$2"' bash "$fixture/sub" "$repo/scripts/check/secrets.sh"
}

assert_passes() {
  run_secrets
  assert_equal status "$status" 0
  assert_equal stdout "$out" "check: secrets"
  assert_equal stderr "$err" ""
}

assert_refuses() {
  local refusal expected=()
  run_secrets
  for refusal in "$@"; do
    expected+=("FAIL: $refusal")
  done
  assert_equal status "$status" 1
  assert_equal stdout "$out" "check: secrets"
  assert_equal stderr "$err" "$(printf '%s\n' "${expected[@]}")"
}

test_a_fnox_file_with_no_secrets_passes() {
  write_fixture
  assert_passes
}

test_a_described_age_secret_passes() {
  write_fixture "$providers
[secrets]
TOKEN = { provider = \"age\", value = \"$ciphertext\", description = \"A fixture token.\" }
"
  assert_passes
}

test_a_batch_age_secret_passes() {
  write_fixture "$providers
[secrets]
TOKEN = { provider = \"age\", value = \"fnox-age-batch-v1:$ciphertext:c2xpY2U=\", description = \"A fixture token.\" }
"
  assert_passes
}

test_a_secret_with_no_description_is_refused() {
  write_fixture "$providers
[secrets]
TOKEN = { provider = \"age\", value = \"$ciphertext\" }
BLANK = { provider = \"age\", value = \"$ciphertext\", description = \"  \" }
"
  assert_refuses \
    "fnox.toml: secrets.TOKEN has no description; add description = \"<what it is, what reads it, how to generate your own>\" with fnox -c ./fnox.toml set TOKEN --description" \
    "fnox.toml: secrets.BLANK has no description; add description = \"<what it is, what reads it, how to generate your own>\" with fnox -c ./fnox.toml set BLANK --description"
}

test_a_plaintext_age_value_is_refused() {
  write_fixture "$providers
[secrets]
TOKEN = { value = \"plaintext\", description = \"A fixture token.\" }
"
  assert_refuses \
    "fnox.toml: secrets.TOKEN's value is not age ciphertext; set it through fnox -c ./fnox.toml set TOKEN, which encrypts it, and rotate the value if plaintext was ever committed"
}

test_a_plaintext_value_in_a_profile_is_refused() {
  write_fixture "$providers
[profiles.ci.secrets]
TOKEN = { provider = \"age\", value = \"plaintext\", description = \"A fixture token.\" }
"
  assert_refuses \
    "fnox.toml: profiles.ci.secrets.TOKEN's value is not age ciphertext; set it through fnox -c ./fnox.toml set TOKEN, which encrypts it, and rotate the value if plaintext was ever committed"
}

test_post_quantum_recipients_in_an_array_and_a_profile_pass() {
  write_fixture "[providers.age]
type = \"age\"
recipients = [\"$post_quantum_recipient\"]

[profiles.ci.providers.ci-age]
type = \"age\"
recipients = { runner = \"$post_quantum_recipient\" }
"
  assert_passes
}

test_a_classic_recipient_is_refused() {
  write_fixture "${providers}backup = \"$classic_recipient\"
"
  assert_refuses \
    "fnox.toml: providers.age.recipients.backup is not a post-quantum recipient; replace it with the device's post-quantum public key, which starts age1pq1, along with every other such recipient in providers.age.recipients, since age refuses a mix, then run fnox -c ./fnox.toml reencrypt -p age --force"
}

test_a_classic_recipient_in_an_array_is_refused() {
  write_fixture "[providers.age]
type = \"age\"
recipients = [\"$post_quantum_recipient\", \"$classic_recipient\"]
"
  assert_refuses \
    "fnox.toml: providers.age.recipients[1] is not a post-quantum recipient; replace it with the device's post-quantum public key, which starts age1pq1, along with every other such recipient in providers.age.recipients, since age refuses a mix, then run fnox -c ./fnox.toml reencrypt -p age --force"
}

test_a_classic_recipient_in_a_profile_is_refused() {
  write_fixture "$providers
[profiles.ci.providers.ci-age]
type = \"age\"
recipients = { runner = \"$classic_recipient\" }
"
  assert_refuses \
    "fnox.toml: profiles.ci.providers.ci-age.recipients.runner is not a post-quantum recipient; replace it with the device's post-quantum public key, which starts age1pq1, along with every other such recipient in profiles.ci.providers.ci-age.recipients, since age refuses a mix, then run fnox -c ./fnox.toml reencrypt -P ci -p ci-age --force"
}

test_an_ssh_recipient_is_refused() {
  write_fixture "[providers.age]
type = \"age\"
recipients = { laptop = \"ssh-ed25519 AAAA\" }
"
  assert_refuses \
    "fnox.toml: providers.age.recipients.laptop is not a post-quantum recipient; replace it with the device's post-quantum public key, which starts age1pq1, along with every other such recipient in providers.age.recipients, since age refuses a mix, then run fnox -c ./fnox.toml reencrypt -p age --force"
}

test_recipients_that_are_neither_a_table_nor_an_array_are_refused() {
  write_fixture "[providers.age]
type = \"age\"
recipients = \"$post_quantum_recipient\"
"
  run_secrets
  assert_equal status "$status" 1
  assert_contains stderr "$err" "FAIL: fnox.toml: an age provider's recipients do not read"
}

test_a_tracked_age_secret_key_is_refused() {
  write_fixture
  printf 'AGE-SECRET-KEY-1%s\n' "$(printf 'Q%.0s' {1..58})" >"$fixture/key.txt"
  git -C "$fixture" add key.txt
  assert_refuses \
    "key.txt holds an age secret key; remove it from the file and from history, and generate a new identity, since the old one is exposed"
}

test_a_tracked_post_quantum_age_secret_key_is_refused() {
  write_fixture
  printf 'AGE-SECRET-KEY-PQ-1%s\n' "$(printf 'Q%.0s' {1..58})" >"$fixture/key.txt"
  git -C "$fixture" add key.txt
  assert_refuses \
    "key.txt holds an age secret key; remove it from the file and from history, and generate a new identity, since the old one is exposed"
}

test_an_untracked_age_secret_key_passes() {
  write_fixture
  printf 'AGE-SECRET-KEY-1%s\n' "$(printf 'Q%.0s' {1..58})" >"$fixture/key.txt"
  assert_passes
}

test_a_local_override_git_does_not_ignore_is_refused() {
  write_fixture
  printf 'fnox.local.toml\n' >"$fixture/.gitignore"
  assert_refuses "git does not ignore .fnox.local.toml; add .fnox.local.toml to .gitignore"
}

test_a_tracked_local_override_is_refused() {
  write_fixture
  printf '[secrets]\n' >"$fixture/fnox.local.toml"
  git -C "$fixture" add -f fnox.local.toml
  assert_refuses \
    "fnox.local.toml is tracked; git rm --cached fnox.local.toml, since it holds this machine's own values"
}

test_a_fnox_file_that_does_not_parse_is_refused() {
  write_fixture "$providers
[secrets
"
  run_secrets
  assert_equal status "$status" 1
  assert_contains stderr "$err" \
    "FAIL: fnox.toml does not parse as fnox TOML; fix the syntax yq reports above"
}

run_tests
