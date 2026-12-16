# dotfiles

My macOS setup, kept in one repository so every Mac I use behaves the same way and a new one can be set up with a single command.

It covers the shell, terminal, prompt, command-line tools, applications, developer runtimes, git configuration and a handful of macOS preferences. The goals, in order:

1. **Fast.** A new shell is ready in under 100 ms. No framework, no plugin manager, nothing that forks a process at startup if it can be cached.
2. **Reproducible.** A blank Mac becomes a working one with `bootstrap.sh`, a password prompt and about 20 minutes of downloads.
3. **Readable.** Plain config files in their usual formats, so each tool's own documentation still applies.
4. **Safe to publish.** No secrets, hostnames or private addresses live here, and a pre-commit hook enforces that.

---

## The stack

| Layer | Choice | Why |
|---|---|---|
| Dotfile manager | [chezmoi](https://www.chezmoi.io) | Templates for per-machine differences, scripts that run when their inputs change, and answers that stay local instead of in git. Simpler to live with than Nix/Home Manager; more capable than GNU Stow. |
| Packages and apps | [Homebrew](https://brew.sh) via a Brewfile | The standard way to install Mac apps and CLI tools. Parallel downloads make it reasonably quick. App Store-only apps are installed with [`mas`](https://github.com/mas-cli/mas). |
| Languages and dev CLIs | [mise](https://mise.jdx.dev) | One tool for Node, Python, Go, Terraform, kubectl and others, with per-project versions. Replaces nvm, pyenv and friends. Runs in *shims* mode, so it adds nothing to shell startup. |
| Python tooling | [uv](https://docs.astral.sh/uv/) | Virtual environments and Python CLIs. mise provides the interpreter. |
| Terminal | [Ghostty](https://ghostty.org) | Fast, native macOS app, configured with a single text file. |
| Shell | zsh, no framework | Standard on macOS and compatible with the bash snippets that appear everywhere. Three plugins, loaded directly from Homebrew. |
| Prompt | [Starship](https://starship.rs) | A two-line powerline prompt (directory and git on the left; language, cloud context, exit status and duration on the right). Configured in TOML. |
| History | [atuin](https://atuin.sh) | Searchable, local SQLite history on Ctrl-R. Sync is off. |
| Theme | [Nord](https://www.nordtheme.com) | The same palette in Ghostty, Starship, bat, delta, fzf and zellij. |
| Font | JetBrains Mono (built into Ghostty) | Ghostty ships it with Nerd Font icons included, so the prompt and `eza` icons work with nothing extra to install. |

---

## Quick start

On a new Mac, in Terminal:

```bash
xcode-select --install                     # skip if git is already installed
git clone https://github.com/kevinbriancarter/dotfiles ~/dotfiles
~/dotfiles/bootstrap.sh
```

If you're choosing the full setup, sign in to the App Store first, since a few apps come from there.

The script asks for your admin password once, then three questions:

- **Core or full setup?** The core setup installs the shared tools and apps. The full setup adds the optional apps and extras (see [Applications](#applications)).
- **Git name** and **git email** for this machine.

The answers are stored in `~/.config/chezmoi/chezmoi.toml` on that Mac and never committed. The script is safe to re-run if anything fails part-way.

### What bootstrap does

1. Installs the Xcode Command Line Tools (if needed) and Homebrew.
2. Installs chezmoi and applies this repository, which:
   - writes the shell, terminal, prompt, git and tool configs into `~` and `~/.config`;
   - runs `brew bundle` to install everything in the Brewfile, skipping apps already installed some other way;
   - fixes the Homebrew directory permissions that would otherwise trigger zsh's "insecure directories" warning;
   - runs `mise install` for the languages and developer CLIs;
   - in the full setup, enables Touch ID for `sudo`.
3. Applies macOS preferences from `macos-defaults.sh`.
4. Enables the pre-commit guard for this repository.
5. Prints the short list of steps macOS doesn't allow a script to do.

### After bootstrap

macOS reserves a few permissions for the user. These take about five minutes:

- [ ] **Open Ghostty** and use it from now on.
- [ ] **Allow App Management for Ghostty**, so Homebrew can update apps without errors. Run
      `open "x-apple.systempreferences:com.apple.preference.security?Privacy_AppBundles"` and switch Ghostty on
      (or go to System Settings → Privacy & Security → App Management).
- [ ] **Allow Accessibility for Ghostty** when asked. It happens the first time you press **Cmd+`** for the drop-down terminal.
- [ ] **Sign in** to 1Password, then run `gh auth login`.
- [ ] **Add your SSH hosts** to `~/.ssh/config`. Host definitions are deliberately kept out of this repository.
  Homebrew's OpenSSH comes before the macOS one on `PATH` and doesn't recognise Apple's `UseKeychain` option. If your config uses it, put `IgnoreUnknown UseKeychain` at the top of the file.
- [ ] **Full setup:** to keep network shares mounted, create `~/.config/smb-remount/config` and save each share's password (see [Keeping network shares mounted](#keeping-network-shares-mounted-full-setup)).

---

## Repository layout

chezmoi reads its source from `home/` (set by `.chezmoiroot`). File names follow chezmoi's conventions: `dot_` becomes a leading `.`, `executable_` sets the executable bit, and `.tmpl` files are rendered as templates.

```
.
├── bootstrap.sh                 One-command setup for a new Mac
├── macos-defaults.sh            Finder, Dock, keyboard, trackpad and screenshot preferences
├── .githooks/pre-commit         Blocks commits containing secrets, private IPs or private patterns
├── .gitignore                   Keeps local overrides, keys and macOS clutter out of git
├── .chezmoiroot                 Points chezmoi at home/
└── home/                        Everything that ends up in your home folder
    ├── .chezmoi.toml.tmpl       The per-machine questions (core/full, git identity)
    ├── .chezmoiignore           Leaves out files that only belong to the full setup
    ├── .chezmoitemplates/
    │   └── Brewfile             Apps and CLI tools, split into core and optional
    ├── run_onchange_before_10-brew-bundle.sh.tmpl   Runs brew bundle whenever the Brewfile changes
    ├── run_onchange_after_20-mise-install.sh.tmpl   Runs mise install whenever the mise config changes
    ├── run_once_after_30-touchid-sudo.sh.tmpl       Enables Touch ID for sudo (full setup)
    ├── run_onchange_after_40-smb-remount.sh.tmpl    Loads the SMB auto-mount agent (full setup)
    ├── dot_zshenv               Environment variables for every zsh, including scripts
    ├── dot_zprofile             PATH and Homebrew environment for login shells
    ├── dot_zshrc.tmpl           Interactive shell: history, completion, plugins, prompt
    ├── dot_local/bin/
    │   ├── executable_mac-tidy  Health check and cleanup tool (see below)
    │   └── executable_smb-remount   Remounts SMB shares that have dropped (full setup)
    ├── Library/KeyBindings/
    │   └── DefaultKeyBinding.dict   Home/End move to the start/end of the line, like on a PC keyboard
    ├── Library/LaunchAgents/
    │   └── local.smb-remount.plist.tmpl   Runs smb-remount at login, every 5 minutes and on network changes
    └── dot_config/
        ├── zsh/                 env.zsh, aliases.zsh, functions.zsh, extras.zsh
        ├── ghostty/config       Terminal settings and key bindings
        ├── starship.toml        Prompt layout and colors
        ├── git/                 config.tmpl (git + delta), ignore (global gitignore)
        ├── mise/config.toml     Global language and tool versions
        ├── atuin/config.toml    History search, with filters that keep secrets out
        ├── bat/  nano/          Pager and editor settings
        └── lazygit/ yazi/ television/ zellij/   TUI tools
```

---

## Applications

Everything is listed in [`home/.chezmoitemplates/Brewfile`](home/.chezmoitemplates/Brewfile).

**Core (every machine)**

| Category | Tools |
|---|---|
| Shell and prompt | chezmoi, mise, Starship, zoxide, fzf, atuin, zsh-autosuggestions, zsh-fast-syntax-highlighting, zsh-completions |
| Everyday CLI | eza, bat, fd, ripgrep, delta, git-lfs, dust, yazi, television, tlrc, htop, wget, coreutils, nano, neovim, gitleaks, smartmontools, fastfetch, ffmpeg, mactop |
| Network and security | iperf3, doggo, mtr, nmap, gping, telnet, OpenSSH, YubiKey Manager (ykman), Wireshark |
| Apps | Ghostty, Visual Studio Code, 1Password and its CLI, Zoom, Firefox, Rectangle, Alfred, BetterDisplay, iStat Menus, Yubico Authenticator, Sublime Text, Postman |
| Hardware utilities | Keychron Assistant, Logi Options+, DisplayLink |

**Optional (full setup)**

| Category | Apps |
|---|---|
| Development | OrbStack (Docker and Linux VMs), DBeaver, Cyberduck, Termius, Claude, Codex |
| Networking | Tailscale (the standalone build, which Tailscale recommends over the App Store one), Mullvad VPN, Windows App |
| Communication | Slack, Discord, Telegram, WhatsApp |
| Office and browser | Microsoft Word, Excel, PowerPoint, Teams and OneDrive, and Google Chrome. Kept out of the core setup, where they're often provided by device management |
| Productivity and media | Obsidian, Fantastical, Bartender, VLC, Plex, balenaEtcher |
| From the App Store (via `mas`) | 1Password for Safari, Numbers, TestFlight, WireGuard, Skitch, Paint S |

**Languages and developer CLIs (every machine, via mise)**

Node (LTS), Python 3.13, uv, Go, GitHub CLI, jq, yq, lazygit, Terraform, kubectl and the Azure CLI. Versions are set in [`home/dot_config/mise/config.toml`](home/dot_config/mise/config.toml); a project can pin its own in a `mise.toml`.

Two details make the Brewfile safe to apply to a machine that's already in use:

- **Apps installed some other way are left alone.** Before `brew bundle` runs, a script checks each cask's app against `/Applications`. Anything already there that Homebrew didn't install is skipped instead of replaced, whether it came from the App Store, a vendor installer or a management profile.
- **The Brewfile is the record.** If a tool is worth keeping, it goes in the Brewfile, or in `~/.config/brew/Brewfile.local` if it belongs to one machine only. `mac-tidy` points out anything installed that isn't listed in either.

---

## Shell

`~/.zshrc` loads in roughly 70–80 ms. The main reasons:

- **No framework.** Completion is initialised once, with its cache in `~/.cache/zsh` and a full security check at most once a day.
- **Cached tool setup.** Tools that need `eval "$(tool init zsh)"` (zoxide, fzf, atuin, Starship) have that output cached and recompiled only when the binary changes.
- **mise in shims mode,** so language versions are resolved without a hook before every prompt.
- **Homebrew's environment set statically** in `~/.zprofile`, instead of by running `brew shellenv`.

To measure or profile startup:

```bash
time zsh -i -c exit
ZPROF=1 zsh -i -c exit
```

**Key bindings and helpers**

| Key / command | Does |
|---|---|
| Ctrl-R | atuin history search (press again to cycle global / host / session / directory) |
| Ctrl-T | fzf file picker with preview |
| Alt-C | fzf jump to a directory |
| Esc Esc | add or remove `sudo` on the current or previous command |
| `cd <partial name>` | zoxide jumps to the best-matching directory you've visited; `cdi` opens a picker |
| `y` | yazi file manager; quitting leaves you in the directory you were browsing |
| `ea` | edit aliases (`ea functions`, `ea extras`), apply them and reload the shell |

Aliases and functions live in `~/.config/zsh/`. Highlights: `ll`, `lt` (eza), `gs`, `gl`, `lg` (git and lazygit), and `netinfo`, `vpn`, `dns`, `flushdns`, `routes`, `ports`, `myip` (networking).

`grep`, `diff` and `du` are deliberately **not** aliased to their modern replacements. Their flags and exit codes differ, and that breaks pasted commands. Use `rg`, `delta` and `dust` by name.

---

## Terminal

Ghostty uses the Nord theme with bright bold text, its built-in JetBrains Mono at 14 pt, Option as Alt, and a few behaviours tuned to match what you'd expect coming from iTerm2:

| Key | Does |
|---|---|
| Cmd+C | copy as **plain text** (selecting alone doesn't copy) |
| Cmd+Shift+C | copy with colors and formatting |
| Cmd+Shift+M | toggle mouse capture, so you can Cmd+click links inside tmux or other full-screen programs; press again to give the mouse back |
| Cmd+` | drop-down quick terminal |
| Cmd+Shift+, | reload the configuration (a new tab alone doesn't) |

Over SSH, Ghostty presents itself as `xterm-256color`, so remote servers' default color prompts work, and it keeps its terminfo under `sudo`.

---

## Keeping it healthy: `mac-tidy`

`mac-tidy` is installed to `~/.local/bin` on every machine.

```bash
mac-tidy           # read-only report; changes nothing
mac-tidy --clean   # same checks, asking [y/N] before each fix
mac-tidy --usage   # inventory: what's installed, whether the Brewfile lists it, when it was last used
```

`--usage` is for deciding what to keep. It lists every Homebrew package you installed on purpose (with how often and how recently its commands appear in your shell history), every Homebrew app and every other app in `/Applications` (with the date macOS last saw it opened), and marks which ones the Brewfile or `Brewfile.local` already covers. It changes nothing.

It checks:

- **Homebrew against the Brewfile:** missing, extra, outdated and orphaned packages, and `brew doctor` warnings.
- **Hand-installed apps that have a Homebrew cask,** with an offer to let Homebrew adopt them. In the core setup, Microsoft 365 apps, OneDrive and Chrome are reported but never offered, since something else usually manages them there.
- **Leftovers from older shell setups** (Oh My Zsh, Powerlevel10k, pyenv, nvm, old completion dumps).
- **Large caches:** Homebrew, npm, NuGet, uv, Go, pip and browser caches.
- **Installers sitting in Downloads.**
- **App data and login items left behind** by apps that have since been deleted.
- **Lines in shell history that look like secrets.** It shows a count only, never the content.
- **Drift:** `chezmoi status`, whether the local clone is behind GitHub, and `mise doctor`.

Running it every month or two, and after uninstalling apps, keeps a Mac close to what this repository describes.

---

## Trying it safely

Everything can be rehearsed without touching your real chezmoi config or home folder, using a throwaway directory:

```bash
T=$(mktemp -d)
CZ=(chezmoi --config "$T/chezmoi.toml" --persistent-state "$T/state.boltdb")

"${CZ[@]}" init --source ~/dotfiles                       # asks the setup questions fresh
"${CZ[@]}" --destination "$T/home" apply --exclude=scripts   # renders every file into $T/home; installs nothing
"${CZ[@]}" execute-template < ~/dotfiles/home/.chezmoitemplates/Brewfile   # the Brewfile that setup would use
rm -rf "$T"
```

To check the config template without answering anything interactively:

```bash
chezmoi execute-template --init \
  --promptBool "Install the optional apps and extras on this Mac (full setup)=false" \
  --promptString "Git name=Test User,Git email for this machine=test@example.com" \
  < ~/dotfiles/home/.chezmoi.toml.tmpl
```

To change a machine's saved answers later, run `chezmoi init --prompt`.

---

## Day to day

| Task | Command |
|---|---|
| Edit a managed file and apply it | `chezmoi edit --apply ~/.zshrc` (or edit under `~/dotfiles/home/` and run `chezmoi apply`) |
| Preview changes | `chezmoi diff` |
| Pull the latest from GitHub and apply | `chezmoi update` |
| Start managing an existing file | `chezmoi add ~/.config/<tool>/<file>` |
| Add an app or CLI tool | add a line to the Brewfile, then `chezmoi apply` |
| Add a language or dev tool | `mise use -g <tool>@<version>`, then `chezmoi re-add ~/.config/mise/config.toml` |
| Upgrade everything | `brew upgrade` and `mise upgrade` |

Changes reach `main` through pull requests, merged with **squash merge** (the only merge method enabled), so `main` has one commit per change.

---

## Machine-specific settings and secrets

Nothing private is committed. Each machine keeps its own copies of:

| What | Where |
|---|---|
| Secrets, tokens, proxy variables, one-off aliases | `~/.zshrc.local` (sourced at the end of `.zshrc` if present) |
| SSH hosts and keys | `~/.ssh/config` |
| Extra apps and tools for one machine only | `~/.config/brew/Brewfile.local`, in normal Brewfile syntax, merged in by `chezmoi apply` and counted by `mac-tidy` |
| Git settings that shouldn't be public (signing keys, URL rewrites, proxies) | `~/.config/git/local`, included by the managed git config |
| Git name and email, core or full setup | chezmoi's local config, from the bootstrap prompts |
| Which SMB server, account and shares to keep mounted | `~/.config/smb-remount/config` (see [Keeping network shares mounted](#keeping-network-shares-mounted-full-setup)) |

### Commit guard

`.githooks/pre-commit` blocks a commit if the staged changes contain:

- anything [gitleaks](https://github.com/gitleaks/gitleaks) recognises as a secret;
- a private (RFC 1918) IP address;
- anything matching a pattern listed in `~/.config/git/blocked-patterns` on that machine, such as internal domain names. That file isn't part of the repository, so the patterns themselves stay private.

`bootstrap.sh` enables it. For an existing clone, run `git config core.hooksPath .githooks`. Use `git commit --no-verify` to skip it deliberately.

---

## Touch ID for sudo (core setup)

The full setup enables this automatically. On a machine using the core setup, where changes to the system's authentication may be restricted, it can be enabled by hand if that's allowed:

```bash
sudo cp /etc/pam.d/sudo_local.template /etc/pam.d/sudo_local
sudo sed -i '' -E 's/^#[[:space:]]*(auth[[:space:]]+sufficient[[:space:]]+pam_tid\.so)/\1/' /etc/pam.d/sudo_local
sudo -k; sudo -v      # should prompt for Touch ID
```

`/etc/pam.d/sudo_local` survives macOS updates, unlike edits to `/etc/pam.d/sudo`.

---

## Keeping network shares mounted (full setup)

macOS doesn't reconnect SMB shares after sleep, a network change or a server restart, so they quietly disappear from Finder. In the full setup, a LaunchAgent (`local.smb-remount`) runs `~/.local/bin/smb-remount` at login, every five minutes and whenever the network changes. The script mounts any listed share that isn't already mounted. It does nothing when the server can't be reached, such as away from home without a VPN.

The server and shares are personal, so they live outside the repository. To set it up:

1. Create `~/.config/smb-remount/config`:
   ```bash
   HOST=nas.example.com        # server to mount from
   SMB_USER=me                 # SMB account
   SHARES=(media documents)    # share names, separated by spaces (not commas)
   ```
2. Connect to each share once in Finder (**Go → Connect to Server**, `smb://me@nas.example.com/media`) and tick **Remember this password in my keychain**. The script uses that saved password.
3. Check that it works:
   ```bash
   launchctl print gui/$(id -u)/local.smb-remount | grep -E 'runs|last exit'   # last exit code 0 = success
   diskutil unmount /Volumes/media
   launchctl kickstart -k gui/$(id -u)/local.smb-remount                   # run it now
   mount -t smbfs
   ```

The script logs each mount it makes, and each failure, to `~/Library/Logs/smb-remount.log`. To pause it, run `launchctl bootout gui/$(id -u)/local.smb-remount`. `chezmoi apply` loads it again whenever its definition changes; otherwise run `launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.smb-remount.plist` yourself. Running `bootstrap` while the agent is already loaded fails with "Bootstrap failed: 5: Input/output error", which is harmless.

Things that tripped this up in practice:

- **Use one SMB account per server.** macOS caches one login per server, and treats two DNS names for the same server as the same server. If Time Machine logs in to a NAS as one user and Finder as another, Finder silently reuses the Time Machine login and gets refused ("Permission denied", or "You do not have permission to access this server"). Use the same account for Time Machine and for your shares. A restart clears the cached login.
- **"The share does not exist" with Samba, even though the share is there.** Finder's mount service checks for DFS referrals first, and a Samba server that advertises DFS but doesn't use it answers "not found". `mount_smbfs` skips that check, which is why it still works. Set `host msdfs = no` in the server's `[global]` section. `log show --last 2m --predicate 'process CONTAINS "NetAuth"'` shows the real error behind Finder's message.
- **A failed mount shows a macOS alert.** The alert comes from Finder's mount service, not from the script, so it repeats every five minutes until the problem is fixed. Pause the agent while you investigate.

---

## Using this yourself

You're welcome to borrow from it. The quickest way to adapt it:

1. Fork the repository and change the clone URL in `bootstrap.sh`.
2. Edit the Brewfile, keeping the core/optional split or dropping it.
3. Change the default git name in `home/.chezmoi.toml.tmpl`.
4. Run `chezmoi diff` before your first `chezmoi apply`, to see exactly what would change in your home folder.
