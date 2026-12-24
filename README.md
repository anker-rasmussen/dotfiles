# dotfiles

Cross-platform dev-environment configs (Linux + macOS), with `--profile=work|home` so the same repo provisions both a personal box and a work laptop without the wrong tooling spilling between them.

## Install

```bash
git clone <this-repo> ~/dotfiles
cd ~/dotfiles
./install.sh                    # default: --profile=home
./install.sh --profile=work     # work laptop
```

`install.sh` symlinks everything into `$HOME`. Existing real files are moved to `~/.dotfiles-backup-<timestamp>/` first. Re-running is safe — symlinks already pointing at the repo are left alone.

`SKIP_BOOTSTRAP=1 ./install.sh` skips the macOS Homebrew bootstrap.

## Profiles

|  | `home` (default) | `work` |
|---|---|---|
| **Use case** | Personal Linux box, personal Mac | Work-issued Mac (web dev) |
| **Brewfile** | `Brewfile.common` + `Brewfile.home` | `Brewfile.common` + `Brewfile.work` |
| **Extra brew** | Tailscale, Chrome/Firefox, AltTab/Raycast/Stats (slot for dissertation toolchain) | fnm, Bruno |
| **VS Code extras** | Rust / C++ / Java / Dart / LaTeX / shader | ESLint, Prettier |
| **Git config** | Symlinked | Skipped (work keeps its own identity) |
| **SSH config** | Symlinked (fleet hosts) | Skipped |

Work is scoped tight on purpose: devtools + terminal customization + Rectangle, nothing else. Productivity GUI (browsers, alt-tab, raycast, stats) lives in the home profile so the work machine doesn't fight with IT-provisioned tooling.

Common across both: GNU userland (bash/coreutils/findutils/gnu-sed), modern CLI (ripgrep/fd/fzf/jq/bat/eza/tree/wget), configured tools (neovim/htop/fastfetch/starship/tmux), terminals (ghostty/alacritty), VS Code, OrbStack, Rectangle, JetBrains Mono Nerd Font, baseline VS Code extensions (claude-code, gitlens, editorconfig, tokyo-night theme, spell-checker, devcontainers, PDF viewer).

## What's tracked

| Path | Notes |
|---|---|
| `home/.bash_profile`, `home/.bash_logout` | Minimal — sources `.bashrc`, sets PATH |
| `home/.zprofile`, `home/.zshrc` | zsh entry points — **macOS only** (Linux defers to ML4W). Wire up brew shellenv, starship, fzf, eza aliases |
| `home/.gitconfig` | Global git config — **home profile only** (work keeps its own identity) |
| `home/.config/git/ignore` | Global git ignore (both profiles) |
| `home/.ssh/config` | Fleet hosts — **home profile only** |
| `home/.config/alacritty/` | Terminal |
| `home/.config/btop/` | Catppuccin Mocha theme |
| `home/.config/fastfetch/` | **macOS**: logo templated per-host |
| `home/.config/fastfetch-linux/` | **Linux**: linked as `~/.config/fastfetch`; kitty image logo from `logos/` (images not committed) |
| `home/.config/ghostty/` | Terminal (XDG path on macOS); livery theme (reliquary variant by default) + CRT shader, per-host `local.conf` |
| `home/.config/htop/` | |
| `home/.config/kitty/` | Terminal on defcom: Catppuccin Mocha, Maple Mono NF, round tabs |
| `home/.config/nvim/` | Single-file `init.vim` |
| `home/.config/starship.toml` | Prompt (reliquary variant render; old kaomoji one in `themes/kaomoji/`) |
| `home/.config/tmux/tmux.conf` | Ctrl-a prefix, mouse, vi copy mode |
| `vscode/User/settings.json` | OS-detected install target |
| `vscode/extensions.{common,work,home}.txt` | Replayed via `code --install-extension` |
| `macos/Brewfile.{common,work,home}` | Profile-aware Homebrew bundles |
| `macos/bootstrap.sh` | Xcode CLT → Homebrew → `brew bundle` |
| `macos/defaults.sh` | Tasteful macOS system defaults (run once) |
| `macos/wallpaper.sh` | Sets desktop wallpaper from `wallpapers/` |
| `wallpapers/` | Drop images here; first file alphabetically wins |
| `themes/livery/` | Desktop theme family (twelve variants): Hyprland/ML4W layer (fieldcom), macOS installer, wallpaper plates; see its README |
| `scripts/ssh-bootstrap.sh` | Pushes your SSH key to every host in `~/.ssh/config` |

