#!/bin/bash
# {{LABEL}} // JankyBorders (rendered from themes/reliquary/macos/tpl/bordersrc.tpl)
options=(
    style={{#if RADIUS}}round{{/if}}{{#unless RADIUS}}square{{/unless}}
    width={{BORDER}}.0
    hidpi=on
    active_color=0xff{{ACCENT}}
    inactive_color=0xff{{LINE}}
)
borders "${options[@]}"
