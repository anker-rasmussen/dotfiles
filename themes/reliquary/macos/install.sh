#!/usr/bin/env bash
# RELIQUARY // macOS installer.
#   themes/reliquary/macos/install.sh [--profile=home|work] [--bar]
#
# home: everything below; --bar also adds the SketchyBar HUD and auto-hides
#       the macOS menu bar (off by default, it changes how the Mac behaves).
# work: terminal, prompt, fastfetch, window borders, dark appearance and the
#       office-safe wallpaper subset. No bar, no menu-bar changes.
set -euo pipefail
PROFILE="${DOTFILES_PROFILE:-home}"; BAR=0
for a in "$@"; do
    case "$a" in
        --profile=*) PROFILE="${a#--profile=}" ;;
        --bar) BAR=1 ;;
        -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
        *) echo "unknown argument: $a" >&2; exit 2 ;;
    esac
done
[ "$(uname -s)" = Darwin ] || { echo "macOS only"; exit 0; }
[ "$PROFILE" = work ] && BAR=0

MAC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME="$(cd "$MAC/.." && pwd)"
REPO="$(cd "$THEME/../.." && pwd)"
BK="$HOME/.dotfiles-backup-reliquary-$(date +%Y%m%d-%H%M%S)"

link() {
    local src="$1" dst="$2"
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then return; fi
    if [ -e "$dst" ] || [ -L "$dst" ]; then mkdir -p "$BK"; mv "$dst" "$BK/"; fi
    mkdir -p "$(dirname "$dst")"; ln -s "$src" "$dst"; echo "  linked  ${dst#$HOME/}"
}

echo "==> reliquary ($PROFILE${BAR:+, bar=$BAR})"
if command -v brew >/dev/null 2>&1; then
    pkgs=(jq imagemagick FelixKratz/formulae/borders)
    [ "$BAR" = 1 ] && pkgs+=(FelixKratz/formulae/sketchybar)
    brew install --quiet "${pkgs[@]}" || true
    brew install --quiet --cask font-departure-mono-nerd-font || true
else
    echo "  note: no Homebrew; install jq, imagemagick, borders and the Departure Mono Nerd Font yourself"
fi

echo "==> terminal, prompt, fastfetch"
link "$REPO/home/.config/ghostty"       "$HOME/.config/ghostty"
link "$REPO/home/.config/starship.toml" "$HOME/.config/starship.toml"
link "$REPO/home/.config/fastfetch"     "$HOME/.config/fastfetch"
"$REPO/home/.config/fastfetch/render.sh"
cat > "$REPO/home/.config/ghostty/local.conf" <<'EOF'
# written by themes/reliquary/macos/install.sh (gitignored)
font-size = 14
custom-shader = shaders/reliquary-crt.glsl
macos-titlebar-style = hidden
macos-option-as-alt = true
EOF

echo "==> window borders (JankyBorders)"
mkdir -p "$HOME/.config/borders"
link "$MAC/bordersrc" "$HOME/.config/borders/bordersrc"
command -v brew >/dev/null 2>&1 && brew services restart borders >/dev/null 2>&1 || true

echo "==> appearance: dark, graphite accent, red highlight"
osascript -e 'tell application "System Events" to tell appearance preferences to set dark mode to true' || true
defaults write -g AppleAccentColor -int -1
defaults write -g AppleHighlightColor -string "0.890196 0.141176 0.105882 Other"

echo "==> wallpapers"
mkdir -p "$HOME/.local/bin"
link "$THEME/bin/reliquary-wallpapers" "$HOME/.local/bin/reliquary-wallpapers"
link "$MAC/bin/reliquary-mac"          "$HOME/.local/bin/reliquary-mac"
if [ "$PROFILE" = work ]; then
    RELIQUARY_WALLPAPERS="$HOME/Pictures/Wallpapers/reliquary-work" "$THEME/bin/reliquary-wallpapers" --work || true
    echo work > "$HOME/.config/reliquary-profile"
else
    "$THEME/bin/reliquary-wallpapers" || true
    echo home > "$HOME/.config/reliquary-profile"
fi
"$HOME/.local/bin/reliquary-mac" wall next || true

plist="$HOME/Library/LaunchAgents/dev.reliquary.wallpaper.plist"
mkdir -p "$(dirname "$plist")"
cat > "$plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>dev.reliquary.wallpaper</string>
  <key>ProgramArguments</key><array><string>$HOME/.local/bin/reliquary-mac</string><string>wall</string><string>next</string></array>
  <key>StartInterval</key><integer>1800</integer>
  <key>RunAtLoad</key><false/>
</dict></plist>
EOF
launchctl bootout "gui/$(id -u)/dev.reliquary.wallpaper" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$plist" 2>/dev/null || true

if [ "$BAR" = 1 ]; then
    echo "==> SketchyBar HUD"
    link "$MAC/sketchybar" "$HOME/.config/sketchybar"
    defaults write NSGlobalDomain _HIHideMenuBar -bool true
    killall SystemUIServer 2>/dev/null || true
    brew services restart sketchybar >/dev/null 2>&1 || true
    echo "  menu bar now auto-hides; undo: defaults write NSGlobalDomain _HIHideMenuBar -bool false"
fi

[ -d "$BK" ] && echo "replaced files moved to $BK"
echo "done. New Ghostty windows pick up the theme; restart Ghostty for the shader."
