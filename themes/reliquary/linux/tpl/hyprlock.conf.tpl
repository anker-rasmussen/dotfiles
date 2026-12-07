# {{LABEL}} // hyprlock (rendered from linux/tpl/hyprlock.conf.tpl)
# Literal # inside strings is written ## (hyprlang comment escaping).

general {
    ignore_empty_input = true
    hide_cursor = true
}

auth {
    fingerprint:enabled = false
}

background {
    monitor =
    path = ~/.cache/reliquary/current
    color = rgba({{BG}}ff)
    blur_passes = {{#if LOCK_SPECIMEN}}0{{/if}}{{#unless LOCK_SPECIMEN}}2{{/unless}}
    blur_size = 6
    brightness = {{#if LOCK_SPECIMEN}}0.35{{/if}}{{#unless LOCK_SPECIMEN}}0.75{{/unless}}
    contrast = 1.05
    noise = 0.04
}

# --- header
label {
    monitor =
    text = <span background="##{{ACCENT}}" foreground="##{{ACCENT_FG}}">{{LOCK_HEAD}}</span>  <span foreground="##{{ACCENT}}">{{LOCK_SUB}}</span>
    font_family = {{FONT}}
    font_size = 14
    position = 60, -50
    halign = left
    valign = top
}

label {
    monitor =
    text = cmd[update:5000] echo "<span foreground='##{{DATA}}'>USER  $USER@$(uname -n)<br/>PWR   $(cat /sys/class/power_supply/BAT*/capacity 2>/dev/null | head -1)%<br/>UPTM  $(uptime -p | sed 's/^up //')</span>"
    font_family = {{FONT}}
    font_size = 11
    position = 60, -95
    halign = left
    valign = top
}

# --- time
label {
    monitor =
    text = cmd[update:1000] echo "$(date +%H:%M)<span foreground='##{{ACCENT}}' size='40%'> $(date +%S)</span>"
    color = rgba({{HI}}ff)
    font_family = {{FONT}}
    font_size = 110
    position = 56, 60
    halign = left
    valign = center
}

label {
    monitor =
    text = cmd[update:60000] date +"%Y.%m.%d  %A" | tr a-z A-Z
    color = rgba({{MUTED}}ff)
    font_family = {{FONT}}
    font_size = 14
    position = 64, -40
    halign = left
    valign = center
}

# --- auth
input-field {
    monitor =
    size = 380, 42
    outline_thickness = {{BORDER}}
    rounding = {{RADIUS}}
    outer_color = rgba({{ACCENT}}ff)
    inner_color = rgba({{BG}}ee)
    font_color = rgba({{FG}}ff)
    font_family = {{FONT}}
    check_color = rgba({{DATA}}ff)
    fail_color = rgba({{ALERT}}ff)
    capslock_color = rgba({{WARN}}ff)
    dots_size = 0.22
    dots_spacing = 0.35
    dots_center = false
    dots_rounding = {{RADIUS_HALF}}
    fade_on_empty = false
    placeholder_text = <span foreground="##{{MUTED}}">{{LOCK_HINT}}</span>
    fail_text = <span foreground="##{{ALERT}}">{{LOCK_FAIL}} [$ATTEMPTS]</span>
    shadow_passes = 0
    position = 60, -120
    halign = left
    valign = center
}
{{#if LOCK_SPECIMEN}}
# --- specimen (your own image at ~/.config/reliquary/specimen.png)
image {
    monitor =
    path = ~/.config/reliquary/specimen.png
    size = 760
    rounding = 0
    border_size = 1
    border_color = rgba({{ACCENT}}ff)
    position = -110, 20
    halign = right
    valign = center
}
{{/if}}
{{#if LOCK_CAPTION}}
label {
    monitor =
    text = <span foreground="##{{MUTED}}">{{LOCK_CAPTION}}</span>
    font_family = {{FONT}}
    font_size = 10
    position = -110, 50
    halign = right
    valign = bottom
}
{{/if}}
