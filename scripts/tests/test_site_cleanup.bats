#!/usr/bin/env bats
#===============================================================================
# Unit Tests for site-cleanup.sh
#===============================================================================

setup() {
    source "${BATS_TEST_DIRNAME}/../lib/colors.sh"
    source "${BATS_TEST_DIRNAME}/../lib/helpers.sh"
    source "${BATS_TEST_DIRNAME}/../lib/site-cleanup.sh"

    export PHP_VERSION="8.3"
}

#===============================================================================
# Function presence
#===============================================================================
@test "delete_wordpress_site: function exists" {
    type delete_wordpress_site &>/dev/null
}

@test "list_wordpress_sites: function exists" {
    type list_wordpress_sites &>/dev/null
}

#===============================================================================
# Safety guards
#===============================================================================
@test "delete_wordpress_site: refuses to delete root user" {
    run delete_wordpress_site "example.com" "root" "root_db" "false" "false"
    [ "$status" -ne 0 ]
}

@test "delete_wordpress_site: refuses to delete without a username" {
    run delete_wordpress_site "example.com" "" "some_db" "false" "false"
    [ "$status" -ne 0 ]
}

@test "delete_wordpress_site: refuses to delete without a domain" {
    run delete_wordpress_site "" "example_com" "some_db" "false" "false"
    [ "$status" -ne 0 ]
}

#===============================================================================
# Content checks
#===============================================================================
@test "delete_wordpress_site: removes NGINX site symlink" {
    grep -q 'sites-enabled' "${BATS_TEST_DIRNAME}/../lib/site-cleanup.sh"
}

@test "delete_wordpress_site: removes PHP-FPM pool" {
    grep -q 'fpm/pool.d' "${BATS_TEST_DIRNAME}/../lib/site-cleanup.sh"
}

@test "delete_wordpress_site: removes Linux user" {
    grep -q 'userdel' "${BATS_TEST_DIRNAME}/../lib/site-cleanup.sh"
}

@test "delete_wordpress_site: optionally drops database" {
    grep -q 'DROP DATABASE' "${BATS_TEST_DIRNAME}/../lib/site-cleanup.sh"
}

@test "delete_wordpress_site: optionally removes SSL certificate" {
    grep -q 'certbot revoke' "${BATS_TEST_DIRNAME}/../lib/site-cleanup.sh"
    grep -q 'letsencrypt/live' "${BATS_TEST_DIRNAME}/../lib/site-cleanup.sh"
}

#===============================================================================
# Syntax
#===============================================================================
@test "site-cleanup.sh has a shebang" {
    run head -1 "${BATS_TEST_DIRNAME}/../lib/site-cleanup.sh"
    [ "$status" -eq 0 ]
    [ "$output" = "#!/bin/bash" ]
}

@test "site-cleanup.sh has valid bash syntax" {
    run bash -n "${BATS_TEST_DIRNAME}/../lib/site-cleanup.sh"
    [ "$status" -eq 0 ]
}
