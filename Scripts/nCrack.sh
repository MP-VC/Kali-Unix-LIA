#!/bin/bash

ORANGE='\033[38;5;208m'
GREEN='\033[1;32m'
RED='\033[1;31m'
RESET='\033[0m'

if ! command -v ncrack >/dev/null 2>&1; then
    echo -e "${RED}Ncrack is not installed.${RESET}"
    echo "Install using: sudo apt install ncrack"
    exit 1
fi

while true
do
    clear

    echo -e "${ORANGE}"
    echo "======================================"
    echo "         NCRACK DEMONSTRATION"
    echo "======================================"
    echo -e "${RESET}"

    echo "1. Display Ncrack version"
    echo "2. Display Ncrack commands"
    echo "3. Detect local authentication ports"
    echo "4. Check SSH authentication settings"
    echo "0. Exit"
    echo ""

    read -rp "Select an option: " choice

    clear

    case "$choice" in
        1)
            echo "Command: ncrack --version"
            ncrack --version
            ;;
        2)
            echo "Command: ncrack --help"
            ncrack --help
            ;;
        3)
            echo "Command: ss -tln"
            echo "Displays listening TCP ports."
            echo ""
            ss -tln
            ;;
	4)
	    echo "SSH AUTHENTICATION SETTINGS"
	    echo ""
	
	    sudo /usr/sbin/sshd -T | grep -Ei \
	        '^(passwordauthentication|permitrootlogin|pubkeyauthentication|maxauthtries|kbdinteractiveauthentication|permitemptypasswords) '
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
