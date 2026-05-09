#!/usr/bin/env bash
# macos/wallpaper.sh — set the desktop wallpaper on every screen.
#
# Usage:
#   ./macos/wallpaper.sh                    # picks first image in ../wallpapers/
#   ./macos/wallpaper.sh /path/to/img.jpg   # uses an explicit path
#
# install.sh calls this on Darwin if wallpapers/ contains an image.
# Re-running is safe; macOS just re-applies the same picture.

set -euo pipefail

if [ "$(uname -s)" != "Darwin" ]; then
    echo "wallpaper.sh: macOS only (uname=$(uname -s)), skipping"
    exit 0
fi

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

img="${1:-}"
if [ -z "$img" ]; then
    img="$(find "$DOTFILES/wallpapers" -type f \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \
           -o -iname '*.heic' -o -iname '*.tiff' \) \
        2>/dev/null | sort | head -n 1 || true)"
fi

if [ -z "$img" ] || [ ! -f "$img" ]; then
    echo "  skip    wallpaper (no image in wallpapers/ — drop a file and re-run)"
    exit 0
fi

# Resolve to an absolute path so AppleScript is happy.
img="$(cd "$(dirname "$img")" && pwd)/$(basename "$img")"

osascript - "$img" <<'APPLESCRIPT'
on run argv
    set imgPath to item 1 of argv
    set imgFile to POSIX file imgPath
    tell application "System Events"
        repeat with d in (every desktop)
            set picture of d to imgFile
        end repeat
    end tell
end run
APPLESCRIPT

echo "  wallpaper  set to ${img#$HOME/}"
