#!/usr/bin/env zsh
# ============================================================================
# Dotfiles setup
# ============================================================================
# Usage: ./setup.sh [step ...]       (no step = all)
#
# Every step is idempotent, so re-running is always safe. Existing files that
# would be replaced by a symlink are moved to ~/.dotfiles-backup/<timestamp>/
# instead of prompting.
# ============================================================================

set -euo pipefail

# Resolve the repo from this script's own location, so the clone can live anywhere
DOTFILES_DIR="${0:A:h}"
BACKUP_DIR="${HOME}/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
ZSH_CUSTOM="${ZSH_CUSTOM:-${HOME}/.oh-my-zsh/custom}"

# Symlinks: <path in repo>  <target>
LINKS=(
  .zshrc                   "${HOME}/.zshrc"
  gitconfig                "${HOME}/.gitconfig"
  Karabiner/karabiner.edn  "${HOME}/.config/karabiner.edn"
  hammerspoon              "${HOME}/.hammerspoon"
  starship.toml            "${HOME}/.config/starship.toml"
  ghostty/config           "${HOME}/.config/ghostty/config"
  ghostty/themes           "${HOME}/.config/ghostty/themes"
  zed/settings.json        "${HOME}/.config/zed/settings.json"
  zed/keymap.json          "${HOME}/.config/zed/keymap.json"
  vscode/settings.json     "${HOME}/Library/Application Support/Code/User/settings.json"
  scripts/obsidian-capture.py  "${HOME}/.local/bin/obsidian-capture"
)

# Oh-My-Zsh custom plugins referenced in zsh/plugins.zsh
OMZ_PLUGINS=(
  zsh-users/zsh-autosuggestions
  zsh-users/zsh-syntax-highlighting
  zsh-users/zsh-completions
  Aloxaf/fzf-tab
)

FOLDERS=(
  "${HOME}/Documents/dev"
  "${HOME}/Documents/notebooks"
  "${HOME}/Documents/admin"
  "${HOME}/Documents/projects"
)

KARABINER_JSON="${HOME}/.config/karabiner/karabiner.json"

# ----------------------------------------------------------------------------
# Output helpers
# ----------------------------------------------------------------------------
header() { print -P "\n%B%F{214}==> $1%f%b"; }
ok()     { print -P "  %F{green}✓%f $1"; }
info()   { print -P "  %F{blue}→%f $1"; }
warn()   { print -P "  %F{yellow}!%f $1"; }
fail()   { print -P "  %F{red}✗%f $1"; }
pretty() { print -r -- "${1/#$HOME/~}"; }

# ----------------------------------------------------------------------------
# Steps
# ----------------------------------------------------------------------------

# Put brew on PATH for this process (fresh installs aren't on PATH yet)
load_brew() {
  local brew
  for brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [[ -x $brew ]]; then
      eval "$("$brew" shellenv)"
      return 0
    fi
  done
  return 1
}

step_brew() {
  header "🍺 Homebrew"
  if ! command -v brew &>/dev/null && ! load_brew; then
    info "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    load_brew
  fi
  ok "brew $(brew --version | head -1 | cut -d' ' -f2)"

  info "Installing missing packages from Brewfile..."
  # --no-upgrade: setup only installs what's missing. Upgrades can bump major
  # versions (new licenses) or need admin rights; run `brew upgrade` deliberately.
  # Don't abort the whole setup if a single formula/cask fails to install.
  if brew bundle --no-upgrade --file="${DOTFILES_DIR}/Brewfile"; then
    ok "Brewfile installed"
  else
    warn "Some Brewfile entries failed — see above, then re-run: ./setup.sh brew"
  fi
}

# Prints: ok | missing | broken | elsewhere | exists
link_status() {
  local src=$1 dst=$2
  if [[ -L $dst ]]; then
    if [[ ${dst:A} == ${src:A} ]]; then
      echo ok
    elif [[ ! -e $dst ]]; then
      echo broken
    else
      echo elsewhere
    fi
  elif [[ -e $dst ]]; then
    echo exists
  else
    echo missing
  fi
}

backup() {
  local dst=$1
  local rel=${dst#${HOME}/}
  mkdir -p "${BACKUP_DIR}/${rel:h}"
  mv "$dst" "${BACKUP_DIR}/${rel}"
  warn "Backed up $(pretty "$dst") → $(pretty "${BACKUP_DIR}/${rel}")"
}

step_links() {
  header "🔗 Symlinks"
  local rel dst src
  for rel dst in "${LINKS[@]}"; do
    src="${DOTFILES_DIR}/${rel}"
    case $(link_status "$src" "$dst") in
      ok)               ok "$(pretty "$dst")"; continue ;;
      broken)           rm "$dst" ;;
      elsewhere|exists) backup "$dst" ;;
    esac
    mkdir -p "${dst:h}"
    ln -sfn "$src" "$dst"
    ok "$(pretty "$dst") → ${rel}"
  done
}

