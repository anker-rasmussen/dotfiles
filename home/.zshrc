# ~/.zshrc — interactive zsh setup. Symlinked on macOS only;
# Linux defers shell rc files to ML4W.

# ---- History ----
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_REDUCE_BLANKS APPEND_HISTORY

# ---- Completion ----
autoload -Uz compinit && compinit

# ---- Editing mode (emacs-style; bindkey -v for vi) ----
bindkey -e

# ---- Starship prompt (installed via Brewfile.common) ----
[ -f "$HOME/.config/reliquary/build/starship.toml" ] && export STARSHIP_CONFIG="$HOME/.config/reliquary/build/starship.toml"
command -v starship >/dev/null && eval "$(starship init zsh)"

# ---- fzf keybindings + completion ----
[ -f /opt/homebrew/opt/fzf/shell/key-bindings.zsh ] && source /opt/homebrew/opt/fzf/shell/key-bindings.zsh
[ -f /opt/homebrew/opt/fzf/shell/completion.zsh ]   && source /opt/homebrew/opt/fzf/shell/completion.zsh

# ---- Modern CLI aliases (installed via Brewfile.common; aliased only when present) ----
if command -v eza >/dev/null; then
    alias ls='eza'
    alias ll='eza -lah --git'
    alias tree='eza --tree'
fi
