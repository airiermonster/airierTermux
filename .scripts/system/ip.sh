#!/usr/bin/env bash
#
# myip - show this phone's IP addresses.
#
#   myip            every network the phone is on
#   myip wifi       Wi-Fi only (also: mobile, hotspot, vpn)
#   myip public     your public IP, as websites see it (asks api.ipify.org)
#
# Works without root on current Android: it reads addresses with ifconfig,
# which Android still allows, and falls back to ip and Termux:API.

# Print "interface address" for every IPv4 address except loopback.
addresses() {
  local OUT
  OUT="$(ifconfig -a 2> /dev/null | awk '
    /^[^ \t]/ { iface = $1; sub(/:$/, "", iface) }
    /^[ \t]+inet / { ip = $2; sub(/^addr:/, "", ip); if (iface != "lo") print iface, ip }')"
  if [[ -z ${OUT} ]]; then
    OUT="$(ip -4 -o addr show 2> /dev/null | awk '$2 != "lo" { sub(/\/.*/, "", $4); print $2, $4 }')"
  fi
  if [[ -z ${OUT} ]] && command -v termux-wifi-connectioninfo &> /dev/null; then
    local IP
    IP="$(timeout 5 termux-wifi-connectioninfo 2> /dev/null | sed -n 's/.*"ip": *"\([0-9.]*\)".*/\1/p')"
    [[ -n ${IP} && ${IP} != 0.0.0.0 ]] && OUT="wlan0 ${IP}"
  fi
  printf '%s\n' "${OUT}"
}

# What kind of network an interface is, from its name. Phone makers use
# different names, so this covers the common ones.
kind() {
  case "$1" in
    ap*|swlan*|softap*|wlan1) echo hotspot ;;
    wlan*|wifi*)              echo wifi ;;
    rmnet*|ccmni*|seth*|v4-*|pdp*|clat*|usb*) echo mobile ;;
    tun*|ppp*|wg*|ipsec*|tap*) echo vpn ;;
    *)                        echo other ;;
  esac
}

label() {
  case "$1" in
    wifi)    echo "Wi-Fi" ;;
    mobile)  echo "Mobile data" ;;
    hotspot) echo "Hotspot" ;;
    vpn)     echo "VPN" ;;
    *)       echo "Other" ;;
  esac
}

show() {  # show [wifi|mobile|hotspot|vpn]: print matching networks
  local WANT="$1" FOUND="" IFACE IP KIND
  while read -r IFACE IP; do
    [[ -n ${IP} ]] || continue
    KIND="$(kind "${IFACE}")"
    [[ -z ${WANT} || ${WANT} == "${KIND}" ]] || continue
    printf "%-12s %-16s (%s)\n" "$(label "${KIND}")" "${IP}" "${IFACE}"
    FOUND=1
  done < <(addresses)
  if [[ -z ${FOUND} ]]; then
    if [[ -n ${WANT} ]]; then
      echo "Not connected to $(label "${WANT}")."
    else
      echo "No network found. Is Wi-Fi or mobile data on?"
    fi
    return 1
  fi
}

public() {
  local IP
  IP="$(curl -fsS --max-time 8 https://api.ipify.org 2> /dev/null)"
  if [[ ${IP} =~ ^[0-9a-fA-F.:]+$ ]]; then
    printf "%-12s %s\n" "Public" "${IP}"
  else
    echo "Couldn't get your public IP. Are you online?"
    return 1
  fi
}

case "$1" in
  ""|all)             show; echo "Public IP: myip public" ;;
  wifi)               show wifi ;;
  mobile|simcard|sim) show mobile ;;
  hotspot)            show hotspot ;;
  vpn)                show vpn ;;
  public)             public ;;
  -h|--help|help)     sed -n '3,9p' "$0" | sed 's/^# \{0,1\}//' ;;
  *)                  echo "Unknown option '$1'. Use: myip, myip wifi, mobile, hotspot, vpn or public"; exit 1 ;;
esac
