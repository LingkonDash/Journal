#!/usr/bin/env bash
set -Eeuo pipefail

# Configuration
RECIPIENT="lingkondashtrade@gmail.com"

# Locate Git repository
ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || {
    echo "Error: Not inside your journal repository."
    exit 1
}
cd "$ROOT"

# Date information (yesterday, since entries are written after midnight)
read -r YEAR MONTH_NUM MONTH DAY TODAY < <(
    date -d "yesterday" "+%Y %m %B %d %Y-%m-%d"
)

# Month prefix for filename hint (e.g. D30, J01, F14)
case "$MONTH_NUM" in
    01) PREFIX="J" ;;
    02) PREFIX="F" ;;
    03) PREFIX="M" ;;
    04) PREFIX="A" ;;
    05) PREFIX="M" ;;
    06) PREFIX="J" ;;
    07) PREFIX="J" ;;
    08) PREFIX="A" ;;
    09) PREFIX="S" ;;
    10) PREFIX="O" ;;
    11) PREFIX="N" ;;
    12) PREFIX="D" ;;
    *)
        echo "Error: Unexpected month number: $MONTH_NUM"
        exit 1
        ;;
esac

# Ask for filename
echo
read -rp "Journal filename (e.g. ${PREFIX}${DAY}): " NAME

# Validate filename
if [[ ! "$NAME" =~ ^[A-Za-z0-9_-]+$ ]]; then
    echo "Invalid filename. Use letters, numbers, _ or - only."
    exit 1
fi

# File locations
DIR="Entries/$YEAR/$MONTH"
PLAIN="$DIR/$NAME.md"
ENCRYPTED="$PLAIN.gpg"
TEST="$DIR/test.md"

# Check GPG key
if ! gpg --list-keys "$RECIPIENT" >/dev/null 2>&1; then
    echo "Error: GPG public key not found."
    exit 1
fi

# Prevent overwriting existing files
if [[ -e "$PLAIN" || -e "$ENCRYPTED" || -e "$TEST" ]]; then
    echo "Error: One of the required files already exists."
    echo "Check: $PLAIN, $ENCRYPTED, $TEST"
    exit 1
fi

mkdir -p "$DIR"

# Create journal template
cat > "$PLAIN" <<EOF
# $MONTH $DAY, $YEAR — [One-line headline about the day]
EOF

# Cleanup verification file if script exits unexpectedly
cleanup() {
    if [[ -f "$TEST" ]]; then
        rm -f -- "$TEST"
    fi
}
trap cleanup EXIT

# Editing and review loop
while true; do

    echo
    echo "Opening journal: $PLAIN"
    nano "$PLAIN"

    if [[ ! -s "$PLAIN" ]]; then
        echo "Error: Journal is empty."
        exit 1
    fi

    echo
    echo "========================================"
    echo "             JOURNAL REVIEW"
    echo "========================================"
    cat -- "$PLAIN"
    echo
    echo "========================================"

    while true; do
        read -rp "Is everything correct? [y/n]: " ANSWER
        case "$ANSWER" in
            [Yy])
                break 2
                ;;
            [Nn])
                echo "Reopening journal for editing..."
                break
                ;;
            *)
                echo "Please enter y or n."
                ;;
        esac
    done

done

# Encryption
echo
echo "Encrypting journal..."

gpg --output "$ENCRYPTED" \
    --encrypt \
    --recipient "$RECIPIENT" \
    "$PLAIN"

echo "Encrypted file created."

# Decryption verification
echo
echo "Decrypting to temporary test.md..."

gpg --yes --quiet \
    --output "$TEST" \
    --decrypt "$ENCRYPTED"

echo "Comparing original and decrypted files..."

if cmp -s "$PLAIN" "$TEST"; then

    echo
    echo "SUCCESS: Encryption verified."

    # Remove plaintext files
    rm -- "$TEST"
    rm -- "$PLAIN"

    echo
    echo "========================================"
    echo "       JOURNAL ENCRYPTION COMPLETE"
    echo "========================================"
    echo "Encrypted file: $ENCRYPTED"
    echo "Verification: PASSED"
    echo "Plaintext: Deleted"
    echo
    echo "Git operations are now in your hands."
    echo "Run: git status"
    echo "========================================"

else
    echo
    echo "ERROR: Verification failed!"
    echo "Original journal preserved."
    echo "Encrypted file preserved for inspection."
    echo "Verification file will be removed."
    exit 1
fi
