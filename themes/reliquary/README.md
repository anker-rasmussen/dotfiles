# reliquary

Cybernetic occultism. It should feel like a classified research terminal showing a picture of an artificial deity: a black field, bone-white subjects, sparse **signal red** and **phosphor green**, and a CRT grain over everything.

| role | hex |
|---|---|
| void (bg) | `#080808` |
| ash / soot / grave | `#0e0e0d` `#171615` `#262523` |
| dust (muted) | `#77736b` |
| bone (fg) | `#d6d0c3` |
| signal (red) | `#e3241b` |
| phosphor (green) | `#63d92e` |
| flesh / halo / steel | `#d29a8f` `#c8b37a` `#8794a0` |

Font: **Departure Mono Nerd Font** (installed by the theme installers).

## Shared (every machine, via the top-level install.sh)
- `home/.config/ghostty/`: `themes/reliquary` palette; `shaders/reliquary-crt.glsl` (used on macOS only, since Hyprland shades the whole screen)
- `home/.config/starship.toml`: the prompt (the old kaomoji prompt is in `themes/kaomoji/`)
- `home/.config/fastfetch/`: the "subject file" readout with a halo sigil logo
- `wallpapers.txt` + `bin/reliquary-wallpapers [--work]`: wallhaven ids fetched and cover-fitted to the screen. Only the ids are committed; the art stays with the artists. Ids tagged `work` form the office-safe subset.

## Linux: Hyprland + ML4W (fieldcom)
```bash
themes/reliquary/linux/install.sh      # links, font, wallpapers, then "reliquary on"
reliquary on | off | status            # off hands colours back to ML4W/matugen
reliquary shader off|static|live|cycle # SUPER+SHIFT+G cycles; live redraws every frame (battery)
reliquary wall next                    # also rotates every 30 min (reliquary-wallpaper.timer)
```
- `linux/init.lua`: required last from `~/.config/hypr/custom.lua`; does nothing unless `~/.config/reliquary/active` exists. Square 1px borders (red when focused), no blur or shadow, dims inactive windows, hard-edged animations, `decoration:screen_shader`.
- `linux/shaders/`: `crt.frag` (static grain, scanlines, edge chroma split, vignette) and `crt-live.frag` (adds moving grain, a roll bar and occasional signal tears)
- `linux/waybar/`: HUD bar. ML4W's launch.sh loads `config-custom`; its module toggles only edit the stub `config`
- `linux/rofi.rasi`, `linux/swaync.css`, `linux/dock/`, `linux/hyprlock.conf`: launcher, notifications, dock, lock screen. The lock screen shows `~/.config/reliquary/specimen.png` (a local image, not committed)
- `linux/bin/matugen`: shim that keeps ML4W's wallpaper hooks producing one neutral monochrome scheme while reliquary is active
- The bash prompt switches to starship while active (ML4W override in `~/.config/bashrc/custom/20-customization`)

## macOS
```bash
themes/reliquary/macos/install.sh --profile=home [--bar]
themes/reliquary/macos/install.sh --profile=work
```
The top-level `install.sh` runs this on Darwin (`RELIQUARY_BAR=1` for the bar, `SKIP_RELIQUARY=1` to skip it).
- both profiles: Ghostty theme + CRT shader (`ghostty/local.conf`, gitignored), starship, fastfetch, JankyBorders red hairline, dark mode with a graphite accent and red highlight, wallpaper rotation every 30 min (LaunchAgent `dev.reliquary.wallpaper`)
- work: office-safe wallpaper subset only; no bar and no menu-bar changes
- home + `--bar`: SketchyBar HUD matching the waybar, and the macOS menu bar set to auto-hide
