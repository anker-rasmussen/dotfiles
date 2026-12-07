/* {{LABEL}} // nwg-dock (rendered from linux/tpl/dock/style.css.tpl) */
window {
    background: #{{BG}};
    border: {{BORDER}}px solid #{{LINE}};
    border-top: {{BORDER}}px solid #{{ACCENT}};
    border-radius: {{RADIUS}}px;
}
#box { padding: 6px 8px; }
button, image {
    background: none;
    border: none;
    box-shadow: none;
    border-radius: {{RADIUS_HALF}}px;
}
button {
    padding: 4px;
    margin: 0 3px;
    border-bottom: 2px solid transparent;
}
button:hover { background: #{{BG3}}; border-bottom: 2px solid #{{FG}}; }
#active { border-bottom: 2px solid #{{ACCENT}}; }
button:focus { box-shadow: none; }
