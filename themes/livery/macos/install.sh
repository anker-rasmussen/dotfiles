#!/usr/bin/env bash
# LIVERY // macOS installer.
#   themes/livery/macos/install.sh [--profile=home|work] [--variant=NAME] [--bar] [--quick]
#
# variant: any file in themes/livery/variants
#          default: "work" on the work profile, "reliquary" at home.
# home: everything below; --bar also adds the SketchyBar HUD and auto-hides
#       the macOS menu bar (off by default, it changes how the Mac behaves).
# work: terminal, prompt, fastfetch, window borders, appearance, wallpapers.
#       No bar, no menu-bar changes; dark variants use the office-safe subset.
# --quick: skip Homebrew (used by "livery-mac variant NAME").
set -euo pipefail
PROFILE="${DOTFILES_PROFILE:-home}"; BAR=0; VARIANT=""; QUICK=0
for a in "$@"; do
    case "$a" in
        --profile=*) PROFILE="${a#--profile=}" ;;
        --variant=*) VARIANT="${a#--variant=}" ;;
        --bar) BAR=1 ;;
        --quick) QUICK=1 ;;
        -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
        *) echo "unknown argument: $a" >&2; exit 2 ;;
    esac
done
[ "$(uname -s)" = Darwin ] || { echo "macOS only"; exit 0; }
[ "$PROFILE" = work ] && BAR=0

# machines installed before the rename (reliquary -> livery): move state and
# wallpapers, drop the old links and LaunchAgent. Nothing happens on a fresh Mac.
for p in .config Pictures/Wallpapers; do
    if [ -d "$HOME/$p/reliquary" ] && [ ! -L "$HOME/$p/reliquary" ] && [ ! -e "$HOME/$p/livery" ]; then
        mv "$HOME/$p/reliquary" "$HOME/$p/livery"; echo "  moved   $p/reliquary -> $p/livery"
    fi
done
for l in reliquary-wallpapers reliquary-plate reliquary-mac; do
    if [ -L "$HOME/.local/bin/$l" ]; then rm "$HOME/.local/bin/$l"; fi
done
if [ -f "$HOME/Library/LaunchAgents/dev.reliquary.wallpaper.plist" ]; then
    launchctl bootout "gui/$(id -u)/dev.reliquary.wallpaper" 2>/dev/null || true
    rm -f "$HOME/Library/LaunchAgents/dev.reliquary.wallpaper.plist"
fi

if [ -z "$VARIANT" ]; then
    VARIANT="$(cat "$HOME/.config/livery/variant" 2>/dev/null || true)"
    [ -n "$VARIANT" ] || { [ "$PROFILE" = work ] && VARIANT=work || VARIANT=reliquary; }
    [ "$VARIANT" != cute ] || VARIANT=washi      # renamed
fi

MAC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME="$(cd "$MAC/.." && pwd)"
REPO="$(cd "$THEME/../.." && pwd)"
BK="$HOME/.dotfiles-backup-livery-$(date +%Y%m%d-%H%M%S)"

link() {
    local src="$1" dst="$2"
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then return; fi
    if [ -e "$dst" ] || [ -L "$dst" ]; then mkdir -p "$BK"; mv "$dst" "$BK/"; fi
    mkdir -p "$(dirname "$dst")"; ln -s "$src" "$dst"; echo "  linked  ${dst#$HOME/}"
}

[ -f "$THEME/variants/$VARIANT.sh" ] || { echo "unknown variant: $VARIANT" >&2; exit 2; }
export LC_ALL=en_US.UTF-8
echo "==> livery ($PROFILE, variant $VARIANT, bar=$BAR)"
if [ "$QUICK" = 1 ]; then
    :
elif command -v brew >/dev/null 2>&1; then
    pkgs=(jq imagemagick FelixKratz/formulae/borders)
    [ "$BAR" = 1 ] && pkgs+=(FelixKratz/formulae/sketchybar)
    brew install --quiet "${pkgs[@]}" || true
    brew install --quiet --cask font-departure-mono-nerd-font || true
else
    echo "  note: no Homebrew; install jq, imagemagick, borders and the Departure Mono Nerd Font yourself"
fi

"$THEME/bin/livery-font" "$VARIANT" || true

echo "==> render variant"
STATE="$HOME/.config/livery"; B="$STATE/build"
mkdir -p "$STATE"; echo "$VARIANT" > "$STATE/variant"; echo "$PROFILE" > "$STATE/profile"
rm -rf "$B"; "$THEME/bin/livery-render" "$VARIANT" "$B" "$THEME/tpl" "$MAC/tpl"
shader="$(set -a; . "$THEME/variants/$VARIANT.sh"; echo "$SHADER")"
font="$(set -a; . "$THEME/variants/$VARIANT.sh"; echo "$FONT")"

