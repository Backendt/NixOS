#!/usr/bin/env bash
set -euo pipefail

# Replaced by Nix module with the actual path
CLAUDE_BINARY="@CLAUDE@"

HOME="$(realpath "$HOME")"
export HOME

PROJECT="$(pwd -P)"

if [[ "$PROJECT" == "/" || "$PROJECT" == "$HOME" ]]; then
    echo "Refusing to run Claude from / or HOME." >&2
    exit 1
fi

MOUNT="$PROJECT"
repo="$(git -C "$PROJECT" rev-parse --show-toplevel 2>/dev/null)" || repo=""
if [[ -n "$repo" && "$repo" != "$PROJECT" && "$repo" != "$HOME" ]]; then
    answer=""
    if [[ -t 0 ]]; then
        read -rp "Mount the whole git repository $repo? [Y/n] " answer || answer=""
    fi
    [[ "$answer" =~ ^[Nn] ]] || MOUNT="$repo"
fi

resolved_path=""
IFS=: read -ra path_entries <<< "$PATH"
for entry in "${path_entries[@]}"; do
    entry="$(readlink -e "$entry")" || continue
    resolved_path+="${resolved_path:+:}$entry"
done
export PATH="$resolved_path"

CLAUDE_DIRS=("$HOME/.claude" "$HOME/.cache/claude" "$HOME/.cache/claude-cli-nodejs" "$HOME/.local/state/claude")
mkdir -p "${CLAUDE_DIRS[@]}"
claude_binds=()
for dir in "${CLAUDE_DIRS[@]}"; do
    claude_binds+=(--bind "$dir" "$dir")
done

etc_binds=()
for file in passwd group hosts resolv.conf nsswitch.conf localtime ssl nix; do
    etc_binds+=(--ro-bind-try "/etc/$file" "/etc/$file")
done

exec bwrap \
    --unshare-all --unshare-user --share-net \
    --disable-userns \
    --die-with-parent \
    --hostname claude-sandbox \
    --ro-bind /nix /nix \
    --ro-bind /bin /bin \
    --ro-bind /usr/bin/env /usr/bin/env \
    --ro-bind /etc/static /etc/static \
    "${etc_binds[@]}" \
    --symlink "$(readlink -e /run/current-system)" /run/current-system \
    --proc /proc \
    --dev /dev \
    --tmpfs /tmp \
    --perms 0700 --tmpfs "/run/user/$(id -u)" \
    --tmpfs "$HOME" \
    "${claude_binds[@]}" \
    --bind-try "$HOME/.claude.json" "$HOME/.claude.json" \
    --bind "$MOUNT" "$MOUNT" \
    --chdir "$PROJECT" \
    -- "$CLAUDE_BINARY" "$@"
