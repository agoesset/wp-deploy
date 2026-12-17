#!/usr/bin/env bats
#===============================================================================
# Unit Tests for performance.sh
#===============================================================================

setup() {
    source "${BATS_TEST_DIRNAME}/../lib/colors.sh"
    source "${BATS_TEST_DIRNAME}/../lib/helpers.sh"
    source "${BATS_TEST_DIRNAME}/../lib/performance.sh"

    export PHP_VERSION="8.3"

    # Mock server resource probes so detection is deterministic
    free() { echo "Mem: 2048 512 1024 0 512 1536"; return 0; }
    export -f free

    nproc() { echo "2"; return 0; }
    export -f nproc
}

#===============================================================================
# detect_server_resources
#===============================================================================
@test "detect_server_resources: function exists" {
    type detect_server_resources &>/dev/null
}

@test "detect_server_resources: reads total RAM in MB" {
    detect_server_resources
    [ "$TOTAL_RAM_MB" = "2048" ]
    [ "$TOTAL_RAM_GB" = "2" ]
}

@test "detect_server_resources: reads CPU cores" {
    detect_server_resources
    [ "$CPU_CORES" = "2" ]
}

@test "detect_server_resources: reserves 20% of RAM" {
    detect_server_resources
    # 2048 - (2048/5) = 2048 - 409 = 1639
    [ "$AVAILABLE_RAM_MB" = "1639" ]
}

@test "detect_server_resources: computes PHP-FPM children" {
    detect_server_resources
    # 1639 / 50 = 32
    [ "$PHP_MAX_CHILDREN" = "32" ]
}

@test "detect_server_resources: clamps minimum children to 5" {
    free() { echo "Mem: 128 10 60 0 10 58"; return 0; }
    export -f free

    detect_server_resources
    [ "$PHP_MAX_CHILDREN" = "5" ]
}

@test "detect_server_resources: clamps maximum children to 100" {
    free() { echo "Mem: 65536 1000 30000 0 1000 30000"; return 0; }
    export -f free

    detect_server_resources
    [ "$PHP_MAX_CHILDREN" = "100" ]
}

@test "detect_server_resources: start servers is max/4" {
    detect_server_resources
    [ "$PHP_START_SERVERS" = "8" ]
}

#===============================================================================
# Function presence
#===============================================================================
@test "show_server_resources: function exists" {
    type show_server_resources &>/dev/null
}

@test "tune_nginx_performance: function exists" {
    type tune_nginx_performance &>/dev/null
}

@test "tune_php_fpm: function exists" {
    type tune_php_fpm &>/dev/null
}

@test "tune_opcache: function exists" {
    type tune_opcache &>/dev/null
}

@test "tune_all_performance: function exists" {
    type tune_all_performance &>/dev/null
}

@test "create_optimized_phpfpm_pool: function exists" {
    type create_optimized_phpfpm_pool &>/dev/null
}

#===============================================================================
# Syntax
#===============================================================================
@test "performance.sh has valid bash syntax" {
    run bash -n "${BATS_TEST_DIRNAME}/../lib/performance.sh"
    [ "$status" -eq 0 ]
}
