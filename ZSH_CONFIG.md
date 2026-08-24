# ZSH Configuration Guide

## Overview

The ZSH configuration is organized into modular files for better maintainability and clarity. Each module handles a specific aspect of the shell configuration.

## File Structure

```
dotfiles/
├── .zshrc                    # Main configuration file
└── zsh/                      # Modular configuration directory
    ├── alias.zsh            # Shell aliases and shortcuts
    ├── environment.zsh      # PATH and environment variables
    ├── functions.zsh        # Custom shell functions
    ├── plugins.zsh          # Oh-My-Zsh plugins configuration
    ├── settings.zsh         # Shell behavior and settings
    └── local.zsh            # Local machine-specific overrides (not tracked)
```

## Module Descriptions

### `.zshrc` (Main Configuration)

The main entry point that:
- Sources environment and the plugins array, **then** initializes Oh-My-Zsh
  (OMZ reads `$plugins` at load time, so the order is critical)
- Sources the remaining modular configuration files
- Initializes the Starship prompt (falls back to `robbyrussell` if starship
  isn't installed)

**Loading Order:**
1. `environment.zsh` - Sets up PATH and environment variables
2. `plugins.zsh` - Defines the plugins array and plugin settings
3. Oh-My-Zsh itself (runs compinit, loads plugins)
4. `settings.zsh` - Configures shell behavior
5. `functions.zsh` - Defines custom functions
6. `alias.zsh` - Sets up aliases
7. `local.zsh` - Machine-specific overrides
8. Starship prompt init

### `alias.zsh` (Aliases)

Organized categories of aliases:

#### Navigation
- `u`, `uu`, `uuu` - Navigate up directories
- `dev`, `nb`, `admin`, `p` - Jump to common directories
- `dot` - Navigate to dotfiles directory

#### Git Shortcuts
- `g` - git
- `gs` - git status
- `ga` - git add
- `gc` - git commit
- `gp` - git push
- `lg` - lazygit

#### Ollama (AI)
- `ol` - ollama command
- `olrun` - ollama run
- `ollist` - ollama list
- `olps` - ollama ps (show running models)

#### File Operations
- `l`, `ll`, `la` - Various ls variations
- `lsd` - List only directories
- `path` - Copy current path to clipboard

#### Docker
- `d` - docker
- `dc` - docker-compose
- `dps` - docker ps
- `dex` - docker exec -it

#### System
- `reload` - Reload shell configuration
- `myip` - Show public IP address
- `localip` - Show local IP address

### `functions.zsh` (Custom Functions)

#### Development Environment
- `venv [version]` - Create and activate Python virtual environment
- `va` - Activate existing virtual environment
- `pyinit <name>` - Initialize Python project with structure
- `jsinit <name>` - Initialize Node.js project with structure

#### Directory Management
- `mc <name>` - Make directory and cd into it
- `move <file>` - Move file to directory with same basename
- `extract <archive>` - Extract various archive formats

#### Git Helpers
- `gnb <branch>` - Create new git branch and switch to it
- `gq "message"` - Quick commit (add all + commit)

#### Ollama Helpers
- `olc <model> [prompt]` - Quick chat with Ollama model
- `olpr <model>` - Pull and run Ollama model

#### Network
- `port <number>` - Find process using specific port
- `killport <number>` - Kill process on specific port

#### Editors
- `v [path]` - Open VS Code
- `c [path]` - Open VS Code (kept from the old Cursor binding)

### `environment.zsh` (Environment Variables)

Configures:
- **PATH** for various programming languages (Python, Java, Node, Rust, Go)
- **Development tools** (Flutter, Dart, UV package manager)
- **Editor** preferences (EDITOR, VISUAL)
- **Shell tools** (autojump, thefuck)
- **Ollama** configuration (OLLAMA_HOST)
- **Cloud providers** (AWS, GCP)
- **History** settings (size, file location)

### `settings.zsh` (Shell Settings)

Configures:
- **Completion system** with case-insensitive matching
- **History** behavior (sharing, deduplication)
- **Directory navigation** (auto_cd, auto_pushd)
- **Globbing** patterns
- **Key bindings** (Ctrl+Z, arrow keys, Ctrl+Left/Right)
- **Command correction**

### `plugins.zsh` (Plugins)

Loads Oh-My-Zsh plugins:
- `git` - Git integration
- `docker`, `docker-compose` - Docker completion
- `python`, `pip` - Python tools
- `nvm` (lazy), `node`, `npm` - Node.js tools
- `terraform` - Terraform completion
- `fzf` - Ctrl+R fuzzy history, Ctrl+T file picker, Alt+C fuzzy cd
- `zoxide` - Smart directory navigation (`z <dir>`)
- `fzf-tab` - Tab completion through a fuzzy picker
- `zsh-completions` - Extra completion definitions
- `zsh-autosuggestions` - Command suggestions
- `zsh-syntax-highlighting` - Syntax highlighting (brand-palette colors)

See `ZSH_REVIEW.md` for the reasoning behind this stack and the terminal
style (Ghostty theme + Starship prompt).

### `local.zsh` (Local Overrides)

This file is for machine-specific settings that shouldn't be tracked in git:
- Local PATH additions
- Machine-specific aliases
- Private environment variables
- Company-specific configurations

## Usage Examples

### Ollama Examples

```bash
# List available models
ollist

# Run a model interactively
ol run llama3.2

# Quick chat with a model
olc llama3.2 "Write a Python function to sort a list"

# Pull and run a model
olpr codellama
```

### Python Development

```bash
# Create virtual environment with default Python
venv

# Create virtual environment with specific Python version
venv 3.11

# Activate existing virtual environment
va

# Initialize new Python project
pyinit my-project
# Creates: my-project/{src,tests,docs,README.md,requirements.txt,.gitignore}
```

### Git Workflow

```bash
# Create new branch
gnb feature/new-feature

# Quick commit
gq "Add new feature"

# View status and diff
gl

# Use lazygit for visual interface
lg
```

### Directory Navigation

```bash
# Navigate to dev directory
dev

# Go up two directories
uu

# Create and enter directory
mc new-folder

# Jump to frequently used directory (autojump)
j project-name
```

### Docker Shortcuts

```bash
# List running containers
dps

# Execute command in container
dex container-name bash

# View logs
dlog container-name
```

## Customization

### Adding Your Own Aliases

Edit `~/dotfiles/zsh/alias.zsh`:

```bash
# Add your alias
alias myalias="command"
```

### Adding Custom Functions

Edit `~/dotfiles/zsh/functions.zsh`:

```bash
my_function() {
  # Your function code
}
alias mf='my_function'
```

### Machine-Specific Settings

Edit `~/dotfiles/zsh/local.zsh` (not tracked in git):

```bash
# Work-specific settings
export WORK_PROJECT_DIR="$HOME/work/projects"
alias work="cd $WORK_PROJECT_DIR"

# Private tokens
export MY_PRIVATE_TOKEN="secret"
```

### Changing Default Editor

Edit `~/dotfiles/zsh/environment.zsh`:

```bash
export EDITOR="vim"  # or "code --wait", "nano", etc.
export VISUAL="vim"
```

The default is `code --wait`. The `--wait` matters: without it `code` exits
immediately and git commits with an empty message.

## Troubleshooting

### Reload Configuration

```bash
reload  # or: source ~/.zshrc
```

### Check Which File Defines a Command

```bash
which <command>
type <command>
```

### Debug Loading

Add to top of `.zshrc`:

```bash
zmodload zsh/zprof
```

Add to bottom of `.zshrc`:

```bash
zprof
```

### Plugin Not Working

1. Check if plugin is installed:
   ```bash
   ls ~/.oh-my-zsh/plugins/
   ```

2. For custom plugins (zsh-autosuggestions, zsh-syntax-highlighting,
   zsh-completions, fzf-tab):
   ```bash
   ls ~/.oh-my-zsh/custom/plugins/
   ```

3. Reinstall if needed by re-running the plugin section of `setup.sh`, e.g.:
   ```bash
   git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions \
     ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions
   ```

## Performance Tips

1. **Lazy load heavy tools** - Move slow-loading tools to functions
2. **Profile startup time**:
   ```bash
   time zsh -i -c exit
   ```
3. **Disable unused plugins** in `plugins.zsh`
4. **Keep compinit single** — Oh-My-Zsh runs it; never call it again elsewhere

## Key Bindings Reference

| Key Combination | Action |
|----------------|--------|
| `Ctrl+Z` | Toggle suspend/resume |
| `↑` / `↓` | Search history by prefix |
| `Ctrl+Left` | Move word backward |
| `Ctrl+Right` | Move word forward |
| `Ctrl+Backspace` | Delete word backward |
| `Ctrl+R` | Reverse history search |
| `Tab` | Complete with menu |

## Updates and Maintenance

### Update Dotfiles

```bash
cd ~/dotfiles
git pull
reload
```

### Update Oh-My-Zsh

```bash
omz update
```

### Update Homebrew Packages

```bash
brew update && brew upgrade
```

## Resources

- [Oh-My-Zsh Documentation](https://github.com/ohmyzsh/ohmyzsh)
- [Zsh Manual](http://zsh.sourceforge.net/Doc/)
- [Starship Documentation](https://starship.rs/config/)
- [Ghostty Documentation](https://ghostty.org/docs)
- [Ollama Documentation](https://ollama.ai/docs)
