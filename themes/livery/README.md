# livery

A desktop theme family. One variant file generates everything (bar, launcher, lock screen, prompt, terminal colours, wallpaper), and each variant is laid out around its own idea rather than being a recolour of the flagship. That flagship, `reliquary`, is cybernetic occultism; the system shared its name until it was renamed livery.

| variant | idea | bar / launcher / lock | wallpapers |
|---|---|---|---|
| `reliquary` | classified terminal guarding an artificial deity: black, bone, signal red, phosphor green | full instrument bar, dossier launcher, specimen lock | `rq` pool, dithered plates, the only one with the full HUD overlay |
| `phosphor` | glass teletype: one green, IBM 3270 face, no decoration | a line of text, `READY >`, a login prompt | `crt` pool (old computers, code, wireframes), green dither, status line at the foot |
| `ossuary` | altarpiece: candle-black, bone, gold, set in a serif | roman numerals and ✠ clock, centred litany, bare lock | `nave` pool (cathedrals, gilt, bone), double-ruled frame with the year |
| `washi` | stickers in a pastel diary | floating pills, hearts for workspaces, soft card | `cute` pool, pastel wash, diary labels |
| `work` | nobody should notice it: graphite, Noto Sans | quiet bar, spotlight launcher, plain clock | `calm` pool, smooth duotone, no overlay |
| `nocturne` | midnight ink and moonlight | near-empty bar; the centre glyph is tonight's real moon phase | `night` pool, film grain, no overlay |
| `vellum` | a printed book: warm paper, iron-gall ink, oxblood rubric (goes light) | folio-style bar in words, two-column index, a title page | `etching` pool, tipped in as captioned figures |
| `blueprint` | a cyanotype drawing sheet | ruled cells, a schedule of tools, title-block lock | `draft` pool (schematics, bridges, engines) inside a zoned border with a title block |
| `orchid` | dark plum and dusty rose, after dark | one floating rounded slab, soft card | `flora` pool, film grain, no overlay |
| `foundry` | heavy plant: charcoal and molten orange, Martian Mono | chunky bar on a hazard edge, oversized clock | `forge` pool, molten dither, stamped heat number |
| `afterburner` | synthwave dusk over the flight line | text straight on the sky, callsign workspaces, full-screen launcher | `jet` pool, sunset gradient, film grain |
| `starfarer` | deep-space cockpit: void black, HUD amber, holographic cyan | console bar, Greek-letter workspaces, nav computer | `void` pool, heading tape and target reticle |

Fonts: every variant names its terminal face (`FONT`) and optionally a separate one for bar, launcher and lock (`UI_FONT`). `FONT_NF` lists the Nerd Fonts release zips they come from; `bin/livery-font` fetches those the first time a variant is switched on, unless the families are already installed (Linux and macOS).

## How it fits together
- `variants/<name>.sh`: palette, 16 ANSI colours, shape (radius, border), motion, shader knobs, every user-facing string, wallpaper tags and plate settings. Add a variant by copying one.
  Rules: window gaps are not themed (your Hyprland config owns them). The screen shader is texture only (scanlines, grain, vignette, glow). Keep `SH_MONO=0` and `SH_TINT='1.0,1.0,1.0'`: colour belongs in the palette (bar, borders, launcher, terminal ANSI, wallpaper), never as a cast over app content like Firefox.
  Terminal colours must be legible: `bin/livery-contrast [VARIANT]` checks WCAG contrast against `BG` (4.5:1 for text colours, `FG` and `MUTED`; 3:1 for colour 8) and the renderer warns when a variant fails. Ghostty also gets `minimum-contrast = 3` for colours apps hard-code, and Claude Code's `dark-ansi`/`light-ansi` theme follows the variant.
- `bin/livery-render VARIANT OUT TPLDIR...`: fills `{{KEY}}` templates (`{{#if KEY}}…{{/if}}` for optional parts, `{{> surface/KEY}}` to pull in a skin).
  - `tpl/`: shared (Ghostty theme, starship prompt, btop theme)
  - `linux/tpl/`: waybar, rofi, swaync, nwg-dock, hyprlock, screen shader, Hyprland vars
  - `macos/tpl/`: JankyBorders, SketchyBar colours
