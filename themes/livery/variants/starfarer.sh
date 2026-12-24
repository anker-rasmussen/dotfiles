# starfarer: a deep-space cockpit. Void black, HUD amber, holographic cyan;
# workspaces named like stars in a constellation.
LABEL='STARFARER'
BG=070a0f BG2=0c1118 BG3=141b24 LINE=24303d MUTED=7f8fa0 FG=e6edf3 HI=ffffff
ACCENT=ff9d2e ACCENT_FG=070a0f DATA=5cd6ff ALERT=ff4d4d WARN=ffd23f
ANSI='0c1118 ff5c57 7ee08a ffb347 5aa9ff c792ea 5cd6ff d5dde5 5e6e80 ff8a80 a5f0ae ffd27f 8cc4ff dcb4f5 9ae8ff ffffff'
FONT='SpaceMono Nerd Font' FONT_NF=SpaceMono FONT_SIZE=12
RADIUS=0 BORDER=1 BAR_H=32 BAR_MARGIN=0 DIM=0.14
BAR_EDGE=accent ANIM=calm ICONS=0 LOCK_SPECIMEN=0
SHADER=static SH_SCAN=0.03 SH_GRAIN=0.02 SH_VIGN=0.5 SH_CHROMA=0.0015 SH_MONO=0 SH_TINT='1.0,1.0,1.0' SH_GLOW=0.2
SIGIL='󰑣'
PROMPT_LEAD='󰑣' PROMPT_OK='›' PROMPT_ERR='×' PROMPT_VI='‹'
REC='󰑣 FLIGHT LOG'
WS_STYLE=greek
LAUNCH_TITLE='󰑣 NAV COMPUTER'
LAUNCH_PROMPT='PLOT' LAUNCH_HINT='system or station'
LAUNCH_FOOT='ENTER engage   ESC abort'
LOCK_HEAD=DOCKED LOCK_SUB='CRYOSLEEP ENGAGED'
LOCK_HINT=authorise LOCK_FAIL='ACCESS DENIED'
LOCK_CAPTION=''
NOTE_ON='Jump complete. Welcome to the system.'
WALL_TAGS='void' COVER=ly2ddy
PLATE_DARK=0 PLATE_MODE=map PLATE_STOPS='05070b 0c1d2b 1b4a5e 3fa7b8 ffb347 fff3dc' PLATE_LEVELS=0 PLATE_PIXEL=1 PLATE_DITHER=none PLATE_GLITCH=0 PLATE_HUD=cockpit
PLATE_TITLE=CONTACT PLATE_CLASS='STELLAR SURVEY // CLASS G'
PLATE_FOOT='DISTANCE 412.7 LY // UNCHARTED' PLATE_WARN='PROXIMITY ALERT' PLATE_ARCHIVE='SURVEY ARCHIVE'
LOCK_DATE='%Y.%j'
PLATE_GRAIN=0.2
PLATE_FACE='SpaceMono Nerd Font'
# layout
BAR_SKIN=console LAUNCH_SKIN=console LOCK_SKIN=console PROMPT_SKIN=lead METERS=labels WINDOW_EMPTY=''
BAR_LEFT='custom/sigil hyprland/workspaces hyprland/window' BAR_CENTER='clock' BAR_RIGHT='cpu memory temperature network battery tray custom/notify' CLOCK_FMT='%H:%M:%S'
