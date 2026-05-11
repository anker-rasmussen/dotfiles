# ~/.zprofile — login-shell setup, sourced once per login.
# zsh counterpart to .bash_profile. Symlinked on macOS only; Linux defers
# shell rc files to ML4W.

# Homebrew shellenv (PATH/MANPATH/INFOPATH). Apple Silicon first, Intel fallback.
if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
fi

# Flutter (only if installed for this user)
[ -d "$HOME/flutter/bin" ] && export PATH="$HOME/flutter/bin:$PATH"
