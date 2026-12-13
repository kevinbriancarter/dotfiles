# yazi: cd into the directory you were in when you quit
y() {
  local tmp cwd
  tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(<"$tmp")" && [[ -n $cwd && $cwd != $PWD ]]; then builtin cd -- "$cwd"; fi
  rm -f -- "$tmp"
}

mkcd() { mkdir -p -- "$1" && builtin cd -- "$1"; }

# vpn: inet address on whichever utun is up (was hard-coded to utun3, which changes)
vpn() {
  local ifc
  for ifc in ${(f)"$(ifconfig -l | tr ' ' '\n' | grep '^utun')"}; do
    ifconfig "$ifc" 2>/dev/null | awk -v i="$ifc" '/inet /{print i": "$2}'
  done
}

# netinfo: same output as your old alias, but DNS comes from scutil
# (/etc/resolv.conf on macOS doesn't reliably show the DHCP/VPN resolvers)
netinfo() {
  print "Manually set DNS servers:"; networksetup -getdnsservers Wi-Fi
  print "\nActive resolvers (scutil):"; scutil --dns | awk '/nameserver\[/{print $3}' | sort -u
  print "\nWi-Fi IP:";  ipconfig getifaddr en0
  print "\nWi-Fi MAC:"; ifconfig en0 | awk '/ether/{print $2}'
  print "\nVPN:"; vpn
}

# Esc Esc: prepend sudo to the current/previous command (replaces OMZ 'sudo' plugin)
_sudo_toggle() {
  [[ -z $BUFFER ]] && zle up-history
  if [[ $BUFFER == sudo\ * ]]; then BUFFER=${BUFFER#sudo }; else BUFFER="sudo $BUFFER"; fi
  zle end-of-line
}
zle -N _sudo_toggle
bindkey '\e\e' _sudo_toggle

# ea: edit your aliases (opens in nano via chezmoi, applies on save, reloads the shell)
#   ea            → shared aliases (aliases.zsh)
#   ea personal   → personal.zsh   ·   ea work → work.zsh   ·   ea functions → this file
ea() {
  local f="$HOME/.config/zsh/${1:-aliases}.zsh"
  [[ -e $f ]] || { print -u2 "ea: no such file: $f"; return 1; }
  chezmoi edit --apply "$f" && exec zsh
}
