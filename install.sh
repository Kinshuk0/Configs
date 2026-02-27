#!/usr/bin/env bash
# =============================================================================
# install.sh — Bootstrap a fresh Mac
#
# Usage:
#   git clone https://github.com/YOUR_USERNAME/Configs.git ~/Configs
#   cd ~/Configs
#   chmod +x install.sh
#   ./install.sh
#
# This script is idempotent — safe to run multiple times.
# =============================================================================

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

info()    { echo -e "${BLUE}[INFO]${NC}  $1"; }
success() { echo -e "${GREEN}[✓]${NC}     $1"; }
warn()    { echo -e "${YELLOW}[!]${NC}     $1"; }
error()   { echo -e "${RED}[✗]${NC}     $1"; }

# =============================================================================
# 1. Xcode Command Line Tools
# =============================================================================
echo ""
info "Step 1/9: Xcode Command Line Tools"
if xcode-select -p &>/dev/null; then
    success "Xcode CLI tools already installed"
else
    info "Installing Xcode Command Line Tools..."
    xcode-select --install
    echo "Press ENTER after Xcode CLI tools installation completes..."
    read -r
fi

# =============================================================================
# 2. Homebrew
# =============================================================================
echo ""
info "Step 2/9: Homebrew"
if command -v brew &>/dev/null; then
    success "Homebrew already installed"
    info "Updating Homebrew..."
    brew update
else
    info "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    # Add Homebrew to PATH for Apple Silicon Macs
    if [[ "$(uname -m)" == "arm64" ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
fi

# =============================================================================
# 3. Homebrew Bundle (formulae + casks)
# =============================================================================
echo ""
info "Step 3/9: Installing apps from Brewfile"
brew bundle --file="$DOTFILES_DIR/Brewfile" --no-lock
success "Brewfile apps installed"

# =============================================================================
# 4. Oh My Zsh
# =============================================================================
echo ""
info "Step 4/9: Oh My Zsh"
if [ -d "$HOME/.oh-my-zsh" ]; then
    success "Oh My Zsh already installed"
else
    info "Installing Oh My Zsh..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    success "Oh My Zsh installed"
fi

# =============================================================================
# 5. Symlink Dotfiles
# =============================================================================
echo ""
info "Step 5/9: Symlinking dotfiles"

symlink() {
    local src="$1"
    local dest="$2"
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        if [ -L "$dest" ] && [ "$(readlink "$dest")" == "$src" ]; then
            success "Already linked: $dest → $src"
            return
        fi
        warn "Backing up existing $dest → ${dest}.backup"
        mv "$dest" "${dest}.backup"
    fi
    ln -sf "$src" "$dest"
    success "Linked: $dest → $src"
}

symlink "$DOTFILES_DIR/shell/.zshrc"  "$HOME/.zshrc"
symlink "$DOTFILES_DIR/shell/.zshenv" "$HOME/.zshenv"
symlink "$DOTFILES_DIR/git/.gitconfig" "$HOME/.gitconfig"

# =============================================================================
# 6. SSH Config
# =============================================================================
echo ""
info "Step 6/9: SSH config"
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"

if [ -f "$HOME/.ssh/config" ]; then
    warn "SSH config already exists — skipping (merge manually if needed)"
else
    cp "$DOTFILES_DIR/ssh/config" "$HOME/.ssh/config"
    chmod 600 "$HOME/.ssh/config"
    success "SSH config copied"
fi
warn "Remember to copy your SSH keys manually!"

# =============================================================================
# 7. Zed Editor Settings
# =============================================================================
echo ""
info "Step 7/9: Zed editor settings"
ZED_CONFIG_DIR="$HOME/.config/zed"
mkdir -p "$ZED_CONFIG_DIR"

if [ -f "$ZED_CONFIG_DIR/settings.json" ]; then
    warn "Zed settings already exist — backing up"
    cp "$ZED_CONFIG_DIR/settings.json" "$ZED_CONFIG_DIR/settings.json.backup"
fi
cp "$DOTFILES_DIR/zed/settings.json" "$ZED_CONFIG_DIR/settings.json"
success "Zed settings installed"

# =============================================================================
# 8. Rust / Cargo
# =============================================================================
echo ""
info "Step 8/9: Rust toolchain"
if command -v rustc &>/dev/null; then
    success "Rust already installed ($(rustc --version))"
else
    info "Installing Rust via rustup..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    source "$HOME/.cargo/env"
    success "Rust installed"
fi

# =============================================================================
# 9. macOS Defaults
# =============================================================================
echo ""
info "Step 9/9: macOS system preferences"
bash "$DOTFILES_DIR/macos-defaults.sh"

# =============================================================================
# Post-install reminders
# =============================================================================
echo ""
echo "============================================="
echo -e "${GREEN}  🎉 Setup complete!${NC}"
echo "============================================="
echo ""
echo "Things to do manually:"
echo "  1. Copy SSH keys to ~/.ssh/ and run: chmod 600 ~/.ssh/id_*"
echo "  2. Update Git name/email in ~/.gitconfig"
echo "  3. Log into apps: Brave, Spotify, Discord, Notion, etc."
echo "  4. Sign into iCloud / App Store for non-Homebrew apps"
echo "  5. Restart your terminal (or run: source ~/.zshrc)"
echo ""