Excluded by design:
- `~/.bashrc`, `~/.config/{kitty,btop}` — managed by [ML4W](https://github.com/mylinuxforwork/dotfiles) on Linux. `~/.zshrc`/`.zprofile` are also ML4W-managed on Linux, but tracked here for macOS where there's no ML4W.
- KDE/Plasma settings, app state, browser profiles, Steam, etc.
- Anything with credentials (`glab-cli`, `veilid`, AI tool dirs, `.aws/`, SSH keys)

## First run on a home machine (Tailscale fleet)

```bash
sudo tailscale up      # join the tailnet first (browser auth)
./install.sh           # default: --profile=home
```

At the end of a home-profile install, `install.sh` prompts to run `scripts/ssh-bootstrap.sh` interactively. It parses `~/.ssh/config`, generates `~/.ssh/id_ed25519` if missing, and runs `ssh-copy-id` for every concrete Host entry — you type the password once per host. Answer `n` at the prompt to defer (no Tailscale yet, etc.); you can run the script standalone later:

```bash
./scripts/ssh-bootstrap.sh             # interactive
./scripts/ssh-bootstrap.sh --dry-run   # just print the host list
```

Idempotent — re-running tops up only the hosts that don't yet have your key.

## macOS

On Darwin, `install.sh` runs `macos/bootstrap.sh` first:

1. Installs Xcode Command Line Tools if missing (GUI dialog; re-run after it finishes).
2. Installs Homebrew if missing.
3. Runs `brew bundle` for `Brewfile.common` then `Brewfile.<profile>`.

VS Code is linked to `~/Library/Application Support/Code/User`. Other configs use the XDG path (`~/.config/...`), which macOS honors for these tools.

### macOS system defaults

`macos/defaults.sh` is **not** run by `install.sh` — it's a one-shot you opt into:

```bash
./macos/defaults.sh
```

It applies fast key repeat, shows hidden files, kills `.DS_Store` on network/USB shares, hides the Dock with no animation delay, sets screenshots to `~/Pictures/Screenshots/*.png`, and disables the autocorrect/quote-substitution suite that fights with code editing. A logout/login is needed for keyboard + text settings to fully apply.

## VS Code extensions

`vscode/extensions.{common,work,home}.txt` are the source of truth — one extension ID per line. `install.sh` runs `code --install-extension <id> --force` for each entry of `common` plus the chosen profile. To capture changes after installing something new:

```bash
code --list-extensions | sort > /tmp/all.txt
# Then partition into common / work / home as appropriate.
```

On macOS the VS Code cask doesn't add `code` to PATH automatically; `install.sh` falls back to `/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code` directly so this works on a fresh machine.

## Fonts

`Brewfile.common` installs `font-jetbrains-mono-nerd-font`, which is what the alacritty + ghostty configs reference. Add more nerd fonts (e.g. `font-fira-code-nerd-font`) to `Brewfile.common` if you want alternatives available.

## Wallpaper

Drop an image into `wallpapers/` (jpg/png/heic/tiff). On macOS, `install.sh` runs `macos/wallpaper.sh`, which sets the **first file alphabetically** as the wallpaper across every screen via AppleScript. Manually:

```bash
./macos/wallpaper.sh                    # first file in wallpapers/
./macos/wallpaper.sh /path/to/img.jpg   # explicit path
```

If `wallpapers/` is empty, the script prints a `skip` line and exits cleanly.

## Per-host fastfetch logo

`logo.txt` is generated, not committed. The template `logo.txt.tmpl` has a `__HOSTNAME__` placeholder, and `render.sh` substitutes the short hostname (via bash's `$HOSTNAME`, with any `.foo` suffix stripped). `install.sh` runs `render.sh` automatically on macOS. Linux uses `fastfetch-linux/` instead.
