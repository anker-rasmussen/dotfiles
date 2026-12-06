#!/usr/bin/env bash
n="$(sysctl -n hw.ncpu)"
pct="$(ps -A -o %cpu= | awk -v n="$n" '{s+=$1} END {printf "%d", s/n}')"
color=0xff63d92e; [ "$pct" -ge 90 ] && color=0xffe3241b
sketchybar --set "$NAME" label="$(printf 'CPU %02d%%' "$pct")" label.color=$color
