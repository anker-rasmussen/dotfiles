#!/usr/bin/env bash
# Symlink dotfiles into $HOME. Backs up any existing real files.
# Idempotent: re-running is safe; symlinks already pointing at us are skipped.

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
backed_up=0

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

# VS Code (OS-detected target)
case "$(uname -s)" in
    Darwin)
        vscode_user="$HOME/Library/Application Support/Code/User"
        ;;
    Linux)
        if [ -d "$HOME/.config/Code/User" ]; then
            vscode_user="$HOME/.config/Code/User"
        else
            vscode_user="$HOME/.config/Code - OSS/User"
        fi
        ;;
    *)
        echo "  skip    VS Code (unsupported OS: $(uname -s))"
        vscode_user=""
        ;;
esac
if [ -n "$vscode_user" ]; then
    mkdir -p "$vscode_user"
    link "$DOTFILES/vscode/User/settings.json" "$vscode_user/settings.json"
fi

# Render fastfetch logo for this host
"$DOTFILES/home/.config/fastfetch/render.sh"
echo "  render  ~/.config/fastfetch/logo.txt"

if [ "$backed_up" = "1" ]; then
    echo
    echo "Existing files backed up to: $BACKUP"
fi
