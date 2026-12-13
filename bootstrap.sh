#!/usr/bin/env bash
# New Mac setup:  git clone https://github.com/<you>/dotfiles ~/dotfiles && ~/dotfiles/bootstrap.sh
set -euo pipefail
DOTFILES="$(cd "$(dirname "$0")" && pwd)"

log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }

# 1. Xcode Command Line Tools (git, compilers)
if ! xcode-select -p >/dev/null 2>&1; then
  log "Installing Xcode Command Line Tools — finish the dialog, then re-run this script."
  xcode-select --install
  exit 0
fi

# 2. Homebrew
if [[ ! -x /opt/homebrew/bin/brew ]]; then
  log "Installing Homebrew"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

# 3. chezmoi, then let it do everything else:
#    - asks: work Mac? git name/email? (once, stored locally)
#    - writes ~/.zshrc, ~/.config/*, etc.
#    - runs brew bundle (Brewfile) and mise install
brew list chezmoi >/dev/null 2>&1 || brew install chezmoi
git -C "$DOTFILES" config core.hooksPath .githooks   # secret/IP guard on commit
log "Applying dotfiles from $DOTFILES"
chezmoi init --apply --source "$DOTFILES"

log "Done. Optional next steps:"
echo "  ./macos-defaults.sh          # Finder/Dock/keyboard prefs"
echo "  atuin import zsh             # import old history (scrub secrets first)"
echo "  open -a Ghostty"
