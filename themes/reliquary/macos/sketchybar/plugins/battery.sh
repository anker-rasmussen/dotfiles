#!/usr/bin/env bash
VOID=0xff080808; DUST=0xff77736b; ALERT=0xffe3241b; PHOSPHOR=0xff63d92e
[ -f "$HOME/.config/reliquary/build/sketchybar-colors.sh" ] && . "$HOME/.config/reliquary/build/sketchybar-colors.sh"
info="$(pmset -g batt)"
pct="$(echo "$info" | grep -Eo '[0-9]+%' | head -1 | tr -d %)"
[ -z "$pct" ] && { sketchybar --set "$NAME" drawing=off; exit 0; }
sign=""; echo "$info" | grep -q 'AC Power' && sign="+"
color=$PHOSPHOR
[ -z "$sign" ] && [ "$pct" -le 30 ] && color=$ALERT
sketchybar --set "$NAME" label="PWR$sign $pct%" label.color=$color
