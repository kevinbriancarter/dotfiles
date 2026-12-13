#!/usr/bin/env bash
# New Mac setup (run from macOS Terminal):
#   xcode-select --install          # if git isn't installed yet; finish the dialog first
#   git clone https://github.com/kevinbriancarter/dotfiles ~/dotfiles && ~/dotfiles/bootstrap.sh
# Safe to re-run.
set -euo pipefail
DOTFILES="$(cd "$(dirname "$0")" && pwd)"

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
step() { printf '\n\033[1;32m%s\033[0m\n' "$*"; }

# 1. Xcode Command Line Tools (git, compilers)
if ! xcode-select -p >/dev/null 2>&1; then
  log "Installing Xcode Command Line Tools — finish the dialog, then re-run this script."
  xcode-select --install
  exit 0
fi

# 2. Ask for the admin password ONCE, and keep sudo alive while this script runs.
#    (Some casks run .pkg installers that need sudo; typing a password at a prompt
#     buried inside chezmoi/brew output is unreliable.)
log "Admin password (once) — used for app installers and Touch ID for sudo"
sudo -v
while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done 2>/dev/null &

# 3. Homebrew
if [[ ! -x /opt/homebrew/bin/brew ]]; then
  log "Installing Homebrew"
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

# 4. chezmoi does the rest:
#    - asks: work Mac? git name/email? (once; stored in ~/.config/chezmoi, not git)
#    - writes ~/.zshrc, ~/.config/* (Ghostty, Starship, git, mise, …)
#    - runs brew bundle (apps + tools), fixes zsh-completions permissions,
#      mise install (languages, az, gh, terraform…), Touch ID for sudo (personal Mac)
brew list chezmoi >/dev/null 2>&1 || brew install chezmoi
git -C "$DOTFILES" config core.hooksPath .githooks   # secret/IP guard on commit
log "Applying dotfiles from $DOTFILES"
chezmoi init --apply --source "$DOTFILES"

# 5. macOS preferences (Finder, Dock, keyboard, screenshots)
log "Applying macOS defaults"
"$DOTFILES/macos-defaults.sh"

step "Done. A few things macOS won't let a script do — about 5 minutes:"
cat <<'TODO'
  1. Open Ghostty (Applications). Use it from now on instead of Terminal.
  2. Allow App Management for Ghostty — lets Homebrew update apps without errors.
     This opens the page; switch Ghostty on:
       open "x-apple.systempreferences:com.apple.preference.security?Privacy_AppBundles"
  3. Sign in to 1Password, then:  gh auth login
  4. SSH host for ccode — add to ~/.ssh/config:
       Host ccode
         HostName <the ClaudeCode VM's DNS name — see kb: network/dns>
  5. First time you press Cmd+` (Ghostty drop-down terminal), click Allow for Accessibility.
  6. Work Mac only: Touch ID for sudo is NOT automatic — see README if IT allows it.
Full checklist: ~/dotfiles/README.md → "After bootstrap"
TODO
