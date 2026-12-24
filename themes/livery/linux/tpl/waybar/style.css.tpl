/* {{LABEL}} // waybar (rendered from linux/tpl/waybar/style.css.tpl) */
* {
    font-family: "{{UI_FONT}}", "DepartureMono Nerd Font", "Symbols Nerd Font", monospace;
    font-size: {{UI_SIZE}}px;
    border: none;
    border-radius: 0;
    min-height: 0;
    box-shadow: none;
    text-shadow: none;
}

window#waybar {
    background: #{{BG}};
    color: #{{FG}};
    {{BAR_EDGE_CSS}}
    border-radius: {{RADIUS}}px;
}

tooltip {
    background: #{{BG2}};
    border: 1px solid #{{ACCENT}};
    border-radius: {{RADIUS_HALF}}px;
}
tooltip label { color: #{{FG}}; }

#custom-sigil {
    background: #{{ACCENT}};
    color: #{{ACCENT_FG}};
    padding: 0 14px 0 8px;
    margin-right: 8px;
    font-weight: bold;
    border-radius: {{RADIUS}}px 0 0 {{RADIUS}}px;
}

#workspaces { margin: 0 4px; }
#workspaces button {
    color: #{{LINE}};
    background: transparent;
    padding: 0 6px;
    margin: 3px 1px;
    border-radius: {{RADIUS_HALF}}px;
    transition: none;
}
#workspaces button:not(.empty) { color: #{{MUTED}}; }
#workspaces button.active { color: #{{BG}}; background: #{{FG}}; }
#workspaces button.urgent { color: #{{ACCENT_FG}}; background: #{{ALERT}}; }
#workspaces button:hover { color: #{{FG}}; background: #{{BG3}}; }

#window {
    color: #{{MUTED}};
    padding: 0 10px;
    margin: 4px 0;
    border-left: 1px solid #{{LINE}};
}
window#waybar.empty #window { color: #{{LINE}}; }

#custom-rec {
    color: #{{ALERT}};
    padding-right: 10px;
    animation: rq-blink 2s steps(2) infinite;
}
@keyframes rq-blink { to { color: #{{LINE}}; } }

#clock {
    color: #{{HI}};
    font-weight: bold;
    padding: 0 10px;
}

#cpu, #memory, #temperature, #network, #pulseaudio, #backlight, #battery {
    color: #{{DATA}};
    padding: 0 9px;
    margin: 5px 0;
    border-left: 1px solid #{{LINE}};
}

#cpu.critical, #memory.critical, #temperature.critical,
#network.disconnected, #pulseaudio.muted,
#battery.warning:not(.charging) {
    color: #{{ALERT}};
}
#battery.critical:not(.charging) {
    color: #{{BG}};
    background: #{{ALERT}};
    animation: rq-alarm 1s steps(2) infinite;
}
@keyframes rq-alarm { to { background: #{{BG}}; color: #{{ALERT}}; } }
#battery.charging, #battery.plugged { color: #{{FG}}; }

#tray { padding: 0 8px; }
#tray > .needs-attention { background: #{{ALERT}}; }

#custom-notify {
    color: #{{BG}};
    background: #{{FG}};
    padding: 0 10px;
    margin-left: 4px;
    border-radius: 0 {{RADIUS}}px {{RADIUS}}px 0;
}

/* --- skin: {{BAR_SKIN}} */
{{> bar/BAR_SKIN}}
