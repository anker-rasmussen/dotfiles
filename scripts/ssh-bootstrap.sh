#!/usr/bin/env bash
# scripts/ssh-bootstrap.sh — push your SSH public key to every concrete
# Host entry in ~/.ssh/config, so password-less login works on a fresh
# machine. Run this once after install.sh on a home profile, with
# Tailscale already up so the fleet hostnames resolve.
#
# Idempotent: ssh-copy-id is a no-op when the key is already in the
# target's authorized_keys.
#
# Usage:
#   ./scripts/ssh-bootstrap.sh                 # interactive
#   ./scripts/ssh-bootstrap.sh --dry-run       # just list hosts
#   ./scripts/ssh-bootstrap.sh -i ~/.ssh/foo   # use a non-default key

set -euo pipefail

KEY="$HOME/.ssh/id_ed25519"
DRY_RUN=0
for arg in "$@"; do
    case "$arg" in
        --dry-run|-n) DRY_RUN=1 ;;
        -i)           shift; KEY="${1:?-i needs a path}" ;;
        -i=*)         KEY="${arg#-i=}" ;;
        -h|--help)    sed -n '2,15p' "$0"; exit 0 ;;
        *)            echo "ssh-bootstrap.sh: unknown arg: $arg" >&2; exit 2 ;;
    esac
done

if [ ! -f "$HOME/.ssh/config" ]; then
    echo "ssh-bootstrap.sh: no ~/.ssh/config (run ./install.sh --profile=home first)" >&2
    exit 1
fi

# Pull explicit Host entries; skip wildcards (Host *) and globs.
hosts=()
while IFS= read -r host; do
    [ -n "$host" ] && hosts+=("$host")
done < <(awk '/^[Hh]ost / { for (i=2; i<=NF; i++) if ($i !~ /[*?!]/) print $i }' "$HOME/.ssh/config")

if [ "${#hosts[@]}" -eq 0 ]; then
    echo "ssh-bootstrap.sh: no concrete Host entries in ~/.ssh/config — nothing to do."
    exit 0
fi

echo "==> Hosts: ${hosts[*]}"

if [ "$DRY_RUN" = "1" ]; then
    echo "(dry run — not connecting)"
    exit 0
fi

# Generate a key pair if none exists yet.
if [ ! -f "$KEY" ]; then
    echo
    echo "No key at $KEY."
    read -rp "Generate ed25519 keypair now? [y/N] " ans
    case "$ans" in
        y|Y|yes|YES)
            mkdir -p "$(dirname "$KEY")"
            chmod 700 "$(dirname "$KEY")"
            ssh-keygen -t ed25519 -f "$KEY" \
                -C "$(whoami)@$(hostname -s 2>/dev/null || hostname)"
            ;;
        *)
            echo "Aborting — generate a key first or pass an existing one with -i." >&2
            exit 1
            ;;
    esac
fi

echo
fail=()
for h in "${hosts[@]}"; do
    echo "---- $h ----"
    if ssh-copy-id -i "$KEY.pub" -o StrictHostKeyChecking=accept-new "$h"; then
        echo "  ok  $h"
    else
        echo "  FAIL  $h (skipping; check Tailscale + reachability)"
        fail+=("$h")
    fi
    echo
done

if [ "${#fail[@]}" -gt 0 ]; then
    echo "Failed: ${fail[*]}"
    echo "Re-run after addressing reachability — ssh-copy-id is idempotent."
    exit 1
fi

echo "Done. Try: ssh ${hosts[0]} 'echo hi from \$(hostname)'"
