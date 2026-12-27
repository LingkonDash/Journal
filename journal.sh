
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

# Ask for filename
echo
read -rp "Journal filename (e.g. D28): " NAME

# Validate filename
if [[ ! "$NAME" =~ ^[A-Za-z0-9_-]+$ ]]; then
    echo "Invalid filename. Use letters, numbers, _ or - only."
    exit 1
fi

# Date information
YEAR="$(date +%Y)"
MONTH="$(date +%B)"
TODAY="$(date +%Y-%m-%d)"
WEEKDAY="$(date +%A)"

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
# Daily Journal — $TODAY ($WEEKDAY)

### 1. What happened today?
-

### 2. What did I accomplish?
-

### 3. What did I learn?
-

### 4. What was on my mind?


### 5. One thought to reflect on
**Today's question:**


### 6. Tomorrow
- Main priority:
- One thing to avoid:

---

**Today's rating:** /10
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

    echo
    echo "========================================"
    echo "             JOURNAL REVIEW"
    echo "========================================"
    cat -- "$PLAIN"
    echo
    echo "========================================"

    read -rp "Is everything correct? [y/n]: " ANSWER

    case "$ANSWER" in
        [Yy])
            break
            ;;
        [Nn])
            echo "Reopening journal for editing..."
            ;;
        *)
            echo "Please enter y or n."
            ;;
    esac

done

# Check that journal isn't empty
if [[ ! -s "$PLAIN" ]]; then
    echo "Error: Journal is empty."
    exit 1
fi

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
