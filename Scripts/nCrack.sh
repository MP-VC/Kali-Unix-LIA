#!/bin/bash

ORANGE='\033[38;5;208m'
GREEN='\033[1;32m'
RED='\033[1;31m'
YELLOW='\033[1;33m'
RESET='\033[0m'
IP=$(hostname -I | awk '{print $1}')
if ! command -v ncrack >/dev/null 2>&1; then
    echo -e "${RED}Ncrack is not installed.${RESET}"

    read -rp "Install Ncrack? [Y/N]: " answer
    [[ "$answer" =~ ^[Yy]$ ]] || exit 0

    read -rp "Confirm installation? [Y/N]: " answer
    [[ "$answer" =~ ^[Yy]$ ]] || exit 0

    sudo apt install -y ncrack || exit 1
fi

check_ssh() {
    echo -e "${ORANGE}Checking local SSH service...${RESET}"

    if [[ ! -x /usr/sbin/sshd ]]; then
        echo -e "${RED}SSH server is not installed.${RESET}"
        echo "Install using: sudo apt install openssh-server"
        return 1
    fi

    if ! systemctl is-active --quiet ssh; then
        echo -e "${YELLOW}SSH service is not running.${RESET}"

        read -rp "Start local SSH service? [Y/N]: " answer

        if [[ "$answer" =~ ^[Yy]$ ]]; then
            sudo systemctl start ssh || return 1
        else
            return 1
        fi
    fi

    if ss -H -tln | awk '$4 ~ /:22$/ {found=1} END {exit !found}'; then
        echo -e "${GREEN}Local SSH port 22 is listening.${RESET}"
    else
        echo -e "${RED}Local SSH port 22 is unavailable.${RESET}"
        return 1
    fi
}

crack_demo() {
    echo -e "${ORANGE}NCRACK CRACK DEMONSTRATION (3 ATTEMPTS)${RESET}"
    echo ""
    echo "Target: ${IP}"
    echo "Service: SSH"
    echo "Port: 22"
    echo "Max attempts per credential: 3"
    echo ""
    echo "Uses users.txt and passwords.txt wordlists."
    echo ""

    if [[ ! -f "users.txt" ]]; then
        echo -e "${RED}users.txt not found in current directory.${RESET}"
        return
    fi
    if [[ ! -f "passwords.txt" ]]; then
        echo -e "${RED}passwords.txt not found in current directory.${RESET}"
        return
    fi

    if ! nc -z -w 3 $IP 22 2>/dev/null; then
        echo -e "${RED}Target ${IP}:22 is not reachable.${RESET}"
        return
    fi

    echo -e "${GREEN}Target is reachable.${RESET}"
    echo ""
    echo -e "${YELLOW}Wordlists:${RESET}"
    echo "  Users:     $(wc -l < users.txt) entries"
    echo "  Passwords: $(wc -l < passwords.txt) entries"
    echo ""
    echo -e "${YELLOW}Command: ncrack -m 3 -U users.txt -P passwords.txt ssh://192.168.1.10:22${RESET}"
    echo ""

    read -rp "Is this an authorized test environment? [Y/N]: " answer

    if [[ ! "$answer" =~ ^[Yy]$ ]]; then
        echo "Operation cancelled."
        return
    fi

    read -rp "Are you sure you want to start the crack attempt? [Y/N]: " answer

    if [[ ! "$answer" =~ ^[Yy]$ ]]; then
        echo "Operation cancelled."
        return
    fi

    echo ""
    echo -e "${ORANGE}Starting crack attempt with max 3 tries...${RESET}"
    echo ""
    

    echo "Local IP: $IP"
    ncrack -m 3 -U users.txt -P passwords.txt ssh://${IP}:22

    echo ""
    if [[ $? -eq 0 ]]; then
        echo -e "${GREEN}Crack demonstration completed.${RESET}"
    else
        echo -e "${RED}Crack demonstration finished (no valid credentials found or error).${RESET}"
    fi
}

while true
do
    clear
    check_ssh
    echo -e "${ORANGE}"
    echo "======================================"
    echo "         NCRACK DEMONSTRATION"
    echo "======================================"
    echo -e "${RESET}"

    echo "1. Display Ncrack version"
    echo "2. Display Ncrack commands"
    echo "3. Detect local authentication ports"
    echo "4. Check SSH authentication settings"
    echo "5. Run Ncrack crack demo (3 attempts)"
    echo "0. Return to main menu"
    echo ""

    read -rp "Select an option: " choice

    clear

    case "$choice" in
        1)
            echo "Displays the installed Ncrack version."
            echo ""
            ncrack --version
            ;;
        2)
            echo "Displays available Ncrack commands."
            echo ""
            ncrack --help
            ;;
        3)
            echo "Displays listening TCP ports."
            echo ""
            ss -tln
            ;;
        4)
            echo "Displays SSH authentication settings."
            echo ""
            sudo /usr/sbin/sshd -T | grep -Ei \
                '^(passwordauthentication|permitrootlogin|pubkeyauthentication|maxauthtries|kbdinteractiveauthentication|permitemptypasswords) '
            ;;
        5)
            crack_demo
            ;;
        0)
            exit 0
            ;;
        *)
            echo -e "${RED}Invalid option.${RESET}"
            ;;
    esac

    echo ""
    read -rp "Press Enter to return..."
done
