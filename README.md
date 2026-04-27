# dotfiles

Cross-platform dev-environment configs (Linux + macOS).

## What's tracked

| Path | Notes |
|---|---|
| `home/.bash_profile`, `home/.bash_logout` | Minimal — sources `.bashrc`, sets PATH |
| `home/.gitconfig`, `home/.config/git/ignore` | Global git config + ignore |
| `home/.config/alacritty/` | Terminal |
| `home/.config/fastfetch/` | Logo is templated per-host (see below) |
| `home/.config/ghostty/` | Terminal (uses XDG path on macOS) |
| `home/.config/htop/` | |
| `home/.config/nvim/` | Single-file `init.vim` |
| `home/.config/starship.toml` | Prompt |
| `vscode/User/settings.json` | OS-detected install target |

Excluded by design:
- `~/.bashrc`, `~/.zshrc`, `~/.config/{kitty,btop}` — managed by [ML4W](https://github.com/mylinuxforwork/dotfiles)
- KDE/Plasma settings, app state, Firefox, Steam, etc.
- Anything with credentials (`glab-cli`, `veilid`, AI tool dirs, `.aws/`)

## Install

```bash
git clone <this-repo> ~/dotfiles
cd ~/dotfiles
./install.sh
```

`install.sh` symlinks everything into `$HOME`. Existing real files are moved to
`~/.dotfiles-backup-<timestamp>/` first. Re-running is safe — symlinks already
pointing at the repo are left alone.

## Per-host fastfetch logo

`logo.txt` is generated, not committed. The template `logo.txt.tmpl` has a
`__HOSTNAME__` placeholder, and `render.sh` substitutes the short hostname
(via bash's `$HOSTNAME`, with any `.foo` suffix stripped). `install.sh` runs
`render.sh` automatically.
