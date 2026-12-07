// {{LABEL}} // waybar (rendered by reliquary-render from linux/tpl; edit the template)
// ML4W's launch.sh loads config-custom in preference to config, and its
// module toggles only ever sed the stub "config", so this file stays clean.
{
    "layer": "top",
    "position": "top",
    "height": {{BAR_H}},
    "margin": "{{BAR_MARGINS}}",
    "spacing": 0,
    "reload_style_on_change": true,

    "modules-left": ["custom/sigil", "hyprland/workspaces", "hyprland/window"],
    "modules-center": [{{#if REC}}"custom/rec", {{/if}}"clock"],
    "modules-right": ["cpu", "memory", "temperature", "network", "pulseaudio", "backlight", "battery", "tray", "custom/notify"],

    "custom/sigil": {
        "exec": "echo '{{SIGIL}}'",
        "interval": "once",
        "format": "{}",
        "tooltip-format": "{{LABEL}} // {{HOST_UC}}\nclick: launcher   right: next wallpaper   middle: next variant",
        "on-click": "reliquary launcher",
        "on-click-right": "reliquary wall next",
        "on-click-middle": "reliquary variant next"
    },
    "hyprland/workspaces": {
        "format": "{icon}",
        "format-icons": { {{WS_ICONS}} },
        "persistent-workspaces": { "*": 5 },
        "on-scroll-up": "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e+1\" })'",
        "on-scroll-down": "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e-1\" })'"
    },
    "hyprland/window": {
        "format": "{}",
        "max-length": 54,
        "separate-outputs": true,
        "rewrite": { "": "{{#if ICONS}}desktop{{/if}}{{#unless ICONS}}NO SUBJECT{{/unless}}" }
    },
    "custom/rec": {
        "exec": "echo '{{REC}}'",
        "interval": "once",
        "format": "{}",
        "tooltip": false
    },
    "clock": {
        "interval": 1,
        "format": "{:%H:%M:%S}",
        "format-alt": "{:%Y.%m.%d  %a}",
        "tooltip-format": "<tt>{calendar}</tt>",
        "calendar": {
            "mode": "month",
            "format": {
                "months": "<span color='#{{ACCENT}}'><b>{}</b></span>",
                "days": "<span color='#{{FG}}'>{}</span>",
                "weekdays": "<span color='#{{MUTED}}'>{}</span>",
                "today": "<span color='#{{ACCENT_FG}}' background='#{{ACCENT}}'><b>{}</b></span>"
            }
        }
    },
    "cpu": {
        "interval": 2,
        "format": "<span color='#{{MUTED}}'>CPU</span> {icon0}{icon1}{icon2}{icon3}{icon4}{icon5}{icon6}{icon7} {usage:>2}%",
        "format-icons": ["▁", "▂", "▃", "▄", "▅", "▆", "▇", "█"],
        "states": { "critical": 90 },
        "on-click": "~/.config/ml4w/settings/system-monitor.sh"
    },
    "memory": {
        "interval": 5,
        "format": "<span color='#{{MUTED}}'>MEM</span> {icon} {used:0.1f}G",
        "format-icons": ["▱▱▱▱▱", "▰▱▱▱▱", "▰▰▱▱▱", "▰▰▰▱▱", "▰▰▰▰▱", "▰▰▰▰▰"],
        "states": { "critical": 90 },
        "tooltip-format": "{used:0.1f} / {total:0.1f} GiB  swap {swapUsed:0.1f}G"
    },
    "temperature": {
        "interval": 5,
        "critical-threshold": 85,
        "format": "<span color='#{{MUTED}}'>TMP</span> {temperatureC}°"
    },
    "network": {
        "interval": 3,
        "format-wifi": "<span color='#{{MUTED}}'>NET</span> {signalStrength}% ↓{bandwidthDownBytes}",
        "format-ethernet": "<span color='#{{MUTED}}'>NET</span> ETH ↓{bandwidthDownBytes}",
        "format-disconnected": "<span color='#{{MUTED}}'>NET</span> ----",
        "max-length": 24,
        "tooltip-format": "{essid}  {ifname}  {ipaddr}/{cidr}\n▼ {bandwidthDownBytes}  ▲ {bandwidthUpBytes}",
        "on-click": "~/.config/ml4w/settings/networkmanager.sh"
    },
    "pulseaudio": {
        "format": "<span color='#{{MUTED}}'>VOL</span> {volume:>2}",
        "format-muted": "<span color='#{{MUTED}}'>VOL</span> --",
        "format-bluetooth": "<span color='#{{MUTED}}'>VOL</span> {volume:>2}ᴮ",
        "scroll-step": 5,
        "on-click": "pavucontrol"
    },
    "backlight": {
        "format": "<span color='#{{MUTED}}'>LUM</span> {percent:>2}"
    },
    "battery": {
        "interval": 30,
        "states": { "warning": 30, "critical": 15 },
        "format": "<span color='#{{MUTED}}'>PWR</span> {icon} {capacity}%",
        "format-charging": "<span color='#{{MUTED}}'>PWR</span> {icon} +{capacity}%",
        "format-plugged": "<span color='#{{MUTED}}'>PWR</span> {icon} ={capacity}%",
        "format-icons": ["[▯▯▯▯▯]", "[▮▯▯▯▯]", "[▮▮▯▯▯]", "[▮▮▮▯▯]", "[▮▮▮▮▯]", "[▮▮▮▮▮]"],
        "tooltip-format": "{timeTo}  {power:0.1f}W"
    },
    "tray": {
        "icon-size": 14,
        "spacing": 8
    },
    "custom/notify": {
        "exec": "swaync-client -swb",
        "return-type": "json",
        "escape": true,
        "format": "{icon}",
        "format-icons": {
            "notification": "MSG ●", "none": "MSG ○",
            "dnd-notification": "DND ●", "dnd-none": "DND ○",
            "inhibited-notification": "MSG ●", "inhibited-none": "MSG ○",
            "dnd-inhibited-notification": "DND ●", "dnd-inhibited-none": "DND ○"
        },
        "tooltip": false,
        "on-click": "swaync-client -t -sw",
        "on-click-right": "swaync-client -d -sw"
    }
}
