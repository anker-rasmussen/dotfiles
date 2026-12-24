# livery

A desktop theme family. The flagship variant, `reliquary`, is cybernetic occultism (the system was called reliquary too until it was renamed livery): a classified research terminal showing a picture of an artificial deity. Everything is generated from one variant file, so the same machinery also produces a green CRT, a gilded techno-gothic look, a pastel diary and a calm work setup.

| variant | look | wallpapers |
|---|---|---|
| `reliquary` | black field, bone white, signal red `#e3241b`, phosphor green `#63d92e`, CRT grain | biomech / megastructure / HUD, bone-on-black dithered "specimen plates" |
| `phosphor` | P1 green terminal palette; the shader adds scanlines and glow without tinting the screen | same pool, green 4x4 dither |
| `ossuary` | candle-black, bone, gold `#d4a841`, crimson; vignette, no scanlines | same pool, gold halftone "relic" plates |
| `cute` | light pastel pinks and lilac, rounded, bouncy animation, hearts for workspaces | soft scenery, pastel-washed pixel "diary pages" |
| `work` | calm graphite with a steel-blue accent, no shader, no lore | abstract / architecture, smooth graphite duotone, no HUD |
| `nocturne` | midnight ink, moonlight silver, roman workspaces, soft vignette | rq pool, navy-to-silver halftone "night book" plates |
| `vellum` | light manuscript: warm paper, iron-gall ink, oxblood rubric (goes light) | calm pool, ink-on-paper dither, no HUD |
| `blueprint` | cyanotype drafting sheet: Prussian blue, white linework, safety orange | work pool, blue 4x4 dither, drawing-sheet HUD |
| `orchid` | dark plum and dusty rose, rounded; cute's grown-up sibling | calm pool, plum halftone, no HUD |
| `foundry` | charcoal, cold steel, molten oxide orange, hard motion | rq pool, molten 4x4 dither with glitch, foundry-log HUD |
| `afterburner` | synthwave dusk: violet-black, sunset orange, magenta, outrun cyan; phonetic-callsign workspaces, Share Tech Mono | jet pool (SR-71, F-14, F/A-18, F-35 silhouettes, synthwave suns), sunset gradient-map plates, gun-camera HUD |
| `starfarer` | deep-space cockpit: void black, HUD amber, holographic cyan; Greek-letter workspaces (α β γ…), Space Mono | void pool (starships, stations, nebulae, cockpit views), teal-to-amber gradient-map plates, stellar-survey HUD |

Font: **Departure Mono Nerd Font** (work uses JetBrains Mono). A variant can bring its own Nerd Font with `FONT_NF=<release zip name>`; `bin/livery-font` fetches it the first time the variant is switched on (Linux and macOS).

## How it fits together
- `variants/<name>.sh`: palette, 16 ANSI colours, shape (radius, border), motion, shader knobs, every user-facing string, wallpaper tags and plate settings. Add a variant by copying one.
  Rules: window gaps are not themed (your Hyprland config owns them). The screen shader is texture only (scanlines, grain, vignette, glow). Keep `SH_MONO=0` and `SH_TINT='1.0,1.0,1.0'`: colour belongs in the palette (bar, borders, launcher, terminal ANSI, wallpaper), never as a cast over app content like Firefox.
  Terminal colours must be legible: `bin/livery-contrast [VARIANT]` checks WCAG contrast against `BG` (4.5:1 for text colours, `FG` and `MUTED`; 3:1 for colour 8) and the renderer warns when a variant fails. Ghostty also gets `minimum-contrast = 3` for colours apps hard-code, and Claude Code's `dark-ansi`/`light-ansi` theme follows the variant.
- `bin/livery-render VARIANT OUT TPLDIR...`: fills `{{KEY}}` templates (`{{#if KEY}}…{{/if}}` for optional parts).
  - `tpl/`: shared (Ghostty theme, starship prompt, btop theme)
  - `linux/tpl/`: waybar, rofi, swaync, nwg-dock, hyprlock, screen shader, Hyprland vars
  - `macos/tpl/`: JankyBorders, SketchyBar colours
- `wallpapers.txt`: wallhaven ids with tags (`rq`, `work` = office-safe subset of rq, `cute`, `calm`, `jet`, `void`). Only ids are committed; the art stays with the artists.
- `bin/livery-wallpapers [--tags "..."] [--force] VARIANT [WxH]`: fetches originals once into `~/Pictures/Wallpapers/livery/src/` and renders plates into `…/livery/<variant>/`.
- `bin/livery-plate IN OUT [WxH] [LABEL]`: the plate itself: cover-fit, gradient map (`map`) or pastel wash (`tint`), ordered dither at a coarse pixel pitch, then HUD furniture (`full`, `cute` or `none`).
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
- First switch to a variant renders its plates in the background; the desktop changes as soon as the first one lands.
- `linux/init.lua` is required last from `~/.config/hypr/custom.lua` and is inert unless `~/.config/livery/active` exists.
- `linux/bin/matugen`: shim that stops ML4W's wallpaper hooks from re-deriving colours while livery is active.
- The reliquary and ossuary lock screens show `~/.config/livery/specimen.png` (a local image, not committed).

## macOS
```bash
themes/livery/macos/install.sh --profile=home [--variant=NAME] [--bar]
themes/livery/macos/install.sh --profile=work                 # defaults to the work variant
livery-mac variant NAME | list                                # re-render, keep the profile
livery-mac wall next                                          # also every 30 min (LaunchAgent)
```
The top-level `install.sh` runs this on Darwin (`LIVERY_BAR=1` for the bar, `SKIP_LIVERY=1` to skip it).
- Ghostty theme + CRT shader (variants with a shader), starship, JankyBorders in the accent colour, appearance (cute and vellum go light), wallpaper plates.
- work profile: no bar and no menu-bar changes; the dark variants only use the office-safe wallpaper subset.
- home + `--bar`: SketchyBar HUD in the variant's colours; the macOS menu bar auto-hides.
