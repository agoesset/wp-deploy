#!/usr/bin/env bats
#===============================================================================
# Unit Tests for rollback.sh
#===============================================================================

setup() {
    source "${BATS_TEST_DIRNAME}/../lib/colors.sh"
    source "${BATS_TEST_DIRNAME}/../lib/helpers.sh"
    source "${BATS_TEST_DIRNAME}/../lib/rollback.sh"

    WP_CREATED_RESOURCES=()

    # Mock dig so DNS tests are deterministic and offline
    dig() { echo "93.184.216.34"; return 0; }
    export -f dig

    nslookup() { return 0; }
    export -f nslookup
}

#===============================================================================
# Resource tracking
#===============================================================================
@test "add_rollback_resource: appends resource type and path" {
    add_rollback_resource "user" "example_com"
    [ "${#WP_CREATED_RESOURCES[@]}" -eq 1 ]
    [ "${WP_CREATED_RESOURCES[0]}" = "user:example_com" ]
}

@test "add_rollback_resource: tracks multiple resources in order" {
    add_rollback_resource "user" "site1"
    add_rollback_resource "folder" "/home/site1"
    add_rollback_resource "database" "site1_db"
    [ "${#WP_CREATED_RESOURCES[@]}" -eq 3 ]
    [ "${WP_CREATED_RESOURCES[1]}" = "folder:/home/site1" ]
}

@test "clear_rollback_resources: empties the tracking array" {
    add_rollback_resource "user" "site1"
    clear_rollback_resources
    [ "${#WP_CREATED_RESOURCES[@]}" -eq 0 ]
}

@test "rollback_resources: no-op when nothing to roll back" {
    WP_CREATED_RESOURCES=()
    run rollback_resources
    [ "$status" -eq 0 ]
}

#===============================================================================
# DNS resolution check
#===============================================================================
@test "check_dns_resolution: function exists" {
    type check_dns_resolution &>/dev/null
}

@test "check_dns_resolution: fails on empty domain" {
    run check_dns_resolution "" "1.2.3.4"
    [ "$status" -ne 0 ]
}

@test "check_dns_resolution: rejects mismatched expected ip" {
    # dig is mocked to resolve example.com to 93.184.216.34
    run check_dns_resolution "example.com" "203.0.113.10"
    [ "$status" -ne 0 ]
}

@test "check_dns_resolution: succeeds when ip matches" {
    run check_dns_resolution "example.com" "93.184.216.34"
    [ "$status" -eq 0 ]
}

#===============================================================================
# SSL certificate validation
#===============================================================================
@test "validate_ssl_certificate: function exists" {
    type validate_ssl_certificate &>/dev/null
}

@test "validate_ssl_certificate: returns non-zero when cert missing" {
    run validate_ssl_certificate "nonexistent.invalid"
    [ "$status" -ne 0 ]
}

#===============================================================================
# Safe database creation
#===============================================================================
@test "create_database_safe: function exists" {
    type create_database_safe &>/dev/null
}

#===============================================================================
# Validation helpers
#===============================================================================
@test "input_prompt_validated: function exists" {
    type input_prompt_validated &>/dev/null
}

@test "check_system_resources: function exists" {
    type check_system_resources &>/dev/null
}

#===============================================================================
# Syntax
#===============================================================================
@test "rollback.sh has valid bash syntax" {
    run bash -n "${BATS_TEST_DIRNAME}/../lib/rollback.sh"
    [ "$status" -eq 0 ]
}
