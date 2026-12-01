
#!/bin/bash

GREEN='\033[1;32m'
RED='\033[1;31m'
YELLOW='\033[1;33m'
CYAN='\033[1;36m'
RESET='\033[0m'

export LC_ALL=C

PASS=0
WARN=0
FAIL=0

pass() {
    printf "${GREEN}[PASS]${RESET} %s\n" "$1"
    ((PASS++))
}

warn() {
    printf "${YELLOW}[WARN]${RESET} %s\n" "$1"
    ((WARN++))
}

fail() {
    printf "${RED}[FAIL]${RESET} %s\n" "$1"
    ((FAIL++))
}

info() {
    printf "${CYAN}[INFO]${RESET} %s\n" "$1"
}

details() {
    echo "  Reason: $1"
    echo "  Risk: $2"
    echo "  Solution: $3"
    echo ""
}

confirm_action() {
    read -rp "$1 [Y/N]: " answer

    if [[ ! "$answer" =~ ^[Yy]$ ]]; then
        return 1
    fi

    read -rp "Confirm this action? [Y/N]: " answer

    [[ "$answer" =~ ^[Yy]$ ]]
}

header() {
    clear
    echo -e "${CYAN}"
    echo "================================================"
    echo "             KALI SECURITY AUDITOR"
    echo "================================================"
    echo -e "${RESET}"
    echo "Host: $(hostname)"
    echo "Date: $(date)"
    echo "Running as: $(whoami)"
    echo "------------------------------------------------"
    echo ""
}

check_firewall() {
    if ! command -v ufw >/dev/null 2>&1; then
        warn "UFW is not installed"

        details \
            "UFW firewall management is unavailable." \
            "Network access may not be restricted by UFW." \
            "Install and configure UFW."

        if confirm_action "Install UFW?"; then
            info "Installing firewall..."

            if apt install -y ufw; then
                info "UFW installed successfully."
            else
                fail "Firewall installation failed."
            fi
        else
            info "Installation cancelled."
        fi
    fi

    if command -v ufw >/dev/null 2>&1; then
        STATUS=$(ufw status 2>/dev/null)

        if echo "$STATUS" | grep -q "^Status: active"; then
            pass "UFW firewall is active"
            echo "  UFW is enforcing its configured rules."
        elif echo "$STATUS" | grep -q "^Status: inactive"; then
            warn "UFW firewall is inactive"

            details \
                "UFW is installed but disabled." \
                "UFW rules are not being enforced." \
                "Review firewall rules before enabling UFW."
        else
            warn "Unable to determine firewall status."
        fi
    fi

    echo ""
}

check_ssh() {
    if ! command -v sshd >/dev/null 2>&1; then
        info "SSH server is not installed."
        echo "  Remote SSH access is unavailable through OpenSSH."
        echo ""
        return
    fi

    SSH_CONFIG=$(sshd -T 2>/dev/null)

    if [ -z "$SSH_CONFIG" ]; then
        warn "SSH configuration unavailable"

        details \
            "The SSH configuration could not be inspected." \
            "SSH security settings cannot be verified." \
            "Check the SSH configuration and host keys."

    elif echo "$SSH_CONFIG" | grep -q "^permitrootlogin no$"; then
        pass "Direct SSH root login is disabled"
        echo "  Remote users cannot log in directly as root."

    else
        warn "SSH root login is not fully disabled"

        details \
            "SSH may permit some forms of root authentication." \
            "Remote root access increases security exposure." \
            "Review PermitRootLogin in sshd_config."
    fi

    echo ""
}

check_updates() {
    if ! PACKAGES=$(apt list --upgradable 2>/dev/null); then
        warn "Unable to check package updates."
        return
    fi

    UPDATES=$(echo "$PACKAGES" | grep -c "upgradable from")

    if [ "$UPDATES" -gt 0 ]; then
        warn "$UPDATES packages require updates"

        details \
            "Newer package versions are available." \
            "Outdated software may contain vulnerabilities." \
            "Review available updates and upgrade packages."
    else
        pass "No available package updates found"
        echo "  Based on cached package information."
    fi

    echo ""
}

check_ports() {
    if ! SOCKETS=$(ss -H -tuln 2>/dev/null); then
        warn "Unable to inspect network sockets."
        return
    fi

    PORTS=$(echo "$SOCKETS" | grep -c '[^[:space:]]')

    info "$PORTS listening network sockets detected"

    if [ "$PORTS" -gt 0 ]; then
        echo "  Services are accepting network connections."
        echo "  Review ports to identify unnecessary services."
    else
        echo "  No listening TCP or UDP sockets were reported."
    fi

    echo ""
}

