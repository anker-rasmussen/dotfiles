// {{LABEL}} // waybar (rendered by livery-render from linux/tpl; edit the template)
// ML4W's launch.sh loads config-custom in preference to config, and its
// module toggles only ever sed the stub "config", so this file stays clean.
{
    "layer": "top",
    "position": "top",
    "height": {{BAR_H}},
    "margin": "{{BAR_MARGINS}}",
    "spacing": 0,
    "reload_style_on_change": true,

    "modules-left": [{{BAR_LEFT_JSON}}],
    "modules-center": [{{BAR_CENTER_JSON}}],
    "modules-right": [{{BAR_RIGHT_JSON}}],

    "custom/sigil": {
        "exec": "{{SIGIL_EXEC}}",
        "interval": 3600,
        "format": "{}",
        "tooltip-format": "{{LABEL}} // {{HOST_UC}}\nclick: launcher   right: next wallpaper   middle: next variant",
        "on-click": "livery launcher",
        "on-click-right": "livery wall next",
        "on-click-middle": "livery variant next"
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
        "rewrite": { "": "{{WINDOW_EMPTY}}" }
    },
    "custom/rec": {
        "exec": "echo '{{REC}}'",
        "interval": "once",
        "format": "{}",
        "tooltip": false
    },
    "clock": {
        "interval": 1,
        "format": "{{CLOCK_MARK}}{:{{CLOCK_FMT}}}{{CLOCK_MARK}}",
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
        "format": "<span color='#{{MUTED}}'>{{M_CPU}}</span> {{CPU_GRAPH}}{usage:>2}%",
        "format-icons": ["▁", "▂", "▃", "▄", "▅", "▆", "▇", "█"],
        "states": { "critical": 90 },
        "on-click": "~/.config/ml4w/settings/system-monitor.sh"
    },
    "memory": {
        "interval": 5,
        "format": "<span color='#{{MUTED}}'>{{M_MEM}}</span> {{MEM_GRAPH}}{used:0.1f}G",
        "format-icons": ["▱▱▱▱▱", "▰▱▱▱▱", "▰▰▱▱▱", "▰▰▰▱▱", "▰▰▰▰▱", "▰▰▰▰▰"],
        "states": { "critical": 90 },
        "tooltip-format": "{used:0.1f} / {total:0.1f} GiB  swap {swapUsed:0.1f}G"
    },
    "temperature": {
        "interval": 5,
        "critical-threshold": 85,
        "format": "<span color='#{{MUTED}}'>{{M_TMP}}</span> {temperatureC}°"
    },
    "network": {
        "interface": "wl*",
        "interval": 3,
        "format-wifi": "<span color='#{{MUTED}}'>{{M_NET}}</span> {signalStrength}% ↓{bandwidthDownBytes}",
        "format-ethernet": "<span color='#{{MUTED}}'>{{M_NET}}</span> ETH ↓{bandwidthDownBytes}",
        "format-disconnected": "",
        "max-length": 60,
        "tooltip-format": "{essid}  {ifname}  {ipaddr}/{cidr}\n▼ {bandwidthDownBytes}  ▲ {bandwidthUpBytes}",
        "on-click": "~/.config/ml4w/settings/networkmanager.sh"
    },
    "network#wired": {
        "interface": "en*",
        "interval": 3,
        "format-wifi": "<span color='#{{MUTED}}'>{{M_NET}}</span> {signalStrength}% ↓{bandwidthDownBytes}",
        "format-ethernet": "<span color='#{{MUTED}}'>{{M_NET}}</span> ETH ↓{bandwidthDownBytes}",
        "format-disconnected": "",
        "max-length": 60,
        "tooltip-format": "{essid}  {ifname}  {ipaddr}/{cidr}\n▼ {bandwidthDownBytes}  ▲ {bandwidthUpBytes}",
        "on-click": "~/.config/ml4w/settings/networkmanager.sh"
    },
    "pulseaudio": {
        "format": "<span color='#{{MUTED}}'>{{M_VOL}}</span> {volume:>2}",
        "format-muted": "<span color='#{{MUTED}}'>{{M_VOL}}</span> --",
        "format-bluetooth": "<span color='#{{MUTED}}'>{{M_VOL}}</span> {volume:>2}ᴮ",
        "scroll-step": 5,
        "on-click": "pavucontrol"
    },
    "backlight": {
        "format": "<span color='#{{MUTED}}'>{{M_LUM}}</span> {percent:>2}"
    },
    "battery": {
        "interval": 30,
        "states": { "warning": 30, "critical": 15 },
        "format": "<span color='#{{MUTED}}'>{{M_PWR}}</span> {{BAT_GRAPH}}{capacity}%",
        "format-charging": "<span color='#{{MUTED}}'>{{M_PWR}}</span> {{BAT_GRAPH}}+{capacity}%",
        "format-plugged": "<span color='#{{MUTED}}'>{{M_PWR}}</span> {{BAT_GRAPH}}={capacity}%",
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
            "notification": "{{MSG_ON}}", "none": "{{MSG_OFF}}",
            "dnd-notification": "{{DND_ON}}", "dnd-none": "{{DND_OFF}}",
            "inhibited-notification": "{{MSG_ON}}", "inhibited-none": "{{MSG_OFF}}",
            "dnd-inhibited-notification": "{{DND_ON}}", "dnd-inhibited-none": "{{DND_OFF}}"
        },
        "tooltip": false,
        "on-click": "swaync-client -t -sw",
        "on-click-right": "swaync-client -d -sw"
    }
}
