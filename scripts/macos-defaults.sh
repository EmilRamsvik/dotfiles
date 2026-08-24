#!/usr/bin/env bash
# ============================================================================
# macOS defaults
# ============================================================================
# Run on its own with ./scripts/macos-defaults.sh, or let setup.sh call it.
# Every setting here is idempotent — re-running is safe.
# ============================================================================

set -e
set -u
set -o pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "Not macOS — skipping macOS defaults"
  exit 0
fi

# ----------------------------------------------------------------------------
# Hold-to-repeat in VS Code (required for Vim mode)
# ----------------------------------------------------------------------------
# By default macOS reads press-and-hold as "open the accent picker" instead of
# "repeat the key". In VSCodeVim that means holding j or k moves the cursor a
# single line and then stops. Disabling press-and-hold restores key repeat, so
# holding j/k scrolls continuously.
#
# Deliberately scoped to VS Code rather than -g: the accent picker keeps
# working in every other app. Little is lost inside VS Code on the Norwegian
# layout, where æ/ø/å are real keys rather than press-and-hold accents.
echo "⌨️  Enabling hold-to-repeat in VS Code (for Vim mode)..."
defaults write com.microsoft.VSCode ApplePressAndHoldEnabled -bool false

echo "✅ macOS defaults applied."
echo "   Quit VS Code completely (⌘Q) and reopen it for this to take effect."
