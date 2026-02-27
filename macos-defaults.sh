#!/usr/bin/env bash
# =============================================================================
# macOS Defaults — System Preferences via CLI
# Run: bash macos-defaults.sh
#
# Close System Preferences first to prevent overriding these settings.
# =============================================================================

set -euo pipefail

echo "⚙️  Applying macOS defaults..."

# Close System Preferences to prevent conflicts
osascript -e 'tell application "System Preferences" to quit' 2>/dev/null || true
osascript -e 'tell application "System Settings" to quit' 2>/dev/null || true

# =============================================================================
# Dock
# =============================================================================
echo "  → Dock settings"
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock tilesize -int 91
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock minimize-to-application -bool true
defaults write com.apple.dock mineffect -string "scale"

# =============================================================================
# Finder
# =============================================================================
echo "  → Finder settings"
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder _FXShowPosixPathInTitle -bool true
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"  # Search current folder
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false

# =============================================================================
# Keyboard & Input
# =============================================================================
echo "  → Keyboard settings"
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false
defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false

# =============================================================================
# Trackpad
# =============================================================================
echo "  → Trackpad settings"
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1

# =============================================================================
# Screenshots
# =============================================================================
echo "  → Screenshot settings"
defaults write com.apple.screencapture location -string "$HOME/Desktop"
defaults write com.apple.screencapture type -string "png"
defaults write com.apple.screencapture disable-shadow -bool true

# =============================================================================
# Safari (if used)
# =============================================================================
echo "  → Safari settings"
defaults write com.apple.Safari ShowFullURLInSmartSearchField -bool true
defaults write com.apple.Safari AutoOpenSafeDownloads -bool false

# =============================================================================
# Restart affected apps
# =============================================================================
echo ""
echo "🔄 Restarting affected apps..."
for app in "Dock" "Finder" "SystemUIServer"; do
    killall "$app" 2>/dev/null || true
done

echo ""
echo "✅ macOS defaults applied! Some changes may require a logout/restart."