step_shell() {
  header "💻 Oh-My-Zsh"
  if [[ -d "${HOME}/.oh-my-zsh" ]]; then
    ok "Oh-My-Zsh"
  else
    info "Installing Oh-My-Zsh..."
    # KEEP_ZSHRC: don't let the installer replace the symlinked ~/.zshrc
    KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
  fi

  local repo name
  for repo in "${OMZ_PLUGINS[@]}"; do
    name=${repo:t}
    if [[ -d "${ZSH_CUSTOM}/plugins/${name}" ]]; then
      ok "plugin ${name}"
    else
      info "Installing plugin ${name}..."
      git clone --quiet --depth=1 "https://github.com/${repo}" "${ZSH_CUSTOM}/plugins/${name}"
      ok "plugin ${name}"
    fi
  done
}

step_macos() {
  header "🍎 macOS defaults"
  "${DOTFILES_DIR}/scripts/macos-defaults.sh"
}

step_folders() {
  header "📁 Folders"
  local dir
  for dir in "${FOLDERS[@]}"; do
    mkdir -p "$dir"
    ok "$(pretty "$dir")"
  done
}

step_karabiner() {
  header "⌨️  Karabiner (goku)"
  if ! command -v goku &>/dev/null; then
    warn "goku not installed — run: ./setup.sh brew"
    return 0
  fi
  # goku merges into Karabiner's own config, which only exists after the app has run once
  if [[ ! -f $KARABINER_JSON ]]; then
    warn "Open Karabiner-Elements once (and grant permissions), then run: ./setup.sh karabiner"
    return 0
  fi
  goku
  ok "karabiner.edn compiled"
  # Keep goku watching karabiner.edn so edits apply on save
  brew services start goku &>/dev/null || brew services restart goku &>/dev/null
  ok "goku watch service running"
}

step_doctor() {
  header "🩺 Doctor"
  local problems=0 rel dst state

  for rel dst in "${LINKS[@]}"; do
    state=$(link_status "${DOTFILES_DIR}/${rel}" "$dst")
    if [[ $state == ok ]]; then
      ok "$(pretty "$dst")"
    else
      fail "$(pretty "$dst") (${state})"
      (( ++problems ))
    fi
  done

  if [[ -d "${HOME}/.oh-my-zsh" ]]; then
    ok "Oh-My-Zsh"
  else
    fail "Oh-My-Zsh not installed"
    (( ++problems ))
  fi
  local repo
  for repo in "${OMZ_PLUGINS[@]}"; do
    if [[ -d "${ZSH_CUSTOM}/plugins/${repo:t}" ]]; then
      ok "plugin ${repo:t}"
    else
      fail "plugin ${repo:t} not installed"
      (( ++problems ))
    fi
  done

  if command -v brew &>/dev/null || load_brew; then
    if brew bundle check --no-upgrade --file="${DOTFILES_DIR}/Brewfile" &>/dev/null; then
      ok "Brewfile satisfied"
    else
      fail "Brewfile has missing packages (details: brew bundle check --verbose --file=${DOTFILES_DIR}/Brewfile)"
      (( ++problems ))
    fi
    if [[ $(brew services list 2>/dev/null | awk '$1 == "goku" {print $2}') == started ]]; then
      ok "goku watch service"
    else
      fail "goku watch service not running"
      (( ++problems ))
    fi
  else
    fail "Homebrew not installed"
    (( ++problems ))
  fi

  if [[ -f $KARABINER_JSON ]]; then
    ok "Karabiner-Elements config"
  else
    fail "Karabiner-Elements has not been opened yet"
    (( ++problems ))
  fi

  echo
  if (( problems )); then
    print -P "%F{yellow}${problems} problem(s) found — run ./setup.sh to fix most of them.%f"
    return 1
  fi
  print -P "%F{green}Everything looks good.%f"
}

usage() {
  cat <<USAGE
Usage: ./setup.sh [step ...]

Steps (run in this order when no step is given):
  brew       Install Homebrew and everything in the Brewfile
  links      Symlink config files into place (existing files are backed up)
  shell      Install Oh-My-Zsh and its custom plugins
  macos      Apply macOS defaults (scripts/macos-defaults.sh)
  folders    Create ~/Documents/{dev,notebooks,admin,projects}
  karabiner  Compile karabiner.edn with goku and start the watch service

Other:
  doctor     Check what's installed/linked, without changing anything
  help       Show this message
USAGE
}

# ----------------------------------------------------------------------------
# Main
# ----------------------------------------------------------------------------
ALL_STEPS=(brew links shell macos folders karabiner)

main() {
  local steps=("$@")
  if (( ${#steps} == 0 )) || [[ ${steps[1]} == all ]]; then
    steps=("${ALL_STEPS[@]}" doctor)
  fi

  local step
  for step in "${steps[@]}"; do
    case $step in
      brew|links|shell|macos|folders|karabiner|doctor) "step_${step}" ;;
      help|-h|--help) usage ;;
      *) usage; echo; echo "Unknown step: ${step}" >&2; return 1 ;;
    esac
  done
}

main "$@"
