# ============================================================================
# Homebrew packages — installed by `./setup.sh brew`
# ============================================================================
# Check what's missing with `./setup.sh doctor`.

# ------------------------------------------------------------------------------
# Shell & terminal
# ------------------------------------------------------------------------------
brew "zsh"
brew "starship"  # prompt (replaces OMZ theme, config in starship.toml)
brew "zoxide"    # smarter cd (replaces autojump, which is unmaintained)
brew "fzf"       # fuzzy finder: Ctrl+R history, Ctrl+T files, fzf-tab completion
brew "eza"       # modern ls with colors, icons, git status
brew "bat"       # cat with syntax highlighting
brew "fd"        # modern find (also backs fzf file search)
brew "ripgrep"   # modern grep
brew "jq"        # JSON processor
brew "yq"        # jq for YAML
cask "ghostty"
cask "font-jetbrains-mono-nerd-font"  # Nerd Font for prompt/eza icons

# ------------------------------------------------------------------------------
# Development
# ------------------------------------------------------------------------------
brew "gh"                               # GitHub CLI
brew "lazygit"                          # git TUI
brew "lazydocker"                       # docker TUI
brew "uv"                               # Python packages, venvs and Python versions
brew "ruff"                             # Python linter/formatter
brew "minikube"
brew "ollama"
cask "visual-studio-code"
cask "docker-desktop"

# ------------------------------------------------------------------------------
# Keyboard & automation
# ------------------------------------------------------------------------------
brew "yqrashawn/goku/goku"  # compiles Karabiner/karabiner.edn
cask "karabiner-elements"
cask "hammerspoon"
cask "keyboard-maestro"
cask "alfred"

# ------------------------------------------------------------------------------
# Apps
# ------------------------------------------------------------------------------
cask "google-chrome"
cask "claude"
cask "slack"
cask "obsidian"
cask "todoist-app"
cask "keeper-password-manager"
cask "shottr"            # screenshots
cask "jordanbaird-ice"   # menu bar manager
# Skipped where IT already installed it in /Applications, to avoid a second copy
cask "spotify" unless File.exist?("/Applications/Spotify.app")
