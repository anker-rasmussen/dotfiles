#!/usr/bin/env bash
# macos/bootstrap.sh — install Xcode CLT, Homebrew, and Brewfile deps.
# Idempotent: re-running is safe.
#
# Usage:
#   ./macos/bootstrap.sh                  # default: --profile=home
#   ./macos/bootstrap.sh --profile=work
#
# install.sh on Darwin invokes this with the profile it was given.

set -euo pipefail

PROFILE="${DOTFILES_PROFILE:-home}"
for arg in "$@"; do
    case "$arg" in
        --profile=*) PROFILE="${arg#--profile=}" ;;
        *) echo "bootstrap.sh: unknown argument: $arg" >&2; exit 2 ;;
    esac
done
case "$PROFILE" in
    work|home) ;;
    *) echo "bootstrap.sh: unknown profile '$PROFILE' (expected: work | home)" >&2; exit 2 ;;
esac

if [ "$(uname -s)" != "Darwin" ]; then
    echo "bootstrap.sh: not macOS (uname=$(uname -s)), skipping"
    exit 0
fi

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Xcode Command Line Tools — required for git/clang/headers Homebrew depends on.
if ! xcode-select -p >/dev/null 2>&1; then
    echo "==> Installing Xcode Command Line Tools (a GUI dialog will appear)..."
    xcode-select --install || true
    echo "    Re-run this script once the CLT install dialog reports success."
    exit 1
fi

# Homebrew
if ! command -v brew >/dev/null 2>&1; then
    echo "==> Installing Homebrew..."
    NONINTERACTIVE=1 /bin/bash -c \
        "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Make brew available in this shell session regardless of arch.
if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
else
    echo "bootstrap.sh: brew not found after install; check install output" >&2
    exit 1
fi

echo "==> brew update"
brew update

echo "==> brew bundle install (Brewfile.common)"
brew bundle install --file="$DOTFILES/macos/Brewfile.common"

echo "==> brew bundle install (Brewfile.$PROFILE)"
brew bundle install --file="$DOTFILES/macos/Brewfile.$PROFILE"

echo
echo "Bootstrap complete. Next: run ./install.sh --profile=$PROFILE from the repo root to symlink configs."
