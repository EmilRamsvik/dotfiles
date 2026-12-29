#!/usr/bin/env zsh
# ============================================================================
# Fresh-Mac bootstrap: clone the dotfiles and run setup.sh
# ============================================================================
#   zsh -c "$(curl -fsSL https://raw.githubusercontent.com/EmilRamsvik/dotfiles/master/bootstrap.sh)"
#
# Clones into ~/dotfiles (override with DOTFILES_DIR=...). Any arguments are
# passed on to setup.sh. Safe to re-run: an existing clone is pulled instead.
# ============================================================================

set -euo pipefail

REPO_URL="https://github.com/EmilRamsvik/dotfiles.git"
DOTFILES_DIR="${DOTFILES_DIR:-${HOME}/dotfiles}"

# git ships with the Xcode Command Line Tools
if ! xcode-select -p &>/dev/null; then
  echo "Installing Xcode Command Line Tools — accept the dialog; this script waits for it..."
  xcode-select --install
  until xcode-select -p &>/dev/null; do sleep 5; done
fi

if [[ -d "${DOTFILES_DIR}/.git" ]]; then
  echo "Updating existing clone in ${DOTFILES_DIR}..."
  git -C "$DOTFILES_DIR" pull --ff-only
else
  echo "Cloning dotfiles into ${DOTFILES_DIR}..."
  git clone "$REPO_URL" "$DOTFILES_DIR"
fi

exec "${DOTFILES_DIR}/setup.sh" "$@"
