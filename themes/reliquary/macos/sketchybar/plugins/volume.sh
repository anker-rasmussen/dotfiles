#!/usr/bin/env bash
VOID=0xff080808; DUST=0xff77736b; ALERT=0xffe3241b; PHOSPHOR=0xff63d92e
[ -f "$HOME/.config/reliquary/build/sketchybar-colors.sh" ] && . "$HOME/.config/reliquary/build/sketchybar-colors.sh"
vol="${INFO:-$(osascript -e 'output volume of (get volume settings)')}"
muted="$(osascript -e 'output muted of (get volume settings)')"
if [ "$muted" = true ] || [ "$vol" = 0 ]; then
    sketchybar --set "$NAME" label="VOL MUTE" label.color=$ALERT
else
    sketchybar --set "$NAME" label="$(printf 'VOL %02d' "$vol")" label.color=$PHOSPHOR
fi
