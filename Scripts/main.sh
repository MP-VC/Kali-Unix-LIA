#!/bin/bash

BLUE='\033[1;34m'
CYAN='\033[1;36m'
RESET='\033[0m'
ORANGE='\033[38;2;255;128;0m'
cd "$(dirname "$0")" || exit 1

while true
do
    clear

    echo -e  "${BLUE}===================================="
    echo -e  "        KALI SECURITY SYSTEM"
    echo -e  "====================================${RESET}"
    echo ""
    echo -e "${CYAN}1. Security Auditor"
    echo "2. Metasploit ssh example"
    echo "3. Metasploit http example"
    echo "4. Checkpoint Demo"
    echo "5. nCrack Demo"
    echo -e "6. John the Ripper Demo ${RESET}"
    echo -e "${ORANGE}0. Exit${RESET}"
    echo ""

    read -rp "Select an option: " choice

    case "$choice" in
        1) sudo bash audit.sh ;;
        2) msfconsole -r ssh_scan.rc;;
        3) msfconsole -r http_scan.rc;;
	4) bash checkpoint.sh;;
        5) bash nCrack.sh;;
	6) bash johnRip.sh;;
        0) exit 0 ;;
        *) echo "Invalid option." ;;
    esac

    read -rp "Press Enter to return..."
done
