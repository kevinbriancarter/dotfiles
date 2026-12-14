# dotfiles

Kevin's Mac setup — **chezmoi** for config files, **Homebrew** for apps and shell tools,
**mise** for languages and dev CLIs. Shell is plain **zsh** (no Oh My Zsh) with **Starship**,
in **Ghostty**, themed **Nord** everywhere.

## New Mac

In macOS **Terminal**:
```bash
# Personal Mac: sign in to the App Store first (App Store apps are installed with `mas`)
xcode-select --install     # only if git isn't there yet; finish the dialog first
git clone https://github.com/kevinbriancarter/dotfiles ~/dotfiles
~/dotfiles/bootstrap.sh    # asks for your admin password once, then: work Mac? / git name / git email
```
Takes ~20–30 min (mostly app downloads). Safe to re-run if anything fails.

### What bootstrap does for you
| Thing | How |
|---|---|
| Homebrew, apps, CLI tools, fonts | `brew bundle` from `home/.chezmoitemplates/Brewfile` (skips apps already installed outside brew; App Store apps via `mas`, personal Mac only) |
| Languages + dev CLIs (node, python, go, az, gh, terraform…) | `mise install` |
| zsh, Starship, Ghostty, git, bat, atuin, nano… configs | chezmoi |
| zsh `compinit: insecure directories` warning | brew step fixes `/opt/homebrew/share` permissions |
| Servers show `xterm-256color` over SSH (colored prompts) | Ghostty `shell-integration-features = ssh-env,no-ssh-terminfo` |
| `sudo nano` works in Ghostty | Ghostty `shell-integration-features = …,sudo` |
| Touch ID for sudo | `run_once_after_30-touchid-sudo.sh` (**personal Mac only**) |
| Finder / Dock / keyboard prefs | `macos-defaults.sh` |
| Secret / IP guard on commits | `git config core.hooksPath .githooks` |

### After bootstrap (manual — macOS won't let a script do these)
- [ ] **Open Ghostty** and use it from now on.
- [ ] **App Management for Ghostty** (lets brew update apps): run
      `open "x-apple.systempreferences:com.apple.preference.security?Privacy_AppBundles"` and switch Ghostty on.
      (If the link doesn't land there: System Settings → Privacy & Security → App Management.)
- [ ] **Accessibility for Ghostty**: macOS asks the first time you press Cmd+` (drop-down terminal). Click Allow.
- [ ] **1Password**: sign in. Then `gh auth login`.
- [ ] **SSH hosts**: add `Host ccode` / `HostName <dns name>` to `~/.ssh/config` (hostnames stay out of this public repo).
- [ ] **Changed the Ghostty config later?** Quit Ghostty with Cmd+Q and reopen. A new tab doesn't reload it.

### Touch ID for sudo on the work Mac (only if IT allows PAM changes)
```bash
sudo cp /etc/pam.d/sudo_local.template /etc/pam.d/sudo_local
sudo sed -i '' -E 's/^#[[:space:]]*(auth[[:space:]]+sufficient[[:space:]]+pam_tid\.so)/\1/' /etc/pam.d/sudo_local
sudo -k; sudo -v      # should prompt for Touch ID
```

## Health check & cleanup: `mac-tidy`

Installed to `~/.local/bin/mac-tidy` on every Mac (so it works on the work Mac with no help):

```bash
mac-tidy           # read-only report — changes nothing
mac-tidy --clean   # same checks; asks [y/N] before each fix
```

It checks: Homebrew vs the Brewfile (missing / extra / outdated / leftover dependencies / `brew doctor`),
hand-installed apps that have a Homebrew cask (offers `--adopt`), old shell setup (Oh My Zsh, p10k, pyenv, nvm),
big caches (Homebrew, npm, NuGet, uv, Go, pip, Firefox, Chrome), installers in Downloads,
data and login items left behind by deleted apps, likely secrets in `~/.zsh_history` (count only),
and dotfiles drift (`chezmoi status`, repo behind GitHub, `mise doctor`).

Run it every month or two, and after uninstalling apps. On the work Mac, anything it lists as
"not in the Brewfile" that you need: add it to the Brewfile on the personal Mac, push, then `chezmoi update`.

## Day to day

| Do this | Command |
|---|---|
| Edit a managed file | `chezmoi edit ~/.zshrc` (or edit under `~/dotfiles/home/` directly) |
| See what would change | `chezmoi diff` |
| Apply | `chezmoi apply` |
| Pull changes from the other Mac | `chezmoi update` |
| Start managing a new file | `chezmoi add ~/.config/foo/bar.toml` |
| Add an app | edit `home/.chezmoitemplates/Brewfile`, then `chezmoi apply` (runs `brew bundle`) |
| Add a language/tool | `mise use -g <tool>@<version>` (writes `~/.config/mise/config.toml`), then `chezmoi re-add` |
| Measure shell startup | `time zsh -i -c exit` · profile: `ZPROF=1 zsh -i -c exit` |

## Layout

```
.chezmoiroot                 → "home" (chezmoi source lives in home/)
bootstrap.sh                 first-run script
macos-defaults.sh            Finder/Dock/keyboard prefs (bootstrap runs it)
home/
  .chezmoi.toml.tmpl         per-machine prompts (isWork, name, email)
  .chezmoiignore             work.zsh only on work Mac, personal.zsh only on personal
  .chezmoitemplates/Brewfile apps + shell tools (templated work/personal)
  run_onchange_before_10-brew-bundle.sh.tmpl   runs brew bundle when Brewfile changes
  run_onchange_after_20-mise-install.sh.tmpl   runs mise install when mise config changes
  run_once_after_30-touchid-sudo.sh.tmpl       Touch ID for sudo, once (personal Mac only)
  dot_zshenv  dot_zprofile  dot_zshrc.tmpl
  dot_config/
    zsh/{env,aliases,functions,personal,work}.zsh
    starship.toml  ghostty/config  git/{config.tmpl,ignore}
    mise/config.toml  bat/config  atuin/config.toml
    yazi/  lazygit/  television/  zellij/
```

## Commit guard

`.githooks/pre-commit` runs **gitleaks** on staged changes and blocks private IPs
(10/8, 172.16/12, 192.168/16) and internal homelab hostnames (the `lan` subdomain), so the repo stays safe
to keep public. `bootstrap.sh` turns it on; on an existing clone run
`git config core.hooksPath .githooks`. Bypass with `git commit --no-verify`.

## Ghostty keys worth knowing
| Key | Does |
|---|---|
| Cmd+C | copy **plain** text (selecting alone doesn't copy) |
| Cmd+Shift+C | copy with colors/formatting |
| Cmd+Shift+M | toggle mouse capture — use it to Cmd+click links inside tmux / Claude Code over SSH, then press again |
| Cmd+` | drop-down quick terminal |
| Cmd+Shift+, | reload Ghostty config (or quit with Cmd+Q and reopen) |

## Work vs personal

- Anything templated (`*.tmpl`) can branch on `{{ if .isWork }}`.
- `~/.config/zsh/work.zsh` / `personal.zsh` hold machine-type aliases.
- Secrets and truly one-off stuff → `~/.zshrc.local` (never committed).
