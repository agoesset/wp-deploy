#!/usr/bin/env bats
#===============================================================================
# Unit Tests for security-enhanced.sh
#===============================================================================

setup() {
    source "${BATS_TEST_DIRNAME}/../lib/colors.sh"
    source "${BATS_TEST_DIRNAME}/../lib/helpers.sh"
    source "${BATS_TEST_DIRNAME}/../lib/security-enhanced.sh"
}

#===============================================================================
# Function presence
#===============================================================================
@test "harden_ssh: function exists" {
    type harden_ssh &>/dev/null
}

@test "setup_auto_updates: function exists" {
    type setup_auto_updates &>/dev/null
}

@test "secure_wordpress_permissions: function exists" {
    type secure_wordpress_permissions &>/dev/null
}

@test "setup_modsecurity: function exists" {
    type setup_modsecurity &>/dev/null
}

@test "harden_database: function exists" {
    type harden_database &>/dev/null
}

@test "harden_kernel: function exists" {
    type harden_kernel &>/dev/null
}

@test "security_audit: function exists" {
    type security_audit &>/dev/null
}

@test "run_all_security_hardening: function exists" {
    type run_all_security_hardening &>/dev/null
}

#===============================================================================
# Heredoc integrity - catches unclosed/typo'd heredoc terminators
#===============================================================================
@test "all heredocs are properly terminated" {
    run python3 - "${BATS_TEST_DIRNAME}/../lib/security-enhanced.sh" <<'PY'
import re, sys
lines = open(sys.argv[1]).read().split('\n')
missing = []
for i, line in enumerate(lines):
    m = re.search(r"<<\s*'?([A-Za-z0-9_]+)'?", line)
    if m:
        tok = m.group(1)
        if not any(x == tok for x in lines[i+1:]):
            missing.append(f"line {i+1}: {tok}")
print("\n".join(missing) if missing else "OK")
sys.exit(1 if missing else 0)
PY
    [ "$status" -eq 0 ]
}

@test "fail2ban WordPress filter heredoc terminator matches its opener" {
    grep -q "cat > /etc/fail2ban/filter.d/wordpress-auth.conf << 'WP_FILTER'" \
        "${BATS_TEST_DIRNAME}/../lib/security-enhanced.sh"
    grep -q '^WP_FILTER$' \
        "${BATS_TEST_DIRNAME}/../lib/security-enhanced.sh"
}

#===============================================================================
# Content checks
#===============================================================================
@test "harden_ssh: disables root password login" {
    grep -q 'PermitRootLogin' "${BATS_TEST_DIRNAME}/../lib/security-enhanced.sh"
}

@test "setup_auto_updates: configures unattended-upgrades" {
    grep -q 'unattended-upgrades' "${BATS_TEST_DIRNAME}/../lib/security-enhanced.sh"
}

@test "harden_database: drops test database" {
    grep -q 'DROP DATABASE IF EXISTS test' "${BATS_TEST_DIRNAME}/../lib/security-enhanced.sh"
}

@test "harden_kernel: writes sysctl security settings" {
    grep -q 'SYSCTL_SECURITY' "${BATS_TEST_DIRNAME}/../lib/security-enhanced.sh"
}

#===============================================================================
# Syntax
#===============================================================================
@test "security-enhanced.sh has valid bash syntax" {
    run bash -n "${BATS_TEST_DIRNAME}/../lib/security-enhanced.sh"
    [ "$status" -eq 0 ]
}
