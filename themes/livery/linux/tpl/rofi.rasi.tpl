/* {{LABEL}} // rofi launcher (rendered from linux/tpl/rofi.rasi.tpl) */
configuration {
    modi: "drun,run,window";
    show-icons: {{#if LAUNCH_ICONS}}true{{/if}}{{#unless LAUNCH_ICONS}}false{{/unless}};
    icon-theme: "Papirus-Dark";
    display-drun: "{{LAUNCH_PROMPT}}";
    display-run: "EXEC";
    display-window: "WIN";
    drun-display-format: "{name}";
    window-format: "{c} :: {t}";
    hover-select: true;
    me-select-entry: "";
    me-accept-entry: "MousePrimary";
    kb-cancel: "Escape";
}

* {
    bg: #{{BG}};
    bg2: #{{BG2}};
    bg3: #{{BG3}};
    line: #{{LINE}};
    muted: #{{MUTED}};
    fg: #{{FG}};
    accent: #{{ACCENT}};
    accentfg: #{{ACCENT_FG}};
    data: #{{DATA}};
    alert: #{{ALERT}};

    font: "{{UI_FONT}} {{LAUNCH_SIZE}}";
    background-color: transparent;
    text-color: @fg;
    margin: 0;
    padding: 0;
    spacing: 0;
}

window {
    width: 760px;
    background-color: @bg;
    border: {{BORDER}}px;
    border-color: @accent;
    border-radius: {{RADIUS}}px;
    location: center;
}

mainbox { children: [ header, inputbar, body, footer ]; }

header {
    expand: false;
    orientation: horizontal;
    background-color: @accent;
    padding: 6px 12px;
    children: [ textbox-title, textbox-host ];
}
textbox-title { content: "{{LAUNCH_TITLE}}"; text-color: @accentfg; expand: true; }
textbox-host  { content: "{{LABEL}} // {{HOST_UC}}"; text-color: @accentfg; expand: false; }

inputbar {
    expand: false;
    padding: 12px;
    spacing: 10px;
    border: 0 0 1px 0;
    border-color: @line;
    children: [ prompt, textbox-sep, entry, num-filtered-rows, textbox-slash, num-rows ];
}
prompt { text-color: @data; }
textbox-sep { expand: false; content: ">"; text-color: @accent; }
entry { placeholder: "{{LAUNCH_HINT}}"; placeholder-color: @muted; cursor: text; }
num-filtered-rows, num-rows, textbox-slash { expand: false; text-color: @muted; }
textbox-slash { content: "/"; }

body {
    orientation: horizontal;
    children: [ listview, dossier ];
}
listview {
    lines: 12;
    columns: 1;
    fixed-height: true;
    scrollbar: false;
    padding: 8px 0;
}
dossier {
    expand: false;
    width: 180px;
    padding: 10px 12px;
    border: 0 0 0 1px;
    border-color: @line;
    background-color: @bg2;
    children: [ textbox-side ];
}
textbox-side {
    expand: true;
    vertical-align: 0;
    content: "{{#if ICONS}}tips\n\nshift+del\n  forget entry\n\nctrl+tab\n  next mode{{/if}}{{#unless ICONS}}SESSION\n  OPERATOR\n\nCLEARANCE\n  LEVEL 0\n\nAUDIT\n  ENABLED{{/unless}}";
    text-color: @muted;
}
mode-switcher { expand: false; orientation: vertical; spacing: 4px; }
button { expand: false; }
button { padding: 3px 8px; text-color: @muted; border-radius: {{RADIUS_HALF}}px; }
button selected { background-color: @bg3; text-color: @fg; }

element {
    padding: 5px 12px;
    spacing: 10px;
    border-radius: {{RADIUS_HALF}}px;
    margin: 0 6px;
    children: [ {{#if LAUNCH_ICONS}}element-icon, {{/if}}element-text ];
}
element-icon { size: 18px; }
element-text { text-color: inherit; vertical-align: 0.5; }
element normal.normal, element alternate.normal { text-color: @muted; }
element normal.urgent, element alternate.urgent { text-color: @alert; }
element normal.active, element alternate.active { text-color: @data; }
element selected.normal { background-color: @fg; text-color: @bg; }
element selected.urgent { background-color: @alert; text-color: @bg; }
element selected.active { background-color: @data; text-color: @bg; }

footer {
    expand: false;
    orientation: horizontal;
    padding: 6px 12px;
    border: 1px 0 0 0;
    border-color: @line;
    children: [ textbox-foot ];
}
textbox-foot { content: "{{LAUNCH_FOOT}}"; text-color: @muted; }

/* --- skin: {{LAUNCH_SKIN}} */
{{> rofi/LAUNCH_SKIN}}
