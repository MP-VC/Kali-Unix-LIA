
#!/bin/bash

GREEN='\033[1;32m'
RED='\033[1;31m'
YELLOW='\033[1;33m'
CYAN='\033[1;36m'
ORANGE='\033[38;5;208m'
RESET='\033[0m'

umask 077

TEST_DIR=$(mktemp -d) || exit 1
HASH_FILE="$TEST_DIR/hash.txt"
WORDLIST="$TEST_DIR/words.txt"
POT_FILE="$TEST_DIR/results.pot"
LOG_FILE="$TEST_DIR/john.log"

trap 'rm -rf -- "$TEST_DIR"' EXIT

for dependency in john openssl
do
    if ! command -v "$dependency" >/dev/null 2>&1; then
        echo "Missing dependency: $dependency"
        exit 1
    fi
done

header() {
    clear
    echo -e "${ORANGE}"
    echo "================================================"
    echo "           ADVANCED PASSWORD AUDITOR"
    echo "================================================"
    echo -e "${RESET}"
}

warning() {
    echo -e "${YELLOW}[WARN]${RESET} $1"
    ((WARNINGS++))
}

passed() {
    echo -e "${GREEN}[PASS]${RESET} $1"
}

generate_wordlist() {
    printf '%s\n' \
        password \
        password123 \
        admin123 \
        123456 \
        123abc \
        abc123 \
        qwerty \
        letmein \
        sunflower \
        moonlight \
        sunlight \
        moonflower \
        blueapple \
        appleblue \
        Apple123 \
        Blue123 |
        sort -u > "$WORDLIST"
}

analyze_password() {
    local password="$1"
    local lower="${password,,}"

    WARNINGS=0

    echo -e "${CYAN}PASSWORD STRUCTURE${RESET}"
    echo ""
    echo "Length: ${#password}"
    echo ""

    if [ "${#password}" -ge 15 ]; then
        passed "Sufficient password length."
    else
        warning "Password is shorter than 15 characters."
    fi

    if [[ "$password" =~ [A-Z] ]]; then
        passed "Contains uppercase characters."
    else
        warning "No uppercase characters."
    fi

    if [[ "$password" =~ [a-z] ]]; then
        passed "Contains lowercase characters."
    else
        warning "No lowercase characters."
    fi

    if [[ "$password" =~ [0-9] ]]; then
        passed "Contains numbers."
    else
        warning "No numbers."
    fi

    if [[ "$password" =~ [^a-zA-Z0-9] ]]; then
        passed "Contains special characters."
    else
        warning "No special characters."
    fi

    if [[ "$lower" =~ (123|234|345|abc|qwerty|password) ]]; then
        warning "Contains a predictable sequence."
    fi

    if [[ "$lower" =~ (.)\1\1 ]]; then
        warning "Contains repeated characters."
    fi

    if [[ "$lower" == *"$(whoami | tr '[:upper:]' '[:lower:]')"* ]]; then
        warning "Contains the current username."
    fi

    if [[ "$lower" == *"$(hostname | tr '[:upper:]' '[:lower:]')"* ]]; then
        warning "Contains the system hostname."
    fi

    echo ""
}

run_test() {
    read -rsp "Enter a disposable test password: " password
    echo ""

    if [ -z "$password" ]; then
        echo "Password cannot be empty."
        return
    fi

    echo ""
    analyze_password "$password"

    if ! printf '%s\n' "$password" |
        openssl passwd -6 -stdin > "$HASH_FILE"; then
        echo "Hash generation failed."
        unset password
        return
    fi

    unset password

    generate_wordlist
    rm -f "$POT_FILE"

    COUNT=$(wc -l < "$WORDLIST")

    echo -e "${CYAN}[INFO] Running dictionary test...${RESET}"

    START=$(date +%s%N)

    if ! john --format=crypt \
        --wordlist="$WORDLIST" \
        --pot="$POT_FILE" \
        "$HASH_FILE" > "$LOG_FILE" 2>&1; then

        echo -e "${RED}[ERROR] John failed.${RESET}"
        return
    fi

    END=$(date +%s%N)
    DURATION=$(( (END - START) / 1000000 ))

    echo ""
    echo "================================================"
    echo "                SECURITY REPORT"
    echo "================================================"
    echo ""
    echo "Algorithm:       SHA-512 crypt"
    echo "Dictionary size: $COUNT"
    echo "Duration:        $DURATION ms"
    echo "Pattern warnings: $WARNINGS"
    echo ""

    if [ -s "$POT_FILE" ]; then
        echo -e "${RED}[FAIL] Password recovered.${RESET}"
        echo "Risk: HIGH"
    elif [ "$WARNINGS" -gt 0 ]; then
        echo -e "${YELLOW}[WARN] Password not recovered.${RESET}"
        echo "Predictable characteristics were detected."
    else
        echo -e "${GREEN}[PASS] No tested weakness detected.${RESET}"
    fi

    echo ""
    echo "A successful test does not guarantee security."
}

while true
do
    header

    echo "1. Run complete password audit"
    echo "2. View test dictionary"
    echo "3. View John technical output"
    echo "4. Clear test data"
    echo "0. Return to main menu"
    echo ""

    read -rp "Select an option: " choice

    header

    case "$choice" in
        1)
            run_test
            ;;
        2)
            generate_wordlist
            cat "$WORDLIST"
            ;;
        3)
            if [ -f "$LOG_FILE" ]; then
                less -FX "$LOG_FILE"
            else
                echo "No test performed."
            fi
            ;;
        4)
            rm -f "$HASH_FILE" "$WORDLIST" "$POT_FILE" "$LOG_FILE"
            echo -e "${GREEN}Test data cleared.${RESET}"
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