check_users() {
    ROOTS=$(awk -F: '$3 == 0' /etc/passwd | wc -l)

    if [ "$ROOTS" -eq 1 ]; then
        pass "Only one root-level account"
        echo "  Only one local account has UID 0."
    else
        warn "$ROOTS root-level accounts detected"

        details \
            "Multiple accounts have UID 0, or root is missing." \
            "Additional UID 0 accounts have full system privileges." \
            "Review root-level accounts."
    fi

    echo ""
}

check_permissions() {
    PASSWD_PERM=$(stat -c %a /etc/passwd)
    SHADOW_PERM=$(stat -c %a /etc/shadow)

    if [ "$PASSWD_PERM" = "644" ]; then
        pass "/etc/passwd permissions: $PASSWD_PERM"
        echo "  Only the owner has write permission."
    else
        warn "/etc/passwd permissions: $PASSWD_PERM"

        details \
            "Nonstandard account file permissions." \
            "Incorrect permissions may affect account security." \
            "Review file ownership and permissions."
    fi

    echo ""

    if [[ "$SHADOW_PERM" =~ ^(640|600|000)$ ]]; then
        pass "/etc/shadow permissions: $SHADOW_PERM"
        echo "  Password hashes have restricted permissions."
    else
        fail "/etc/shadow permissions: $SHADOW_PERM"

        details \
            "Unexpected password file permissions." \
            "Password hashes could be exposed." \
            "Review file ownership and restrict access."
    fi

    echo ""
}

run_audit() {
    PASS=0
    WARN=0
    FAIL=0

    header

    check_firewall
    check_ssh
    check_updates
    check_ports
    check_users
    check_permissions

    echo "================================================"
    echo "                  AUDIT SUMMARY"
    echo "================================================"

    echo -e "${GREEN}Passed:   $PASS${RESET}"
    echo -e "${YELLOW}Warnings: $WARN${RESET}"
    echo -e "${RED}Failed:   $FAIL${RESET}"

    echo ""

    if [ "$FAIL" -gt 0 ]; then
        fail_message="Potential security problems require attention."
        echo -e "${RED}$fail_message${RESET}"
    elif [ "$WARN" -gt 0 ]; then
        echo -e "${YELLOW}Security improvements are recommended.${RESET}"
    else
        echo -e "${GREEN}No problems detected by these checks.${RESET}"
    fi

    echo ""
    read -rp "Press Enter to continue..."
}

if [ "$EUID" -ne 0 ]; then
    echo "Run this script using sudo ./audit.sh"
    exit 1
fi

run_audit

while true
do
    clear

    echo -e "${CYAN}"
    echo "=========================================="
    echo "              AUDIT DETAILS"
    echo "=========================================="
    echo -e "${RESET}"

    echo "1. View available updates"
    echo "2. View listening ports"
    echo "3. View file permissions"
    echo "4. View root accounts"
    echo "5. View firewall status"
    echo "6. View SSH configuration"
    echo "7. Rerun security audit"
    echo "0. Exit"

    echo ""
    read -rp "Select an option: " choice

    clear

    case "$choice" in
        1)
            echo "AVAILABLE PACKAGE UPDATES"
            apt list --upgradable 2>/dev/null | less -FX
            ;;
        2)
            echo "LISTENING NETWORK PORTS"
            ss -tulnp
            ;;
        3)
            echo "SENSITIVE FILE PERMISSIONS"
            ls -l /etc/passwd /etc/shadow
            ;;
        4)
            echo "ROOT-LEVEL ACCOUNTS"
            awk -F: '$3 == 0 {print $1}' /etc/passwd
            ;;
        5)
            echo "FIREWALL STATUS"
            if command -v ufw >/dev/null 2>&1; then
                ufw status verbose
            else
                echo "UFW is not installed."
            fi
            ;;
        6)
            echo "SSH CONFIGURATION"
            if command -v sshd >/dev/null 2>&1; then
                sshd -T | less -FX
            else
                echo "SSH server is not installed."
            fi
            ;;
        7)
            run_audit
            continue
            ;;
        0)
            exit 0
            ;;
        *)
            echo "Invalid option."
            ;;
    esac

    echo ""
    read -rp "Press Enter to return to the menu..."
done
