#!/usr/bin/env bash
info="$(pmset -g batt)"
pct="$(echo "$info" | grep -Eo '[0-9]+%' | head -1 | tr -d %)"
[ -z "$pct" ] && { sketchybar --set "$NAME" drawing=off; exit 0; }
sign=""; echo "$info" | grep -q 'AC Power' && sign="+"
color=0xff63d92e
[ -z "$sign" ] && [ "$pct" -le 30 ] && color=0xffe3241b
sketchybar --set "$NAME" label="PWR$sign $pct%" label.color=$color