echo "==> terminal, prompt, fastfetch"
link "$REPO/home/.config/ghostty"       "$HOME/.config/ghostty"
link "$REPO/home/.config/starship.toml" "$HOME/.config/starship.toml"
link "$REPO/home/.config/fastfetch"     "$HOME/.config/fastfetch"
"$REPO/home/.config/fastfetch/render.sh"
{
    echo "# written by themes/livery/macos/install.sh (gitignored)"
    echo "theme = $B/ghostty-theme"
    echo "font-family = $font"
    echo "font-size = 14"
    [ "$shader" != off ] && echo "custom-shader = shaders/livery-crt.glsl"
    echo "macos-titlebar-style = hidden"
    echo "macos-option-as-alt = true"
} > "$REPO/home/.config/ghostty/local.conf"

echo "==> window borders (JankyBorders)"
mkdir -p "$HOME/.config/borders"
link "$B/bordersrc" "$HOME/.config/borders/bordersrc"; chmod +x "$B/bordersrc"
command -v brew >/dev/null 2>&1 && brew services restart borders >/dev/null 2>&1 || true

echo "==> appearance"
dark=true; case "$VARIANT" in washi|vellum) dark=false ;; esac
osascript -e "tell application \"System Events\" to tell appearance preferences to set dark mode to $dark" || true
# Claude Code's -ansi themes use the terminal palette; follow light/dark (other themes left alone)
cs="$HOME/.claude/settings.json"
if [ -f "$cs" ] && command -v jq >/dev/null 2>&1 && jq -e '.theme == "dark-ansi" or .theme == "light-ansi"' "$cs" >/dev/null; then
    t=dark-ansi; [ "$dark" = false ] && t=light-ansi
    new="$(jq --arg t "$t" '.theme = $t' "$cs")" && printf '%s\n' "$new" > "$cs"
fi
case "$VARIANT" in
    washi) defaults write -g AppleAccentColor -int 6 ;;      # pink
    work) defaults write -g AppleAccentColor -int 4 ;;      # blue
    *)    defaults write -g AppleAccentColor -int -1 ;;     # graphite
esac
acc="$(set -a; . "$THEME/variants/$VARIANT.sh"; echo "$ACCENT")"
defaults write -g AppleHighlightColor -string "$(awk -v r=$((16#${acc:0:2})) -v g=$((16#${acc:2:2})) -v b=$((16#${acc:4:2})) 'BEGIN{printf "%f %f %f Other", r/255, g/255, b/255}')"

echo "==> wallpapers"
mkdir -p "$HOME/.local/bin"
link "$THEME/bin/livery-wallpapers" "$HOME/.local/bin/livery-wallpapers"
link "$THEME/bin/livery-plate"      "$HOME/.local/bin/livery-plate"
link "$MAC/bin/livery-mac"          "$HOME/.local/bin/livery-mac"
tags=()
# work Macs: the dark variants only draw from the office-safe subset
[ "$PROFILE" = work ] && [ "$(set -a; . "$THEME/variants/$VARIANT.sh"; echo "$WALL_TAGS")" = rq ] && tags=(--tags "rq work")
"$THEME/bin/livery-wallpapers" ${tags[@]+"${tags[@]}"} "$VARIANT" || true
"$HOME/.local/bin/livery-mac" wall next || true

plist="$HOME/Library/LaunchAgents/dev.livery.wallpaper.plist"
mkdir -p "$(dirname "$plist")"
cat > "$plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>dev.livery.wallpaper</string>
  <key>ProgramArguments</key><array><string>$HOME/.local/bin/livery-mac</string><string>wall</string><string>next</string></array>
  <key>StartInterval</key><integer>1800</integer>
  <key>RunAtLoad</key><false/>
</dict></plist>
EOF
launchctl bootout "gui/$(id -u)/dev.livery.wallpaper" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$plist" 2>/dev/null || true

[ -L "$HOME/.config/sketchybar" ] && sketchybar --reload >/dev/null 2>&1 || true
if [ "$BAR" = 1 ]; then
    echo "==> SketchyBar HUD"
    link "$MAC/sketchybar" "$HOME/.config/sketchybar"
    defaults write NSGlobalDomain _HIHideMenuBar -bool true
    killall SystemUIServer 2>/dev/null || true
    brew services restart sketchybar >/dev/null 2>&1 || sketchybar --reload 2>/dev/null || true
    echo "  menu bar now auto-hides; undo: defaults write NSGlobalDomain _HIHideMenuBar -bool false"
fi

[ -d "$BK" ] && echo "replaced files moved to $BK"
echo "done. New Ghostty windows pick up the theme; restart Ghostty for the shader."
