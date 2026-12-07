#!/usr/bin/env bash
VOID=0xff080808; DUST=0xff77736b; ALERT=0xffe3241b; PHOSPHOR=0xff63d92e
[ -f "$HOME/.config/reliquary/build/sketchybar-colors.sh" ] && . "$HOME/.config/reliquary/build/sketchybar-colors.sh"
free="$(memory_pressure 2>/dev/null | awk -F': ' '/free percentage/{gsub("%","",$2); print $2}')"
used=$(( 100 - ${free:-100} ))
color=$PHOSPHOR; [ "$used" -ge 90 ] && color=$ALERT
sketchybar --set "$NAME" label="MEM $used%" label.color=$color
