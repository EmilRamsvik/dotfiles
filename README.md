# Dotfiles

Personal configuration files for my macOS development environment.

## Installation

On a fresh Mac, run:

```bash
zsh -c "$(curl -fsSL https://raw.githubusercontent.com/EmilRamsvik/dotfiles/master/bootstrap.sh)"
```

This installs the Xcode Command Line Tools (for `git`) if needed, clones the
repo into `~/dotfiles` (override with `DOTFILES_DIR=...`) and runs `./setup.sh`.
You'll be asked for your password once, by the Homebrew installer.

Already have a clone? Just run `./setup.sh` from it — the repo can live anywhere.

## Usage

```bash
./setup.sh              # run every step, then doctor
./setup.sh links        # run only some steps, e.g. after adding a new config file
./setup.sh brew shell
./setup.sh doctor       # check what's missing or broken, without changing anything
./setup.sh help
```

Every step is idempotent, so re-running is always safe. Nothing is
prompted: if a file is in the way of a symlink, it's moved to
`~/.dotfiles-backup/<timestamp>/` first.

| Step | What it does |
|---|---|
| `brew` | Installs **Homebrew** (if missing) and anything missing from the **Brewfile**. It doesn't upgrade what's already installed — run `brew upgrade` for that |
| `links` | Symlinks configs into place (list: `LINKS` at the top of `setup.sh`) |
| `shell` | Installs **Oh-My-Zsh** and the custom plugins from `zsh/plugins.zsh` |
| `macos` | Applies `scripts/macos-defaults.sh` (hold-to-repeat in VS Code, needed for Vim mode) |
| `folders` | Creates the `~/Documents` folder structure (below) |
| `karabiner` | Compiles `karabiner.edn` with Goku and starts `goku` as a `brew services` watcher, so edits apply on save |
| `doctor` | Reports missing/broken links, plugins, Brewfile packages and the goku service; exits non-zero if anything is wrong |

Symlinked configs:

| Repo | Target |
|---|---|
| `.zshrc` | `~/.zshrc` |
| `gitconfig` | `~/.gitconfig` |
| `Karabiner/karabiner.edn` | `~/.config/karabiner.edn` |
| `hammerspoon/` | `~/.hammerspoon` |
| `starship.toml` | `~/.config/starship.toml` |
| `ghostty/config`, `ghostty/themes/` | `~/.config/ghostty/` |
| `zed/settings.json`, `zed/keymap.json` | `~/.config/zed/` |
| `vscode/settings.json` | `~/Library/Application Support/Code/User/settings.json` |
| `scripts/obsidian-capture.py` | `~/.local/bin/obsidian-capture` |

To add a new config, put it in the repo, add a line to `LINKS` in `setup.sh`
and run `./setup.sh links`.

## Directory Structure

The `folders` step creates:

```
~/Documents/
├── dev/         # Development projects
├── notebooks/   # Jupyter notebooks or notes
├── admin/       # Administrative files
└── projects/    # General projects
```

## Configuration Files

