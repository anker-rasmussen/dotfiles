#!/usr/bin/env bash
VOID=0xff080808; DUST=0xff77736b; ALERT=0xffe3241b; PHOSPHOR=0xff63d92e
[ -f "$HOME/.config/reliquary/build/sketchybar-colors.sh" ] && . "$HOME/.config/reliquary/build/sketchybar-colors.sh"
n="$(sysctl -n hw.ncpu)"
pct="$(ps -A -o %cpu= | awk -v n="$n" '{s+=$1} END {printf "%d", s/n}')"
color=$PHOSPHOR; [ "$pct" -ge 90 ] && color=$ALERT
sketchybar --set "$NAME" label="$(printf 'CPU %02d%%' "$pct")" label.color=$color
