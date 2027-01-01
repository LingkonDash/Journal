#!/usr/bin/env bash
# Decrypt one entry into the project root: J01.md.gpg -> J01.md
set -Eeuo pipefail
umask 077

cd "$(dirname "${BASH_SOURCE[0]}")"
ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || {
    echo "Error: Not inside your journal repository."
    exit 1
}
cd "$ROOT"
export GPG_TTY="${GPG_TTY:-$(tty || true)}"

INPUT="${1:-}"
if [[ -z "$INPUT" ]]; then
    read -rp "Entry path (e.g. 2026/December/D31): " INPUT
fi

# Accept the path with or without .md or .md.gpg
BASE="${INPUT%.gpg}"
BASE="${BASE%.md}"
FILE="$BASE.md.gpg"

# The Entries/ prefix is optional
if [[ ! -f "$FILE" && -f "Entries/$FILE" ]]; then
    FILE="Entries/$FILE"
fi

if [[ -z "$BASE" || ! -f "$FILE" ]]; then
    echo "Error: Entry not found: $INPUT"
    echo "Use a path like 2026/December/D31"
    exit 1
fi

NAME="$(basename -- "$FILE" .md.gpg)"

OUT="$ROOT/$NAME.md"
if [[ -e "$OUT" ]]; then
    read -rp "$NAME.md already exists. Overwrite? [y/N]: " ANSWER
    [[ "$ANSWER" =~ ^[Yy]$ ]] || { echo "Cancelled."; exit 0; }
fi

gpg --quiet --yes --output "$OUT" --decrypt "$FILE"

echo "Done: $FILE -> $NAME.md"
echo "Warning: $NAME.md is NOT encrypted. Delete it when finished."
