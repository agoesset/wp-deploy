#!/usr/bin/env bats
#===============================================================================
# Unit Tests for ssh-keys.sh
#===============================================================================

setup() {
    source "${BATS_TEST_DIRNAME}/../lib/colors.sh"
    source "${BATS_TEST_DIRNAME}/../lib/helpers.sh"
    source "${BATS_TEST_DIRNAME}/../lib/ssh-keys.sh"
}

#===============================================================================
# Function presence
#===============================================================================
@test "generate_ssh_key: function exists" {
    type generate_ssh_key &>/dev/null
}

@test "import_ssh_pubkey: function exists" {
    type import_ssh_pubkey &>/dev/null
}

@test "list_ssh_keys: function exists" {
    type list_ssh_keys &>/dev/null
}

@test "remove_ssh_key: function exists" {
    type remove_ssh_key &>/dev/null
}

@test "handle_ssh_key_menu: function exists" {
    type handle_ssh_key_menu &>/dev/null
}

#===============================================================================
# Behavior checks
#===============================================================================
@test "generate_ssh_key: uses ed25519" {
    grep -q 'ssh-keygen -t ed25519' "${BATS_TEST_DIRNAME}/../lib/ssh-keys.sh"
}

@test "import_ssh_pubkey: validates key prefix" {
    grep -q 'ssh-ed25519|ssh-rsa' "${BATS_TEST_DIRNAME}/../lib/ssh-keys.sh"
}

@test "import_ssh_pubkey: appends to authorized_keys" {
    grep -q 'authorized_keys' "${BATS_TEST_DIRNAME}/../lib/ssh-keys.sh"
}

@test "ssh-keys: sets 700 on .ssh directory and 600 on authorized_keys" {
    grep -q 'chmod 700' "${BATS_TEST_DIRNAME}/../lib/ssh-keys.sh"
    grep -q 'chmod 600' "${BATS_TEST_DIRNAME}/../lib/ssh-keys.sh"
}

@test "remove_ssh_key: removes both private and public key files" {
    grep -q 'rm -f.*key_dir' "${BATS_TEST_DIRNAME}/../lib/ssh-keys.sh"
}

#===============================================================================
# Regression: SC2154 hostname variable must be defined before use
#===============================================================================
@test "ssh-keys: defines server_hostname before using it" {
    run grep -n 'server_hostname=' "${BATS_TEST_DIRNAME}/../lib/ssh-keys.sh"
    [ "$status" -eq 0 ]
}

#===============================================================================
# Syntax
#===============================================================================
@test "ssh-keys.sh has valid bash syntax" {
    run bash -n "${BATS_TEST_DIRNAME}/../lib/ssh-keys.sh"
    [ "$status" -eq 0 ]
}
