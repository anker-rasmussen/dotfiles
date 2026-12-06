#!/usr/bin/env bash
# RELIQUARY // Hyprland + ML4W installer (fieldcom).
# Links the theme into ~/.config, installs the font, pins matugen, then runs
# "reliquary on". Re-runnable. Everything it replaces is copied to
# ~/.local/share/rice-backup-reliquary-<date>/ first.
set -euo pipefail
LIN="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME="$(cd "$LIN/.." && pwd)"
REPO="$(cd "$THEME/../.." && pwd)"
BK="$HOME/.local/share/rice-backup-reliquary-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BK"

backup() { [ -e "$1" ] || [ -L "$1" ] || return 0; mkdir -p "$BK/$(dirname "${1#$HOME/}")"; cp -a "$1" "$BK/${1#$HOME/}"; }
link() {
    local src="$1" dst="$2"
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then return; fi
    backup "$dst"; rm -rf "$dst"; mkdir -p "$(dirname "$dst")"; ln -s "$src" "$dst"
    echo "  linked  ${dst#$HOME/}"
}

echo "==> font: Departure Mono Nerd Font"
if ! fc-list | grep -qi "DepartureMono Nerd"; then
    d="$HOME/.local/share/fonts/DepartureMono"; mkdir -p "$d"
    tmp="$(mktemp -d)"
    curl -fsSL -o "$tmp/f.zip" https://github.com/ryanoasis/nerd-fonts/releases/latest/download/DepartureMono.zip
    unzip -oq "$tmp/f.zip" -d "$d"; rm -rf "$tmp"; fc-cache -f "$d" >/dev/null
fi

echo "==> links"
link "$LIN"                                   "$HOME/.config/hypr/reliquary"
link "$REPO/home/.config/ghostty"             "$HOME/.config/ghostty"
link "$REPO/home/.config/starship.toml"       "$HOME/.config/starship.toml"
link "$REPO/home/.config/fastfetch"           "$HOME/.config/fastfetch"
"$REPO/home/.config/fastfetch/render.sh"
mkdir -p "$HOME/.local/bin"
link "$LIN/bin/reliquary"                     "$HOME/.local/bin/reliquary"
link "$THEME/bin/reliquary-wallpapers"        "$HOME/.local/bin/reliquary-wallpapers"

# waybar: real dir so ML4W's module toggles sed the stub, not the repo
wb="$HOME/.config/waybar/themes/reliquary"
mkdir -p "$wb"
[ -f "$wb/config" ] || echo '{}' > "$wb/config"
link "$LIN/waybar/config-custom" "$wb/config-custom"
link "$LIN/waybar/style.css"     "$wb/style.css"
link "$LIN/waybar/config.sh"     "$wb/config.sh"

# dock theme
[ -d "$HOME/.config/nwg-dock-hyprland/themes" ] && link "$LIN/dock" "$HOME/.config/nwg-dock-hyprland/themes/reliquary"

# swaync: append our overrides after ML4W's theme import
sw="$HOME/.config/swaync/style.css"
if [ -f "$sw" ] && ! grep -q reliquary "$sw"; then
    backup "$sw"
    printf '\n@import url("file://%s/.config/hypr/reliquary/swaync.css");\n' "$HOME" >> "$sw"
fi

# hypr: load the layer last; route idle lock through reliquary
cl="$HOME/.config/hypr/custom.lua"
if ! grep -q 'reliquary.init' "$cl" 2>/dev/null; then
    backup "$cl"
    printf '\n-- RELIQUARY (themes/reliquary in the dotfiles repo); inert unless active\npcall(require, "reliquary.init")\n' >> "$cl"
fi
hi="$HOME/.config/hypr/hypridle.conf"
if [ -f "$hi" ] && ! grep -q 'reliquary lock' "$hi"; then
    backup "$hi"
    sed -i 's|^\(\s*lock_cmd\s*=\s*\).*|\1$HOME/.local/bin/reliquary lock|' "$hi"
    sed -i "s|\$HOME|$HOME|" "$hi"
fi

# prompt: starship while active, oh-my-posh otherwise (ML4W custom override)
src="$HOME/.config/bashrc/20-customization"; dst="$HOME/.config/bashrc/custom/20-customization"
if [ -f "$src" ] && ! grep -q reliquary "$dst" 2>/dev/null; then
    mkdir -p "$(dirname "$dst")"; [ -f "$dst" ] && backup "$dst" || cp "$src" "$dst"
    python3 - "$dst" <<'PY'
import re, sys
p = sys.argv[1]; s = open(p).read()
pat = re.compile(r'^(eval "\$\(oh-my-posh init bash[^\n]*)$', re.M)
s = pat.sub(lambda m: 'if [ -e "$HOME/.config/reliquary/active" ] && command -v starship >/dev/null; then  # reliquary\n    eval "$(starship init bash)"\nelse\n    ' + m.group(1) + '\nfi', s, count=1)
open(p, "w").write(s)
PY
fi

# matugen shim
if [ -f "$HOME/.local/bin/matugen" ] && [ ! -L "$HOME/.local/bin/matugen" ]; then
    mv "$HOME/.local/bin/matugen" "$HOME/.local/bin/matugen.real"
fi
link "$LIN/bin/matugen" "$HOME/.local/bin/matugen"

echo "==> wallpapers"
"$THEME/bin/reliquary-wallpapers" || echo "  (wallpaper fetch failed; re-run reliquary-wallpapers later)"

echo "==> wallpaper rotation timer"
mkdir -p "$HOME/.config/systemd/user"
link "$LIN/systemd/reliquary-wallpaper.service" "$HOME/.config/systemd/user/reliquary-wallpaper.service"
link "$LIN/systemd/reliquary-wallpaper.timer"   "$HOME/.config/systemd/user/reliquary-wallpaper.timer"
systemctl --user daemon-reload
systemctl --user enable --now reliquary-wallpaper.timer >/dev/null 2>&1 || true

[ -f "$HOME/.config/reliquary/specimen.png" ] || echo "  note: drop your hero image at ~/.config/reliquary/specimen.png for the lock screen"

echo "==> activating"
"$HOME/.local/bin/reliquary" on
echo "backup: $BK"
