# dotfiles

Kevin's Mac setup — **chezmoi** for config files, **Homebrew** for apps and shell tools,
**mise** for languages and dev CLIs. Shell is plain **zsh** (no Oh My Zsh) with **Starship**,
in **Ghostty**, themed **Nord** everywhere.

## New Mac

```bash
git clone https://github.com/<you>/dotfiles ~/dotfiles
~/dotfiles/bootstrap.sh        # CLT → Homebrew → chezmoi → (Brewfile + mise run automatically)
~/dotfiles/macos-defaults.sh   # optional
```

`chezmoi init` asks three things once per machine — work Mac?, git name, git email —
and stores the answers in `~/.config/chezmoi/chezmoi.toml` (not in git).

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
macos-defaults.sh            Finder/Dock/keyboard prefs
home/
  .chezmoi.toml.tmpl         per-machine prompts (isWork, name, email)
  .chezmoiignore             work.zsh only on work Mac, personal.zsh only on personal
  .chezmoitemplates/Brewfile apps + shell tools (templated work/personal)
  run_onchange_before_10-brew-bundle.sh.tmpl   runs brew bundle when Brewfile changes
  run_onchange_after_20-mise-install.sh.tmpl   runs mise install when mise config changes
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

## Work vs personal

- Anything templated (`*.tmpl`) can branch on `{{ if .isWork }}`.
- `~/.config/zsh/work.zsh` / `personal.zsh` hold machine-type aliases.
- Secrets and truly one-off stuff → `~/.zshrc.local` (never committed).
