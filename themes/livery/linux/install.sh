#!/usr/bin/env bash
# LIVERY // Hyprland + ML4W installer (fieldcom). Variants: livery variant list.
# Links the theme into ~/.config, installs the font, pins matugen, then runs
# "livery on". Re-runnable. Everything it replaces is copied to
# ~/.local/share/rice-backup-livery-<date>/ first.
set -euo pipefail
LIN="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME="$(cd "$LIN/.." && pwd)"
REPO="$(cd "$THEME/../.." && pwd)"
BK="$HOME/.local/share/rice-backup-livery-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BK"

backup() { [ -e "$1" ] || [ -L "$1" ] || return 0; mkdir -p "$BK/$(dirname "${1#$HOME/}")"; cp -a "$1" "$BK/${1#$HOME/}"; }
link() {
    local src="$1" dst="$2"
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then return; fi
    backup "$dst"; rm -rf "$dst"; mkdir -p "$(dirname "$dst")"; ln -s "$src" "$dst"
    echo "  linked  ${dst#$HOME/}"
}

# --- machines installed before the rename (reliquary -> livery) -----------------
# Moves state, cache and wallpapers, drops the old links and units, and points the
# hooks this installer once wrote at the new name. Does nothing on a fresh machine.
mvdir() { if [ -d "$1" ] && [ ! -L "$1" ] && [ ! -e "$2" ]; then mv "$1" "$2"; echo "  moved   ${1#$HOME/} -> ${2#$HOME/}"; fi; }
fix() { local f="$1"; shift; [ -f "$f" ] && grep -q reliquary "$f" || return 0; backup "$f"; sed -i "$@" "$f"; echo "  updated ${f#$HOME/}"; }
if [ -e "$HOME/.config/reliquary" ] || [ -L "$HOME/.local/bin/reliquary" ] || [ -L "$HOME/.config/hypr/reliquary" ]; then
    echo "==> migrating from reliquary"
    systemctl --user disable --now reliquary-wallpaper.timer >/dev/null 2>&1 || true
    rm -f "$HOME/.config/systemd/user/reliquary-wallpaper.service" "$HOME/.config/systemd/user/reliquary-wallpaper.timer"
    mvdir "$HOME/.config/reliquary"            "$HOME/.config/livery"
    mvdir "$HOME/.cache/reliquary"             "$HOME/.cache/livery"
    mvdir "$HOME/Pictures/Wallpapers/reliquary" "$HOME/Pictures/Wallpapers/livery"
    for l in .local/bin/reliquary .local/bin/reliquary-wallpapers .local/bin/reliquary-plate \
             .config/hypr/reliquary .config/nwg-dock-hyprland/themes/reliquary; do
        if [ -L "$HOME/$l" ]; then rm "$HOME/$l"; fi
    done
    if [ -d "$HOME/.config/waybar/themes/reliquary" ]; then
        backup "$HOME/.config/waybar/themes/reliquary"; rm -rf "$HOME/.config/waybar/themes/reliquary"
    fi
    rm -f "$HOME/.config/btop/themes/reliquary.theme"
    fix "$HOME/.config/btop/btop.conf"            -e 's/^color_theme = "reliquary"/color_theme = "livery"/'
    fix "$HOME/.config/ghostty/local.conf"        -e '/^# >>> reliquary/,/^# <<< reliquary/d'
    fix "$HOME/.config/hypr/custom.lua"           -e 's|^-- RELIQUARY (themes/reliquary|-- LIVERY (themes/livery|' -e 's|pcall(require, "reliquary.init")|pcall(require, "livery.init")|'
    fix "$HOME/.config/hypr/hypridle.conf"        -e 's|/\.local/bin/reliquary lock|/.local/bin/livery lock|'
    fix "$HOME/.config/swaync/style.css"          -e 's|/\.config/reliquary/build/swaync\.css|/.config/livery/build/swaync.css|'
    fix "$HOME/.config/bashrc/custom/20-customization" -e 's|\.config/reliquary/|.config/livery/|g' -e 's|# reliquary$|# livery|'
    fix "$HOME/.config/ml4w/settings/waybar-theme.sh" -e 's|^/reliquary;/reliquary$|/livery;/livery|'
    fix "$HOME/.config/ml4w/settings/dock-theme"  -e 's|^reliquary$|livery|'
    for f in "$HOME/.config/ml4w/settings/wallpaper-folder" "$HOME"/.config/livery/prev-*; do
        fix "$f" -e 's|/Pictures/Wallpapers/reliquary/|/Pictures/Wallpapers/livery/|g' -e 's|/Pictures/Wallpapers/reliquary$|/Pictures/Wallpapers/livery|'
    done
fi

echo "==> font: Departure Mono Nerd Font"
if ! fc-list | grep -qi "DepartureMono Nerd"; then
    d="$HOME/.local/share/fonts/DepartureMono"; mkdir -p "$d"
    tmp="$(mktemp -d)"
    curl -fsSL -o "$tmp/f.zip" https://github.com/ryanoasis/nerd-fonts/releases/latest/download/DepartureMono.zip
    unzip -oq "$tmp/f.zip" -d "$d"; rm -rf "$tmp"; fc-cache -f "$d" >/dev/null
fi

echo "==> links"
link "$LIN"                                   "$HOME/.config/hypr/livery"
link "$REPO/home/.config/ghostty"             "$HOME/.config/ghostty"
link "$REPO/home/.config/starship.toml"       "$HOME/.config/starship.toml"
link "$REPO/home/.config/fastfetch"           "$HOME/.config/fastfetch"
"$REPO/home/.config/fastfetch/render.sh"
mkdir -p "$HOME/.local/bin"
link "$LIN/bin/livery"                     "$HOME/.local/bin/livery"
link "$THEME/bin/livery-wallpapers"        "$HOME/.local/bin/livery-wallpapers"
link "$THEME/bin/livery-plate"             "$HOME/.local/bin/livery-plate"
B="$HOME/.config/livery/build"              # rendered by "livery on" for the active variant

# waybar: real dir so ML4W's module toggles sed the stub, not the repo
wb="$HOME/.config/waybar/themes/livery"
mkdir -p "$wb"
[ -f "$wb/config" ] || echo '{}' > "$wb/config"
link "$B/waybar/config-custom"   "$wb/config-custom"
link "$B/waybar/style.css"       "$wb/style.css"
link "$LIN/waybar/config.sh"     "$wb/config.sh"

# dock theme
[ -d "$HOME/.config/nwg-dock-hyprland/themes" ] && link "$B/dock" "$HOME/.config/nwg-dock-hyprland/themes/livery"

# swaync: append our overrides after ML4W's theme import
sw="$HOME/.config/swaync/style.css"
if [ -f "$sw" ] && ! grep -q 'livery/build/swaync.css' "$sw"; then
    backup "$sw"
    sed -i '/livery\/swaync.css/d' "$sw"
    printf '\n@import url("file://%s/.config/livery/build/swaync.css");\n' "$HOME" >> "$sw"
fi

# hypr: load the layer last; route idle lock through livery
cl="$HOME/.config/hypr/custom.lua"
if ! grep -q 'livery.init' "$cl" 2>/dev/null; then
    backup "$cl"
    printf '\n-- LIVERY (themes/livery in the dotfiles repo); inert unless active\npcall(require, "livery.init")\n' >> "$cl"
fi
hi="$HOME/.config/hypr/hypridle.conf"
if [ -f "$hi" ] && ! grep -q 'livery lock' "$hi"; then
    backup "$hi"
    sed -i 's|^\(\s*lock_cmd\s*=\s*\).*|\1$HOME/.local/bin/livery lock|' "$hi"
    sed -i "s|\$HOME|$HOME|" "$hi"
fi

# prompt: starship while active, oh-my-posh otherwise (ML4W custom override)
src="$HOME/.config/bashrc/20-customization"; dst="$HOME/.config/bashrc/custom/20-customization"
if [ -f "$src" ] && ! grep -q livery "$dst" 2>/dev/null; then
    mkdir -p "$(dirname "$dst")"; [ -f "$dst" ] && backup "$dst" || cp "$src" "$dst"
    python3 - "$dst" <<'PY'
import re, sys
p = sys.argv[1]; s = open(p).read()
pat = re.compile(r'^(eval "\$\(oh-my-posh init bash[^\n]*)$', re.M)
s = pat.sub(lambda m: 'if [ -e "$HOME/.config/livery/active" ] && command -v starship >/dev/null; then  # livery\n    export STARSHIP_CONFIG="$HOME/.config/livery/build/starship.toml"\n    eval "$(starship init bash)"\nelse\n    ' + m.group(1) + '\nfi', s, count=1)
open(p, "w").write(s)
PY
fi

# older installs: make the starship branch use the rendered per-variant config
if grep -q '# livery' "$dst" 2>/dev/null && ! grep -q STARSHIP_CONFIG "$dst"; then
    sed -i '/# livery$/a\    export STARSHIP_CONFIG="$HOME/.config/livery/build/starship.toml"' "$dst"
fi

# matugen shim
if [ -f "$HOME/.local/bin/matugen" ] && [ ! -L "$HOME/.local/bin/matugen" ]; then
    mv "$HOME/.local/bin/matugen" "$HOME/.local/bin/matugen.real"
fi
link "$LIN/bin/matugen" "$HOME/.local/bin/matugen"

# waypaper shim: ML4W's monitor listener restores waypaper's picture at login
if [ -x /usr/bin/waypaper ]; then link "$LIN/bin/waypaper" "$HOME/.local/bin/waypaper"; fi

echo "==> wallpapers"
# older installs kept fitted originals at the top level; they become plate sources
W="$HOME/Pictures/Wallpapers/livery"; mkdir -p "$W/src"
find "$W" -maxdepth 1 -type f -name 'wh-*' -exec mv -n {} "$W/src/" \;
# plates for the active variant are rendered by "livery on" (and on each variant switch)

echo "==> wallpaper rotation timer"
mkdir -p "$HOME/.config/systemd/user"
link "$LIN/systemd/livery-wallpaper.service" "$HOME/.config/systemd/user/livery-wallpaper.service"
link "$LIN/systemd/livery-wallpaper.timer"   "$HOME/.config/systemd/user/livery-wallpaper.timer"
systemctl --user daemon-reload
systemctl --user enable --now livery-wallpaper.timer >/dev/null 2>&1 || true

[ -f "$HOME/.config/livery/specimen.png" ] || echo "  note: drop your hero image at ~/.config/livery/specimen.png for the lock screen"

echo "==> activating"
"$HOME/.local/bin/livery" on

# login screen: root-owned, so it needs sudo once, and again when its code changes
if command -v sddm >/dev/null; then
    echo "==> login screen"
    T=/usr/share/sddm/themes/livery
    if cmp -s "$LIN/greeter/Main.qml" "$T/Main.qml" && cmp -s "$LIN/greeter/Keyboard.qml" "$T/Keyboard.qml"; then
        echo "  already installed"
    elif ! { [ -t 0 ] && sudo "$LIN/greeter/install.sh"; }; then
        echo "  not installed; run: sudo $LIN/greeter/install.sh"
    fi
fi
echo "backup: $BK"
