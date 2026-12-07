#!/usr/bin/env bash
VOID=0xff080808; DUST=0xff77736b; ALERT=0xffe3241b; PHOSPHOR=0xff63d92e
[ -f "$HOME/.config/reliquary/build/sketchybar-colors.sh" ] && . "$HOME/.config/reliquary/build/sketchybar-colors.sh"
if [ "$SELECTED" = true ]; then
    sketchybar --set "$NAME" background.drawing=on label.color=$VOID
else
    sketchybar --set "$NAME" background.drawing=off label.color=$DUST
fi
