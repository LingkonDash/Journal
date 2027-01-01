#!/usr/bin/env bash
# Decrypt every journal entry into journal.zip in the project root.
set -Eeuo pipefail
umask 077

cd "$(dirname "${BASH_SOURCE[0]}")"
ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || {
    echo "Error: Not inside your journal repository."
    exit 1
}
cd "$ROOT"
export GPG_TTY="${GPG_TTY:-$(tty || true)}"

for cmd in gpg zip; do
    command -v "$cmd" >/dev/null || { echo "Error: '$cmd' is not installed."; exit 1; }
done

# Folders that may hold encrypted files
DIRS=()
for d in Entries Reflections Attachments; do
    [[ -d "$d" ]] && DIRS+=("$d")
done

FILES=()
if (( ${#DIRS[@]} )); then
    mapfile -d '' FILES < <(find "${DIRS[@]}" -type f -name "*.gpg" -print0 | sort -z)
fi

if (( ${#FILES[@]} == 0 )); then
    echo "Error: No .gpg files found."
    exit 1
fi

# Decrypt into a temporary folder that is always removed
TMP="$(mktemp -d)"
trap 'rm -rf -- "$TMP"' EXIT

for file in "${FILES[@]}"; do
    out="$TMP/files/${file%.gpg}"
    mkdir -p "$(dirname "$out")"
    echo "Decrypting: $file"
    gpg --quiet --output "$out" --decrypt "$file"
done

# Build a fresh archive, then replace any old one
(cd "$TMP/files" && zip -qr "$TMP/journal.zip" .)
mv -f -- "$TMP/journal.zip" "$ROOT/journal.zip"

echo
echo "Done: ${#FILES[@]} file(s) decrypted into $ROOT/journal.zip"
echo "Warning: journal.zip is NOT encrypted. Delete it when finished."
