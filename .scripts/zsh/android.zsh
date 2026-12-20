# Network commands on Android, for airierTermux. Sourced from ~/.zshrc.
#
# Without root, Android doesn't let apps read some network details:
#   - netlink sockets, used by ip (and ss, which airierTermux uses as the
#     Screenshots folder shortcut anyway)
#   - /proc/net (arp, route, netstat, and ifconfig's traffic counters)
# The real commands then fail with "Permission denied". These wrappers say
# what Android blocks in one line and show what does work instead. On a
# phone that allows it (rooted, or a future Android), they run the real
# command unchanged.
#
#   lanscan [interface]   list the devices on your Wi-Fi (needs nmap)
#   ports                 what's listening on this phone
#
# Rooted phone? "airier root on" makes ip, arp, route and netstat run as
# root, so they show everything.

_airier_blocked() {  # _airier_blocked <what Android hides> [<what to try>]
  print -P "%F{yellow}Android doesn't let apps see $1 without root.%f" >&2
  [[ -n $2 ]] && print -P "Try instead: %B$2%b" >&2
  return 1
}

# Root mode: turned on with "airier root on".
_airier_root() {
  [[ -f $HOME/.config/mytermux/root.on ]] && (( $+commands[airier-sudo] ))
}

# sudo is airierTermux's own (airier-sudo), not tsu's: tsu can't find root
# on newer Magisk, which keeps su in /debug_ramdisk.
function sudo {
  airier-sudo "$@"
}

# Can this phone use netlink? Checked once per shell.
_airier_netlink_ok() {
  if (( ! ${+_airier_netlink} )); then
    command ip -4 address show lo &> /dev/null
    typeset -g _airier_netlink=$?
  fi
  (( _airier_netlink == 0 ))
}

# Your network names, except loopback: wlan0 rmnet_data2 ...
_airier_ifnames() {
  command ifconfig 2> /dev/null | awk -F: '/^[a-z]/ && $1 != "lo" { printf "%s ", $1 }'
}

# ifconfig works, but warns that it can't read the traffic counters, and
# "ifconfig wlan0" shows nothing at all. So list everything quietly and
# pick out the one network asked for.
function ifconfig {
  local out rc
  if (( $# == 1 )) && [[ $1 != -* ]]; then
    out=$(command ifconfig 2>&1 | grep -v '/proc/net/dev' |
      awk -v want="$1" '/^[^ \t]/ { show = ($1 == want ":") } show')
    if [[ -z $out ]]; then
      echo "No network called $1. Yours: $(_airier_ifnames)" >&2
      return 1
    fi
    print -r -- "$out"
    return 0
  fi
  out=$(command ifconfig "$@" 2>&1)
  rc=$?
  print -r -- "$out" | grep -v '/proc/net/dev'
  return rc
}

function ip {
  _airier_netlink_ok && { command ip "$@"; return }
  _airier_root && { sudo ip "$@"; return }
  # The object is the first word that isn't an option: ip -4 addr, ip a ...
  local word object=""
  for word in "$@"; do
    [[ $word == -* ]] || { object=$word; break; }
  done
  case $object in
    ""|a|ad|add|addr|addre|addres|address|l|li|lin|link)
      print -P "%F{8}(ip can't read this on Android, so this is ifconfig)%f" >&2
      ifconfig ;;
    r|ro|rou|rout|route)
      _airier_blocked "the routing table" "myip (your addresses)" ;;
    n|ne|nei|neig|neigh|neighbor|neighbour)
      _airier_blocked "the other devices on your network" "lanscan" ;;
    *) command ip "$@" ;;
  esac
}

function netstat {
  [[ -r /proc/net/tcp ]] && { command netstat "$@"; return }
  _airier_root && { sudo netstat "$@"; return }
  _airier_blocked "open connections and ports" "nmap localhost (this phone's open ports)"
}

function arp {
  [[ -r /proc/net/arp ]] && { command arp "$@"; return }
  _airier_root && { sudo arp "$@"; return }
  _airier_blocked "the other devices on your network" "lanscan"
}

function route {
  [[ -r /proc/net/route ]] && { command route "$@"; return }
  _airier_root && { sudo route "$@"; return }
  _airier_blocked "the routing table" "myip (your addresses)"
}

# Find the devices on your Wi-Fi by asking every address on it, since
# Android hides the list the phone already knows (arp, ip neigh).
function lanscan {
  if (( ! $+commands[nmap] )); then
    echo "lanscan uses nmap. Install it with: pkg install nmap"
    return 1
  fi
  local iface=${1:-wlan0} net
  net=$(ifconfig "$iface" 2> /dev/null | awk '
    function bits(n,  c) { c = 0; while (n) { c += n % 2; n = int(n / 2) } return c }
    $1 == "inet" { split($4, m, "."); print $2 "/" bits(m[1]) + bits(m[2]) + bits(m[3]) + bits(m[4]); exit }')
  if [[ -z $net ]]; then
    echo "No address on $iface. Connect to Wi-Fi first, or name the network: lanscan <interface>"
    echo "Your networks: $(_airier_ifnames)"
    return 1
  fi
  echo "Looking for devices on ${net} ($iface). This can take up to a minute..."
  # Without root, nmap can only find a device by connecting to one of its
  # ports, so try the ones phones, PCs, printers and TVs usually answer on.
  nmap -sn -PS21,22,53,80,135,139,443,445,554,631,3389,5000,7000,8008,8080,8443,9100,62078 "$net"
}

# What's listening on this phone. With root: every port and the program
# behind it. Without: a scan of this phone's own ports.
function ports {
  if _airier_netlink_ok; then
    command ss -tulpn
  elif _airier_root; then
    sudo ss -tulpn
  elif (( $+commands[nmap] )); then
    nmap -p- --open 127.0.0.1
  else
    echo "ports needs root (airier root on) or nmap (pkg install nmap)."
    return 1
  fi
}
