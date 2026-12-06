#!/usr/bin/env bash
if [ "$SELECTED" = true ]; then
    sketchybar --set "$NAME" background.drawing=on label.color=0xff080808
else
    sketchybar --set "$NAME" background.drawing=off label.color=0xff77736b
fi
