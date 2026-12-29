#!/usr/bin/env bash
set -euo pipefail

# Replaced by Nix module with the actual path
CLAUDE_BINARY="@CLAUDE@"
CONTAINERS_CONF="@CONTAINERS_CONF@"

HOME="$(realpath "$HOME")"
export HOME

PROJECT="$(pwd -P)"

if [[ "$PROJECT" == "/" || "$HOME/" == "$PROJECT"/* ]]; then
    echo "Refusing to run Claude from HOME or one of its parents." >&2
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

userns_cmd=()
namespaces=(--unshare-user --disable-userns)
container_binds=()
claude_cmd=("$CLAUDE_BINARY")
if [[ -t 0 && -n "$(find "$MOUNT" -maxdepth 3 \( -name Dockerfile -o -name Containerfile -o -name 'compose.y*ml' -o -name 'docker-compose.y*ml' \) -print -quit 2>/dev/null)" ]]; then
    read -rp "Container files found. Give Claude access to podman? [y/N] " answer || answer=""
    if [[ "$answer" =~ ^[Yy] ]]; then
        # Claude runs as root of a private user namespace (still $USER on disk) so podman gets the full subuid range
        userns_cmd=(unshare --user --map-root-user --map-auto pasta --config-net --netns-only --quiet --tcp-ports none --udp-ports none --)
        namespaces=(--cap-add ALL)
        STORE="$HOME/.local/share/claude-containers"
        mkdir -p "$STORE/tmp"
        container_binds=(
            --ro-bind /sys /sys
            --ro-bind "$CONTAINERS_CONF" /etc/containers
            --bind "$STORE" /var/lib/containers
            --bind "$STORE/tmp" /var/tmp
            --setenv DOCKER_HOST unix:///run/podman/podman.sock
            --setenv DOCKER_BUILDKIT 0
        )
        # Without systemd, podman never schedules healthchecks itself (compose --wait would hang)
        # shellcheck disable=SC2016
        claude_cmd=(sh -c '
            podman system service --time=0 >/dev/null 2>&1 &
            while sleep 2; do podman ps -q | xargs -r -n1 podman healthcheck run >/dev/null 2>&1; done &
            exec "$@"' sh "$CLAUDE_BINARY")
    fi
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

# Git runs commands from these, so a sandboxed session could plant some that run outside
git_binds=()
if [[ -f "$MOUNT/.git/config" ]]; then
    mkdir -p "$MOUNT/.git/hooks"
    git_binds=(--bind "$MOUNT/.git" "$MOUNT/.git") # A mount point can't be moved aside and replaced
    for path in "$MOUNT/.git/hooks" "$MOUNT/.git/config"; do
        git_binds+=(--ro-bind "$path" "$path")
    done
fi

etc_binds=()
for file in passwd group hosts resolv.conf nsswitch.conf localtime ssl nix; do
    etc_binds+=(--ro-bind-try "/etc/$file" "/etc/$file")
done

exec "${userns_cmd[@]}" bwrap \
    --unshare-ipc --unshare-pid --unshare-uts --unshare-cgroup-try \
    "${namespaces[@]}" \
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
    "${container_binds[@]}" \
    --bind "$MOUNT" "$MOUNT" \
    "${git_binds[@]}" \
    --chdir "$PROJECT" \
    -- "${claude_cmd[@]}" "$@"
