#!/usr/bin/env bash
#
# chcolor - pick a Termux color scheme with live preview.
#
# Move through the list and the whole terminal recolors as you go.
#   Enter  keep the highlighted scheme
#   Esc    put back the scheme you started with
#
# Also: chcolor <name>   apply a scheme directly, e.g. chcolor dracula
#       chcolor random   apply a random scheme

SCHEMES_DIR="${HOME}/.colorscheme"
TARGET="${HOME}/.termux/colors.properties"
USED_LOG="${HOME}/.config/mytermux/colorscheme/used.log"
SELF="$(realpath "$0")"

reload() {
  command -v termux-reload-settings &> /dev/null || return 0
  if [ "$1" == "async" ]; then
    termux-reload-settings &> /dev/null &
  else
    termux-reload-settings &> /dev/null
  fi
}

# Copy a scheme into place. The copy is synchronous so the last one picked
# always wins; the reload can run in the background while browsing.
# Swap the file in one step, so Termux never reads half of it.
install_colors() {  # install_colors <file>
  cp -f "$1" "${TARGET}.new" && mv -f "${TARGET}.new" "${TARGET}"
}

apply() {
  [ -f "${SCHEMES_DIR}/$1.colors" ] || return 1
  install_colors "${SCHEMES_DIR}/$1.colors" && reload "$2"
}

save() {
  mkdir -p "$(dirname "${USED_LOG}")"
  echo "$1.colors" > "${USED_LOG}"
}

list() {
  for FILE in "${SCHEMES_DIR}"/*.colors; do
    basename "${FILE}" .colors
  done
}

# Termux repaints everything on screen with the new palette, so these
# swatches always show the scheme that is applied right now.
preview() {
  printf "\n  \e[1m%s\e[0m\n\n  " "$1"
  for I in 0 1 2 3 4 5 6 7; do printf "\e[4${I}m    "; done
  printf "\e[0m\n  "
  for I in 0 1 2 3 4 5 6 7; do printf "\e[10${I}m    "; done
  printf "\e[0m\n\n"
  printf "  \e[32m➜\e[0m \e[35mmaximillian\e[0m@\e[32mandroid\e[0m \e[36m~/projects\e[0m \e[34mgit:(\e[31mmain\e[34m)\e[0m\n"
  printf "  \e[33mwarning\e[0m: 2 files changed, \e[32m+18\e[0m \e[31m-4\e[0m\n"
  printf "  \e[1;34mdrwxr-xr-x\e[0m  \e[36mDocuments\e[0m  \e[32mscript.sh\e[0m  \e[35mphoto.png\e[0m\n"
}

case "$1" in
  --apply)   apply "$2" async; exit ;;
  --preview) preview "$2"; exit ;;
  random)    set -- "$(list | shuf -n 1)" ;;
esac

if [ -n "$1" ]; then
  if apply "$1"; then
    save "$1"
    echo -e "Color scheme: \e[32m$1\e[0m"
    exit 0
  fi
  echo "Unknown color scheme '$1'. Run chcolor to see the list."
  exit 1
fi

if ! command -v fzf &> /dev/null; then
  echo "chcolor needs fzf: pkg install fzf"
  exit 1
fi

ORIGINAL="$(mktemp)"
cp -f "${TARGET}" "${ORIGINAL}" 2> /dev/null
CURRENT="$(sed 's/\.colors$//' "${USED_LOG}" 2> /dev/null)"
START="$(list | grep -nxF -- "${CURRENT}" | cut -d: -f1)"

CHOICE="$(list | fzf \
  --prompt "color › " \
  --header "now: ${CURRENT:-unknown} · ↑↓ try live · Enter keep · Esc cancel" \
  --layout reverse --height 100% --cycle \
  --bind "start:pos(${START:-1})" \
  --bind "focus:execute-silent('${SELF}' --apply {})" \
  --preview "'${SELF}' --preview {}" \
  --preview-window down,9,border-top)"

if [ -n "${CHOICE}" ]; then
  apply "${CHOICE}"
  save "${CHOICE}"
  echo -e "Color scheme: \e[32m${CHOICE}\e[0m"
else
  [[ -s ${ORIGINAL} ]] && install_colors "${ORIGINAL}"
  reload
  echo "Kept: ${CURRENT:-previous scheme}"
fi

rm -f "${ORIGINAL}"
