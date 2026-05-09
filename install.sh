#!/usr/bin/env bash
# Symlink dotfiles into $HOME. Backs up any existing real files.
# Idempotent: re-running is safe; symlinks already pointing at us are skipped.

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
backed_up=0

# On macOS, run the bootstrap (Xcode CLT + Homebrew + Brewfile) before symlinking,
# so the apps/binaries the configs reference are present. Set SKIP_BOOTSTRAP=1 to skip.
if [ "$(uname -s)" = "Darwin" ] && [ "${SKIP_BOOTSTRAP:-0}" != "1" ]; then
    "$DOTFILES/macos/bootstrap.sh"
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
for d in alacritty fastfetch ghostty git htop nvim; do
    link "$DOTFILES/home/.config/$d" "$HOME/.config/$d"
done

# File-level symlinks
link "$DOTFILES/home/.bash_profile"           "$HOME/.bash_profile"
link "$DOTFILES/home/.bash_logout"            "$HOME/.bash_logout"
link "$DOTFILES/home/.gitconfig"              "$HOME/.gitconfig"
link "$DOTFILES/home/.config/starship.toml"   "$HOME/.config/starship.toml"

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

# VS Code extensions: replay vscode/extensions.txt via the `code` CLI.
# Idempotent — `code --install-extension` is a no-op if the version is current.
code_cli=""
if command -v code >/dev/null 2>&1; then
    code_cli="code"
elif command -v code-oss >/dev/null 2>&1; then
    code_cli="code-oss"
elif [ -x "/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code" ]; then
    code_cli="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
fi
if [ -n "$code_cli" ] && [ -f "$DOTFILES/vscode/extensions.txt" ]; then
    echo "==> Installing VS Code extensions via $code_cli"
    while IFS= read -r ext || [ -n "$ext" ]; do
        case "$ext" in ''|\#*) continue ;; esac
        "$code_cli" --install-extension "$ext" --force >/dev/null
        echo "  ext     $ext"
    done < "$DOTFILES/vscode/extensions.txt"
elif [ -f "$DOTFILES/vscode/extensions.txt" ]; then
    echo "  skip    VS Code extensions (no \`code\` CLI in PATH)"
fi

# Render fastfetch logo for this host
"$DOTFILES/home/.config/fastfetch/render.sh"
echo "  render  ~/.config/fastfetch/logo.txt"

# macOS wallpaper (no-op if wallpapers/ is empty)
if [ "$(uname -s)" = "Darwin" ]; then
    "$DOTFILES/macos/wallpaper.sh"
fi

if [ "$backed_up" = "1" ]; then
    echo
    echo "Existing files backed up to: $BACKUP"
fi
