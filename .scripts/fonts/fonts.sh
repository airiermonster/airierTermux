#!/usr/bin/env bash
#
# chfont - pick a Termux font with live preview.
#
# Move through the list and the terminal font changes as you go.
#   Enter  keep the highlighted font
#   Esc    put back the font you started with
#
# Also: chfont random   apply a random font

FONTS_DIR="${HOME}/.fonts"
TARGET="${HOME}/.termux/font.ttf"
USED_LOG="${HOME}/.config/mytermux/fonts/used.log"
SELF="$(realpath "$0")"

reload() {
  command -v termux-reload-settings &> /dev/null || return 0
  if [ "$1" == "async" ]; then
    termux-reload-settings &> /dev/null &
  else
    termux-reload-settings &> /dev/null
  fi
}

apply() {
  [ -f "${FONTS_DIR}/$1.ttf" ] || return 1
  cp -f "${FONTS_DIR}/$1.ttf" "${TARGET}" && reload "$2"
}

save() {
  mkdir -p "$(dirname "${USED_LOG}")"
  echo "$1.ttf" > "${USED_LOG}"
}

list() {
  for FILE in "${FONTS_DIR}"/*.ttf; do
    basename "${FILE}" .ttf
  done
}

preview() {
  printf "\n  \e[1m%s\e[0m\n\n" "$1"
  printf "  ABCDEFGHIJKLM abcdefghijklm\n"
  printf "  0123456789 0O 1lI {}[]()<>\n"
  printf "  -> => != === <= >= :: |> //\n"
  printf "  \e[36m\uf07b \uf120 \ue0a0 \uf09b \ue73c \ue718\e[0m  \e[34m\ue0b6\e[44;30m powerline \e[0;34m\ue0b4\e[0m\n"
}

case "$1" in
  --apply)   apply "$2" async; exit ;;
  --preview) preview "$2"; exit ;;
  random)    set -- "$(list | shuf -n 1)" ;;
esac

if [ -n "$1" ]; then
  if apply "$1"; then
    save "$1"
    echo -e "Font: \e[32m$1\e[0m"
    exit 0
  fi
  echo "Unknown font '$1'. Run chfont to see the list."
  exit 1
fi

if ! command -v fzf &> /dev/null; then
  echo "chfont needs fzf: pkg install fzf"
  exit 1
fi

ORIGINAL="$(mktemp)"
cp -f "${TARGET}" "${ORIGINAL}" 2> /dev/null
CURRENT="$(sed 's/\.ttf$//' "${USED_LOG}" 2> /dev/null)"
START="$(list | grep -nxF -- "${CURRENT}" | cut -d: -f1)"

CHOICE="$(list | fzf \
  --prompt "font › " \
  --header "now: ${CURRENT:-unknown} · ↑↓ try live · Enter keep · Esc cancel" \
  --layout reverse --height 100% --cycle \
  --bind "start:pos(${START:-1})" \
  --bind "focus:execute-silent('${SELF}' --apply {})" \
  --preview "'${SELF}' --preview {}" \
  --preview-window down,8,border-top)"

if [ -n "${CHOICE}" ]; then
  apply "${CHOICE}"
  save "${CHOICE}"
  echo -e "Font: \e[32m${CHOICE}\e[0m"
else
  cp -f "${ORIGINAL}" "${TARGET}" 2> /dev/null
  reload
  echo "Kept: ${CURRENT:-previous font}"
fi

rm -f "${ORIGINAL}"
