#!/usr/bin/env bash
# macos/defaults.sh — apply tasteful macOS system defaults.
# Standalone: run once after install.sh, or whenever you want to re-assert.
# Idempotent: every `defaults write` overwrites with the same value.
#
# Reverting any individual change: `defaults delete <domain> <key>` then logout.

set -euo pipefail

if [ "$(uname -s)" != "Darwin" ]; then
    echo "defaults.sh: macOS only (uname=$(uname -s)), skipping"
    exit 0
fi

echo "==> Applying macOS defaults..."

# ---- Keyboard ----
# Fast key repeat (the lowest values the system honors).
defaults write -g KeyRepeat -int 2
defaults write -g InitialKeyRepeat -int 15
# Disable the press-and-hold accent popup so keys actually repeat in editors.
defaults write -g ApplePressAndHoldEnabled -bool false

# ---- Text ----
# Disable the autocorrect/substitution gauntlet that fights you in code & terminal.
defaults write -g NSAutomaticCapitalizationEnabled -bool false
defaults write -g NSAutomaticPeriodSubstitutionEnabled -bool false
defaults write -g NSAutomaticDashSubstitutionEnabled -bool false
defaults write -g NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write -g NSAutomaticSpellingCorrectionEnabled -bool false

# ---- Saving ----
# Don't default new docs to iCloud.
defaults write -g NSDocumentSaveNewDocumentsToCloud -bool false

# ---- Finder ----
defaults write com.apple.finder AppleShowAllFiles -bool true        # show hidden files
defaults write -g AppleShowAllExtensions -bool true                  # show file extensions
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder _FXSortFoldersFirst -bool true
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"  # search current folder
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false

# ---- No .DS_Store on network/USB shares ----
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# ---- Dock ----
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0.2
defaults write com.apple.dock minimize-to-application -bool true
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock tilesize -int 48

# ---- Screenshots ----
mkdir -p "$HOME/Pictures/Screenshots"
defaults write com.apple.screencapture location -string "$HOME/Pictures/Screenshots"
defaults write com.apple.screencapture type -string "png"
defaults write com.apple.screencapture disable-shadow -bool true

# ---- Trackpad: tap to click ----
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults write -g com.apple.mouse.tapBehavior -int 1

# Apply: relaunch Finder + Dock so the changes take effect.
killall Finder >/dev/null 2>&1 || true
killall Dock >/dev/null 2>&1 || true
killall SystemUIServer >/dev/null 2>&1 || true

echo "Done. A logout/login may be needed for keyboard + text settings to fully apply."