- **`bootstrap.sh`** - Fresh-Mac entry point: clones the repo and runs `setup.sh`
- **`setup.sh`** - Idempotent setup steps and `doctor` (see [Usage](#usage))
- **`.zshrc`** - Zsh shell configuration (loads the modules in `zsh/`, see `ZSH_CONFIG.md`)
- **`gitconfig`** - Git global configuration
- **`Brewfile`** - Homebrew packages list
- **`Karabiner/karabiner.edn`** - Keyboard mappings (source of truth; compiled by Goku)
- **`hammerspoon/`** - Hammerspoon (Lua) automation config
- **`keyboard-maestro/`** - Exported Keyboard Maestro macros (see `scripts/export-km-macros.sh`)
- **`scripts/`** - Helper scripts and plain-text AppleScript sources
- **`scripts/macos-defaults.sh`** - macOS `defaults write` settings (safe to re-run)
- **`starship.toml`**, **`ghostty/`** - Prompt and terminal configuration
- **`zed/`** - Zed editor configuration
- **`vscode/settings.json`** - VS Code settings (symlinked into VS Code's user directory)

## Keyboard layers (Karabiner)

Defined in `Karabiner/karabiner.edn`, compiled with [Goku](https://github.com/yqrashawn/GokuRakuJoudo). A `karabiner.edn` change is applied automatically when the goku watch service is running (`brew services start goku`), and validated in CI by `.github/workflows/karabiner-check.yml`.

| Layer | Trigger | Purpose |
|---|---|---|
| Caps layer | hold Caps Lock (tap = Esc) | vim-style navigation, selection, editing; `0`/`e` = line start/end, `g`/`⇧g` = document top/bottom, `t`/`⇧t` = next/prev tab, `u`/`r` = undo/redo |
| Tab layer | hold Tab (tap = Tab) | symbols (`h l j k n m` = `[ ] { } ( )`) and code digraphs (`y u p` = `->` `=>` `!=`); `i` = save to Obsidian inbox, `⇧i` = save clipboard there |
| `w`-layer | hold `w` + key | Hammerspoon window management (`h/l` move one half-screen slot across displays, `j/k` bottom/top half, `m` maximize, `u/i/o` thirds, `y/p` two-thirds, `c` center) |
| `q`-layer | hold `q` + key | app launcher via `open -a`: `k` Chrome, `j` VS Code, `l` Ghostty, `f` Finder, `s` Spotify, `n` Obsidian, `m` Messages, `e` Claude, `w` Slack, `o` Outlook, `i` Teams, `t` Todoist |
| `f`-layer | hold `f` + key | right-hand numpad (`u i o`/`j k l`/`m , .` = 7-9/4-6/1-3, `n` = 0, `h` = decimal comma) |
| `.`-layer | hold `.` + key | dev symbols awkward on the Norwegian layout (`j k l` = `/ \ \|`, `u i` = `< >`, `h o p` = `! = ?`, `m` = `$`, `y n` = `` ` `` `~`) |
| `x`-layer | hold `x` + key | system: volume (`j/k/m`), brightness (`h/l`), screenshots (`o/p/i`), lock screen (`u`), dark-mode toggle (`d`) |
| Hyper | hold right ⌘ (tap = right ⌘) | ⌘⌃⌥⇧ — private hotkey namespace for Hammerspoon/Keyboard Maestro. A tap is app-specific in Chrome (⌘L, address bar), Spotify (⌘L, search) and VS Code (⌘P, quick open) |
| Media keys | play/next/prev | handled by macOS (whatever is playing). Spotify extras: fn+play = shuffle, fn+next = repeat, ⇧+volume = Spotify volume |
| Quit guard | ⌘Q | press twice to quit an app |

Note: `q`-, `w`-, `f`-, `.`- and `x`-layers are simultaneous-key layers ("simlayers"): they fire when the second key goes down within `:simlayer-threshold` (150 ms) while the letter is still held. If layers fire by accident while typing, lower it; if they're hard to trigger, raise it.

## Saving to the Obsidian inbox

Hold `tab` and press `i` to append a timestamped entry to your inbox note:

| Situation | What's saved |
|---|---|
| Text selected | The text. In Chrome also the page title and link |
| Chrome in front, nothing selected | Page title and link, without tracking parameters |
| Anything else | The clipboard |

`tab`+`⇧`+`i` always saves the clipboard, e.g. a link you've copied in Chrome.
A notification shows what was saved. The work is done by
`scripts/obsidian-capture.py`; Obsidian doesn't need to be running.

One-time setup:

1. Link the script: `./setup.sh links`
2. Point it at your inbox note (the note must exist; the path stays out of git):
   ```bash
   echo "$HOME/path/to/vault/Inbox.md" > ~/.config/obsidian-inbox
   ```
3. In Alfred (needs the Powerpack), go to Workflows → `+` → Blank Workflow and add:
   - **Triggers → Hotkey**: click the hotkey field and press `tab`+`i` (it shows
     as ⌃⌥⇧⌘S). Set *Argument* to **Selection in macOS**.
   - **Actions → Run Script**, connected to the hotkey: language `/bin/zsh`,
     **with input as argv**, script `"$HOME/.local/bin/obsidian-capture" "$1"`
4. Press `tab`+`i` in Chrome and allow Alfred to control Chrome when macOS asks.
   Notifications come from **Script Editor**; if none appear, allow them in System
   Settings → Notifications.

## Automation under version control

- **Hammerspoon**: config lives in `hammerspoon/init.lua`, symlinked to `~/.hammerspoon` — it's Lua code, so it's fully version-controlled. It handles the `w`-layer window layouts; Hyper+R reloads, and the config also reloads itself when a `.lua` file changes.
- **AppleScript**: keep sources as plain-text `.applescript` files in `scripts/` (not binary `.scpt`). Run and capture output with `osascript scripts/foo.applescript > result.txt`.
- **Keyboard Maestro**: run `scripts/export-km-macros.sh` to export every macro group as a diffable `.kmmacros` XML file into `keyboard-maestro/` and auto-commit changes. Trigger it from a KM macro on a timer or a `launchd`/cron job to keep it current.

## Troubleshooting

Start with `./setup.sh doctor` — it lists everything that's missing or broken.

### Setup script fails

**Issue**: Script exits with error about undefined variables or command failures

**Solution**: The script uses strict error checking (`set -e`, `set -u`, `set -o pipefail`). Check the error message for:
- Missing required commands (ensure curl, git are installed)
- Network connectivity issues
- Permission problems

Once fixed, re-run just the failed step (e.g. `./setup.sh shell`) — everything
is idempotent. A failing Brewfile entry doesn't stop the rest of the setup; it's
reported as a warning, and `doctor` flags it until `./setup.sh brew` succeeds.

### Homebrew installation fails

**Issue**: Homebrew doesn't install or configure correctly

**Solution**:
- Ensure you have administrator/sudo access
- Check your internet connection
- Manually install Homebrew first:
  ```bash
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  ```
- Run the setup script again

### Where did my old config file go?

**Issue**: `links` printed `Backed up ~/.gitconfig → ~/.dotfiles-backup/...`

**Solution**: Any existing file, directory or foreign symlink in the way of a
link is moved to `~/.dotfiles-backup/<timestamp>/` (same relative path as under
`~`). Copy anything you want to keep into the repo version, then delete the
backup folder.

### Oh-My-Zsh conflicts

**Issue**: Oh-My-Zsh installation interferes with existing setup

**Solution**:
- The installer runs `--unattended` with `KEEP_ZSHRC=yes`, so it neither
  switches your shell nor replaces the symlinked `~/.zshrc`
- To reinstall: `rm -rf ~/.oh-my-zsh` and run `./setup.sh shell`

### Karabiner-Elements not working

**Issue**: Keyboard mappings don't apply

**Solution**:
1. Ensure Karabiner-Elements is installed: `brew list karabiner-elements`
2. Open Karabiner-Elements once and grant the permissions it asks for in
   System Settings → Privacy & Security. Goku needs the config file the app
   creates on first launch, so on a fresh Mac the `karabiner` step is skipped
   until then.
3. Run `./setup.sh karabiner` (compiles with goku and starts the watch service)
4. Check the goku watch service is running: `brew services list | grep goku`
5. Check Karabiner-Elements app for any error messages

### Permission denied errors

**Issue**: Cannot create directories or symbolic links

**Solution**:
- Ensure you have write permissions to `~/.config` and home directory
- Check if files are locked or in use by other applications
- Run: `chmod +x setup.sh` if script is not executable

### Zed editor configuration not applied

**Issue**: Zed settings don't appear

**Solution**:
- Ensure Zed is installed via Homebrew: `brew install zed`
- Check that `~/.config/zed/` directory exists
- Verify symbolic links: `ls -la ~/.config/zed/`
- Restart Zed editor

### `code` command not found

**Issue**: `v`, `c`, or `git commit` fail with `command not found: code`

**Solution**:
- The `visual-studio-code` cask installs the `code` CLI on PATH; confirm with
  `which code`
- If it's missing, open VS Code and run **Shell Command: Install 'code' command
  in PATH** from the Command Palette (⇧⌘P)
- Restart your terminal afterwards

### Holding `j`/`k` in Vim mode doesn't scroll

**Issue**: Holding a key in VS Code's Vim mode moves the cursor once and stops

**Cause**: macOS treats press-and-hold as "show the accent picker" rather than
"repeat the key", so VS Code never receives the repeats.

**Solution**:
```bash
./scripts/macos-defaults.sh   # or: defaults write com.microsoft.VSCode ApplePressAndHoldEnabled -bool false
```
Then **quit VS Code completely (⌘Q)** and reopen — a window reload is not enough.

Repeat speed itself is a separate, system-wide setting under System Settings →
Keyboard ("Key repeat rate" and "Delay until repeat").

### VS Code settings not applied

**Issue**: Settings from `vscode/settings.json` don't show up

**Solution**:
- Verify the symlink: `ls -la "$HOME/Library/Application Support/Code/User/settings.json"`
- If it's missing, run `./setup.sh links` (previous settings are moved to
  `~/.dotfiles-backup/`)
- Restart VS Code

### Path issues after installation

**Issue**: Commands like `brew` not found after installation

**Solution**:
- Restart your terminal or run: `exec zsh` (`zsh/environment.zsh` puts
  Homebrew on PATH)
- Check that Homebrew is in your PATH: `echo $PATH`
- For Apple Silicon Macs, ensure `/opt/homebrew/bin` is in PATH
- For Intel Macs, ensure `/usr/local/bin` is in PATH

## Updating

To update your dotfiles:

```bash
dot          # alias: cd to the dotfiles repo
git pull
./setup.sh
```

## Customization

- Edit `.zshrc` for shell customization
- Modify `Brewfile` to add/remove packages
- Update `Karabiner/karabiner.edn` for custom keyboard mappings
- Configure Zed settings in `zed/settings.json`
- Configure VS Code settings in `vscode/settings.json`

## Uninstalling

To remove the symbolic links:

```bash
rm ~/.zshrc ~/.gitconfig ~/.hammerspoon
rm ~/.config/karabiner.edn ~/.config/starship.toml
rm ~/.config/ghostty/config ~/.config/ghostty/themes
rm ~/.config/zed/settings.json ~/.config/zed/keymap.json
rm "$HOME/Library/Application Support/Code/User/settings.json"
rm ~/.local/bin/obsidian-capture
brew services stop goku
```

Originals replaced during setup are in `~/.dotfiles-backup/` if you want them
back. This does not uninstall Homebrew or installed packages.

## Contributing

This is a personal dotfiles repository, but feel free to fork and adapt for your own use.

## License

MIT License - feel free to use and modify as needed.
