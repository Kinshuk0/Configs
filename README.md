# 🖥️ Dotfiles — Mac Setup Automation

Personal dotfiles and bootstrap scripts for setting up a fresh macOS machine in one command.

## Quick Start

```bash
# 1. Clone this repo on your new Mac
git clone https://github.com/YOUR_USERNAME/Configs.git ~/Configs
cd ~/Configs

# 2. Make the install script executable
chmod +x install.sh macos-defaults.sh

# 3. Run the bootstrap
./install.sh
```

That's it! The script will install everything and configure your system.

## What's Included

| File / Directory | Description |
|---|---|
| `install.sh` | Main bootstrap script — runs everything below |
| `Brewfile` | Homebrew formulae (25) + casks (17) |
| `macos-defaults.sh` | macOS system preferences (Dock, Finder, keyboard, etc.) |
| `shell/.zshrc` | Zsh config with Oh My Zsh |
| `shell/.zshenv` | Zsh environment (Cargo) |
| `git/.gitconfig` | Git settings + aliases |
| `ssh/config` | SSH host configuration |
| `zed/settings.json` | Zed editor settings |

## Installed Apps (via Homebrew)

### CLI Tools
`kubernetes-cli` · `minikube` · `node` · `postgresql@14` · `python@3.14` · `telnet` · `uvicorn` · `sqlite`

### GUI Apps
`Brave Browser` · `DBeaver` · `Discord` · `Google Cloud SDK` · `iTerm2` · `Loom` · `Maccy` · `Microsoft Outlook` · `Notion` · `Postman` · `Raycast` · `Spotify` · `Stats` · `Warp` · `WhatsApp` · `Zed`

## After Install — Manual Steps

1. **SSH Keys** — Copy your private keys to `~/.ssh/` and set permissions:
   ```bash
   chmod 600 ~/.ssh/id_*
   ```
2. **Git Identity** — Edit `~/.gitconfig` and uncomment/update your name & email
3. **App Logins** — Sign into Brave, Spotify, Discord, Notion, Outlook, etc.
4. **iCloud / App Store** — Sign in for any apps not available via Homebrew

## Customizing

- **Add/remove apps**: Edit `Brewfile` and run `brew bundle`
- **Shell config**: Edit `shell/.zshrc`, changes auto-apply (it's symlinked)
- **macOS prefs**: Edit `macos-defaults.sh` and re-run it
- **Git aliases**: Edit `git/.gitconfig`

## How It Works

The `install.sh` script runs these steps in order:

1. Install Xcode Command Line Tools
2. Install Homebrew
3. Install all apps from `Brewfile`
4. Install Oh My Zsh
5. Symlink shell & git configs to `$HOME`
6. Copy SSH config
7. Copy Zed editor settings
8. Install Rust toolchain
9. Apply macOS system defaults

> **💡 Idempotent** — Safe to run multiple times. Existing files are backed up as `*.backup` before overwriting.
