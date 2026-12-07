/* {{LABEL}} // swaync overrides, imported after ML4W's glass theme.
   Selectors mirror glass's own so these win on order, not on luck. */
* { font-family: "{{FONT}}", "DepartureMono Nerd Font", monospace; font-weight: normal; }

.floating-notifications.background .notification-row .notification-background .notification,
.control-center .notification-row .notification-background .notification {
    background: #{{BG2}};
    border: {{BORDER}}px solid #{{LINE}};
    border-left: 3px solid #{{ACCENT}};
    border-radius: {{RADIUS}}px;
    box-shadow: none;
    margin: 6px 12px 6px 6px;
}
.floating-notifications.background .notification-row .notification-background .notification.critical,
.control-center .notification-row .notification-background .notification.critical {
    background: #{{BG3}};
    border: 1px solid #{{ALERT}};
    border-left: 3px solid #{{ALERT}};
    border-radius: {{RADIUS}}px;
    box-shadow: none;
}
.floating-notifications.background .notification-row .notification-background .notification .notification-content,
.control-center .notification-row .notification-background .notification .notification-content {
    padding: 8px 10px;
}
.notification-content .summary, .summary { color: #{{HI}}; font-weight: bold; }
.notification-content .time, .time { color: #{{DATA}}; }
.notification-content .body, .body { color: #{{MUTED}}; }
.notification-content .app-name, .app-name { color: #{{ACCENT}}; }

.floating-notifications.background .notification-row .notification-background .notification > *:last-child > * .notification-action,
.control-center .notification-row .notification-background .notification > *:last-child > * .notification-action {
    border-radius: {{RADIUS_HALF}}px;
    background: #{{BG3}};
    color: #{{FG}};
    border: 1px solid #{{LINE}};
}

.floating-notifications.background .notification-row .notification-background .close-button,
.control-center .notification-row .notification-background .close-button {
    background: #{{ACCENT}};
    color: #{{ACCENT_FG}};
    border-radius: {{RADIUS_HALF}}px;
    box-shadow: none;
}

.control-center {
    background: #{{BG}};
    border: {{BORDER}}px solid #{{ACCENT}};
    border-radius: {{RADIUS}}px;
    box-shadow: none;
    color: #{{FG}};
}
.widget-title { color: #{{ACCENT}}; }
.widget-title button { border-radius: {{RADIUS_HALF}}px; background: #{{BG3}}; color: #{{FG}}; border: 1px solid #{{LINE}}; }
.widget-title button:hover { background: #{{ACCENT}}; color: #{{ACCENT_FG}}; }
.widget-dnd { color: #{{DATA}}; }
.widget-dnd > switch { border-radius: {{RADIUS}}px; background: #{{BG3}}; border: 1px solid #{{LINE}}; }
.widget-dnd > switch:checked { background: #{{ACCENT}}; }
.widget-dnd > switch slider, .widget-dnd > switch:checked slider, .widget-dnd > switch:hover slider { border-radius: {{RADIUS}}px; background: #{{FG}}; }
.widget-buttons-grid button { border-radius: {{RADIUS_HALF}}px; background: #{{BG2}}; border: 1px solid #{{LINE}}; }
.widget-buttons-grid button.toggle:checked { background: #{{FG}}; }
.widget-buttons-grid button.toggle:checked label { color: #{{BG}}; }
.widget-volume, .widget-backlight, .widget-mpris, .widget-mpris-player { border-radius: {{RADIUS}}px; background: #{{BG2}}; color: #{{DATA}}; }
.widget-backlight trough, .widget-volume trough { border-radius: {{RADIUS}}px; background: #{{LINE}}; }
.widget-backlight trough highlight, .widget-volume trough highlight, trough highlight { border-radius: {{RADIUS}}px; background: #{{DATA}}; }
