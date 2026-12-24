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
    path = ~/.cache/livery/current
    color = rgba({{BG}}ff)
    blur_passes = 3
    blur_size = 6
    brightness = {{#if LOCK_SPECIMEN}}0.35{{/if}}{{#unless LOCK_SPECIMEN}}{{LOCK_DIM}}{{/unless}}
    contrast = 1.05
    noise = 0.04
}

{{> lock/LOCK_SKIN}}
