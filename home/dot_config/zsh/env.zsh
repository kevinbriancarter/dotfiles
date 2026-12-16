# Interactive-only environment
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--preview 'bat -n --color=always --line-range :300 {} 2>/dev/null || eza --tree --color=always {} | head -200'"
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
export FZF_ALT_C_OPTS="--preview 'eza --tree --color=always {} | head -200'"
# Nord colors for fzf
export FZF_DEFAULT_OPTS="--height=60% --layout=reverse --border --info=inline \
  --bind='ctrl-y:execute-silent(echo -n {+} | pbcopy)+abort' --bind='ctrl-/:toggle-preview' \
  --color=fg:#D8DEE9,bg:-1,hl:#88C0D0,fg+:#ECEFF4,bg+:#3B4252,hl+:#8FBCBB \
  --color=info:#81A1C1,prompt:#81A1C1,pointer:#B48EAD,marker:#A3BE8C,spinner:#B48EAD,header:#5E81AC,border:#4C566A"

# Colored man pages via bat (replaces OMZ colored-man-pages)
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
export MANROFFOPT="-c"
