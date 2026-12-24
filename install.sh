#!/usr/bin/env bash
# Symlink dotfiles into $HOME. Backs up any existing real files.
# Idempotent: re-running is safe; symlinks already pointing at us are skipped.
#
# Usage:
#   ./install.sh                    # default: --profile=home
#   ./install.sh --profile=work     # work machine (no SSH fleet, web-dev casks)
#   ./install.sh --profile=home     # personal machines (Tailscale, dissertation kit)
#
# Env:
#   SKIP_BOOTSTRAP=1   skip macos/bootstrap.sh on Darwin (e.g. you manage brew yourself)
#   DOTFILES_PROFILE   alternative to --profile flag

set -euo pipefail

PROFILE="${DOTFILES_PROFILE:-home}"
for arg in "$@"; do
    case "$arg" in
        --profile=*) PROFILE="${arg#--profile=}" ;;
        -h|--help)
            sed -n '2,12p' "$0"
            exit 0
            ;;
        *)
            echo "install.sh: unknown argument: $arg" >&2
            echo "Try --help" >&2
            exit 2
            ;;
    esac
done
case "$PROFILE" in
    work|home) ;;
    *)
        echo "install.sh: unknown profile '$PROFILE' (expected: work | home)" >&2
        exit 2
        ;;
esac
echo "==> Profile: $PROFILE"

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
backed_up=0

# On macOS, run the bootstrap (Xcode CLT + Homebrew + Brewfiles) before symlinking,
# so the apps/binaries the configs reference are present. Set SKIP_BOOTSTRAP=1 to skip.
if [ "$(uname -s)" = "Darwin" ] && [ "${SKIP_BOOTSTRAP:-0}" != "1" ]; then
    "$DOTFILES/macos/bootstrap.sh" --profile="$PROFILE"
fi

link() {
    local src="$1" dst="$2"
    if [ -L "$dst" ]; then
        if [ "$(readlink "$dst")" = "$src" ]; then
            return
        fi
        rm "$dst"
    elif [ -e "$dst" ]; then
        local rel="${dst#$HOME/}"
        mkdir -p "$BACKUP/$(dirname "$rel")"
        mv "$dst" "$BACKUP/$rel"
        backed_up=1
    fi
    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
    echo "  linked  ${dst#$HOME/}"
}

# Directory-level symlinks (whole dirs we own end-to-end)
for d in alacritty btop ghostty git htop kitty nvim tmux; do
    link "$DOTFILES/home/.config/$d" "$HOME/.config/$d"
done

# fastfetch: Linux gets the kitty-image config (fastfetch-linux/), macOS the templated
# text logo (fastfetch/, rendered per host below).
if [ "$(uname -s)" = "Linux" ]; then
    link "$DOTFILES/home/.config/fastfetch-linux" "$HOME/.config/fastfetch"
else
    link "$DOTFILES/home/.config/fastfetch" "$HOME/.config/fastfetch"
fi

# File-level symlinks
link "$DOTFILES/home/.bash_profile"           "$HOME/.bash_profile"
link "$DOTFILES/home/.bash_logout"            "$HOME/.bash_logout"
link "$DOTFILES/home/.config/starship.toml"   "$HOME/.config/starship.toml"

# zsh entry points — macOS only (Linux defers .zshrc/.zprofile to ML4W).
if [ "$(uname -s)" = "Darwin" ]; then
    link "$DOTFILES/home/.zprofile" "$HOME/.zprofile"
    link "$DOTFILES/home/.zshrc"    "$HOME/.zshrc"
fi

# Identity-bearing configs — home profile only. Work machines have their own
# git identity (work email) and SSH setup; we don't want to clobber either.
if [ "$PROFILE" = "home" ]; then
    link "$DOTFILES/home/.gitconfig" "$HOME/.gitconfig"
    if [ -f "$DOTFILES/home/.ssh/config" ]; then
        link "$DOTFILES/home/.ssh/config" "$HOME/.ssh/config"
    fi
fi

# VS Code (OS-detected target). On Linux, link any of {Code, Code - OSS} that exist.
vscode_targets=()
case "$(uname -s)" in
    Darwin)
        vscode_targets+=("$HOME/Library/Application Support/Code/User")
        ;;
    Linux)
        for d in "$HOME/.config/Code/User" "$HOME/.config/Code - OSS/User"; do
            [ -d "$d" ] && vscode_targets+=("$d")
        done
        # If neither exists, default to Code - OSS so a fresh machine still gets linked.
        [ ${#vscode_targets[@]} -eq 0 ] && vscode_targets+=("$HOME/.config/Code - OSS/User")
        ;;
    *)
        echo "  skip    VS Code (unsupported OS: $(uname -s))"
        ;;
esac
for vscode_user in "${vscode_targets[@]}"; do
    mkdir -p "$vscode_user"
    link "$DOTFILES/vscode/User/settings.json" "$vscode_user/settings.json"
done

# VS Code extensions: replay common + per-profile lists via `code --install-extension`.
# Idempotent — already-current extensions are no-ops.
code_cli=""
if command -v code >/dev/null 2>&1; then
    code_cli="code"
elif command -v code-oss >/dev/null 2>&1; then
    code_cli="code-oss"
elif [ -x "/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code" ]; then
    code_cli="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
fi
if [ -n "$code_cli" ]; then
    echo "==> Installing VS Code extensions via $code_cli"
    for f in "$DOTFILES/vscode/extensions.common.txt" "$DOTFILES/vscode/extensions.$PROFILE.txt"; do
        [ -f "$f" ] || continue
        while IFS= read -r ext || [ -n "$ext" ]; do
            case "$ext" in ''|\#*) continue ;; esac
            "$code_cli" --install-extension "$ext" --force >/dev/null
            echo "  ext     $ext"
        done < "$f"
    done
else
    echo "  skip    VS Code extensions (no \`code\` CLI in PATH)"
fi

# Render fastfetch logo for this host (macOS config only; Linux uses an image logo)
if [ "$(uname -s)" != "Linux" ]; then
    "$DOTFILES/home/.config/fastfetch/render.sh"
    echo "  render  ~/.config/fastfetch/logo.txt"
fi

# macOS look: livery (themes/livery). LIVERY_BAR=1 adds the SketchyBar HUD
# on the home profile. Falls back to the plain wallpaper script if skipped.
if [ "$(uname -s)" = "Darwin" ]; then
    if [ "${SKIP_LIVERY:-${SKIP_RELIQUARY:-0}}" != "1" ]; then
        bar=(); [ "${LIVERY_BAR:-${RELIQUARY_BAR:-0}}" = "1" ] && bar=(--bar)
        "$DOTFILES/themes/livery/macos/install.sh" --profile="$PROFILE" "${bar[@]}"
    else
        "$DOTFILES/macos/wallpaper.sh"
    fi
fi

if [ "$backed_up" = "1" ]; then
    echo
    echo "Existing files backed up to: $BACKUP"
fi

# Home profile: drive the SSH-key push interactively. ssh-copy-id prompts
# for the password of each host, so this walks you through the fleet.
# Needs Tailscale up — defer with 'n' if it isn't yet.
if [ "$PROFILE" = "home" ] && [ -x "$DOTFILES/scripts/ssh-bootstrap.sh" ]; then
    echo
    read -rp "Push SSH key to the fleet now? (Tailscale must be up.) [Y/n] " ans
    case "$ans" in
        n|N|no|NO)
            echo "Skipped — run ./scripts/ssh-bootstrap.sh later."
            ;;
        *)
            "$DOTFILES/scripts/ssh-bootstrap.sh"
            ;;
    esac
fi
