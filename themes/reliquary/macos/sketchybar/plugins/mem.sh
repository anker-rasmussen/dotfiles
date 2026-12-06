#!/usr/bin/env bash
free="$(memory_pressure 2>/dev/null | awk -F': ' '/free percentage/{gsub("%","",$2); print $2}')"
used=$(( 100 - ${free:-100} ))
color=0xff63d92e; [ "$used" -ge 90 ] && color=0xffe3241b
sketchybar --set "$NAME" label="MEM $used%" label.color=$color
