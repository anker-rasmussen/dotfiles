#!/usr/bin/env bash
vol="${INFO:-$(osascript -e 'output volume of (get volume settings)')}"
muted="$(osascript -e 'output muted of (get volume settings)')"
if [ "$muted" = true ] || [ "$vol" = 0 ]; then
    sketchybar --set "$NAME" label="VOL MUTE" label.color=0xffe3241b
else
    sketchybar --set "$NAME" label="$(printf 'VOL %02d' "$vol")" label.color=0xff63d92e
fi
