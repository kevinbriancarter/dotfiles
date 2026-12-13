# Shared aliases (both Macs). Machine-type extras: personal.zsh / work.zsh.

# ---- ls -> eza (your live definitions; --icons=auto keeps pipes clean) ----
alias ls='eza --icons=auto'
alias ll='eza -alh -g --icons=auto --header --git --git-repos --group-directories-first'
alias lt="eza --tree --icons=auto -a -I '.git|__pycache__|.mypy_cache|.ipynb_checkpoints|node_modules|.venv'"

# ---- bat / fzf ----
alias cat='bat --paging=never'      # bat prints plain text when piped, so script-safe
alias catp='bat'
alias fp="fzf --preview 'bat --style=numbers --color=always --line-range :500 {}'"
# grep/diff/du intentionally NOT aliased to rg/delta/dust (different flags & exit codes).

# ---- git ----
alias lg='lazygit'
alias gs='git status -sb'
alias gd='git diff'
alias gl='git log --oneline --graph --decorate -20'

# ---- navigation ----
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# ---- dotfiles / shell ----
alias dots='cd ~/dotfiles'
alias cz='chezmoi edit --apply ~/.zshrc'   # was: code ~/.zshrc
alias sz='exec zsh'                         # was: source ~/.zshrc
alias path='print -l $path'

# ---- network ----
alias ip='ipconfig getifaddr en0'           # was: ifconfig en0 | grep -w inet | awk ...
alias mac="ifconfig en0 | awk '/ether/{print \$2}'"
alias dns='networksetup -getdnsservers Wi-Fi'
alias flushdns='sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder'
alias routes='netstat -rn -f inet'
alias ports='sudo lsof -iTCP -sTCP:LISTEN -n -P'
alias myip='curl -s https://ifconfig.me; echo'
alias tailscale='/Applications/Tailscale.app/Contents/MacOS/Tailscale'

# ---- disk ----
alias tbw="smartctl -a disk0 | awk -F '[][]' '/Data Units Written/{print \$2}'"

# ---- misc ----
alias tv='television'