- `skins/<surface>/<name>`: the layouts. `bar`, `rofi`, `lock` and `prompt` are chosen by `BAR_SKIN`, `LAUNCH_SKIN`, `LOCK_SKIN` and `PROMPT_SKIN` (default `terminal`); `plate` holds wallpaper overlays, chosen by `PLATE_HUD`. Other layout keys: `BAR_LEFT`/`BAR_CENTER`/`BAR_RIGHT` (waybar modules), `METERS` (`labels`, `icons` or `words`), `CLOCK_FMT`, `CLOCK_MARK`, `SIGIL_EXEC`.
- `bin/livery-moon [-n]`: tonight's moon phase as a glyph (`-n` adds the name).
- `wallpapers.txt`: wallhaven ids with tags (`rq`, `work` = office-safe subset of rq, `cute`, `calm`, `jet`, `void`, `night`, `etching`, `flora`, `forge`, `crt`, `nave`, `draft`; an id can carry several). Every variant has 50. Only ids are committed; the art stays with the artists.
- `bin/livery-wallpapers [--tags "..."] [--force] VARIANT [WxH]`: fetches originals once into `~/Pictures/Wallpapers/livery/src/` and renders plates into `…/livery/<variant>/`, several at once. Plates are redone when the settings that shape them change, and dropped when their picture leaves the variant's pool. Keep your own images there under any name not starting `wh-`; they are left alone and join the rotation.
- `bin/livery-covers`: the picker's swatch cards (`COVER=<id>` in a variant picks the picture).
- `bin/livery-plate IN OUT [WxH] [LABEL]`: the plate itself: cover-fit, gradient map (`map`) or pastel wash (`tint`), ordered dither at a coarse pixel pitch, optional film grain (`PLATE_GRAIN`), then an overlay (`full`, `cute`, `none` or a file in `skins/plate/`).
- `home/.config/starship.toml` and `home/.config/ghostty/themes/reliquary` are the reliquary variant render, kept in the repo for machines without the theme.

## Linux: Hyprland + ML4W (fieldcom)
```bash
themes/livery/linux/install.sh          # links, font, matugen shim, then "livery on"
livery variant [NAME|next|pick|list]     # SUPER+SHIFT+V picks; middle-click the bar sigil cycles
livery on | off | status                 # off hands colours back to ML4W/matugen
livery shader default|off|static|live|cycle   # SUPER+SHIFT+G; live redraws every frame (battery)
livery wall next                         # SUPER+SHIFT+W; also every 30 min (livery-wallpaper.timer)
livery plates [--force]                  # (re)render this variant's plates
```
- Rendered config lives in `~/.config/livery/build/`; waybar's and the dock's theme dirs, swaync's import, the starship config and a managed block in `~/.config/ghostty/local.conf` all point there. btop gets `~/.config/btop/themes/livery.theme` and `color_theme = "livery"` (the previous value is restored on `off`; open btop windows reload live).
- Switching between variants reloads waybar in place; wallpaper work happens in the background, cover picture first, and out-of-date plates refresh themselves.
- `linux/init.lua` is required last from `~/.config/hypr/custom.lua` and is inert unless `~/.config/livery/active` exists.
- `linux/bin/waypaper`: shim for ML4W's monitor listener, which runs `waypaper --restore` at login and on every monitor plugged in; while livery is active that redraws the current plate (`livery wall restore`).
- `linux/bin/matugen`: shim that stops ML4W's wallpaper hooks from re-deriving colours while livery is active.
- Login screen: `sudo themes/livery/linux/greeter/install.sh` (run by the installer) adds an SDDM theme that follows the active variant and its lock layout; `--uninstall` puts the previous SDDM theme back. The QML is a root-owned copy because it handles the password, so rerun it after changing `linux/greeter/`. Colours, font and a blurred wallpaper go to `/var/lib/livery-greeter`, which `livery` refreshes on every switch without sudo. Preview: `sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/livery`.
- The reliquary lock screen shows `~/.config/livery/specimen.png` (a local image, not committed).

## macOS
```bash
themes/livery/macos/install.sh --profile=home [--variant=NAME] [--bar]
themes/livery/macos/install.sh --profile=work                 # defaults to the work variant
livery-mac variant NAME | list                                # re-render, keep the profile
livery-mac wall next                                          # also every 30 min (LaunchAgent)
```
The top-level `install.sh` runs this on Darwin (`LIVERY_BAR=1` for the bar, `SKIP_LIVERY=1` to skip it).
- Ghostty theme + CRT shader (variants with a shader), starship, JankyBorders in the accent colour, appearance (washi and vellum go light), wallpaper plates.
- work profile: no bar and no menu-bar changes; the dark variants only use the office-safe wallpaper subset.
- home + `--bar`: SketchyBar HUD in the variant's colours; the macOS menu bar auto-hides.
