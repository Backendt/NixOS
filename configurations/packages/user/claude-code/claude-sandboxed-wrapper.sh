#!/usr/bin/env bash
set -euo pipefail

# Replaced by Nix module with the actual path
FIREJAIL_PROFILE="@PROFILE@"
CLAUDE_BINARY="@CLAUDE@"

HOME="$(realpath "$HOME")"
export HOME

PROJECT="$(pwd -P)"

if [[ "$PROJECT" == "/" || "$PROJECT" == "$HOME" ]]; then
    echo "Refusing to run Claude from / or HOME." >&2
    exit 1
fi

FIREJAIL="$(command -v firejail)"
if [[ -x /run/wrappers/bin/firejail ]]; then
    FIREJAIL=/run/wrappers/bin/firejail
fi

resolved_path=""
IFS=: read -ra path_entries <<< "$PATH"
for entry in "${path_entries[@]}"; do
    entry="$(readlink -e "$entry")" || continue
    resolved_path+="${resolved_path:+:}$entry"
done
export PATH="$resolved_path"

exec "$FIREJAIL" \
    --profile="$FIREJAIL_PROFILE" \
    --whitelist="$PROJECT" \
    -- \
    "$CLAUDE_BINARY" "$@"
