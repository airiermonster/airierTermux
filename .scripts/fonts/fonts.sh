#!/usr/bin/env bash
#
# chfont - pick a Termux font with live preview.
#
# Move through the list and the terminal font changes as you go.
#   Enter  keep the highlighted font
#   Esc    put back the font you started with
#
# Fonts marked "download" aren't on your phone yet: pick one and it is
# downloaded (about 2-3 MB) from the Nerd Fonts project, then applied.
#
# Also: chfont random   apply a random installed font

FONTS_DIR="${HOME}/.fonts"
TARGET="${HOME}/.termux/font.ttf"
USED_LOG="${HOME}/.config/mytermux/fonts/used.log"
SELF="$(realpath "$0")"
DOWNLOAD_TAG=" (download)"
PENDING="${TMPDIR:-/tmp}/chfont.pending"
NERD_FONTS="https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1"

# Name in chfont | Nerd Fonts archive | file in the archive | size
CATALOG=(
  "Hack Nerd Font Mono|Hack|HackNerdFontMono-Regular.ttf|2 MB"
  "Cascadia Code Nerd Font Mono|CascadiaCode|CaskaydiaCoveNerdFontMono-Regular.ttf|3 MB"
  "Source Code Pro Nerd Font Mono|SourceCodePro|SauceCodeProNerdFontMono-Regular.ttf|3 MB"
  "Ubuntu Mono Nerd Font Mono|UbuntuMono|UbuntuMonoNerdFontMono-Regular.ttf|2 MB"
  "Victor Mono Nerd Font Mono|VictorMono|VictorMonoNerdFontMono-Regular.ttf|3 MB"
  "Mononoki Nerd Font Mono|Mononoki|MononokiNerdFontMono-Regular.ttf|2 MB"
  "0xProto Nerd Font Mono|0xProto|0xProtoNerdFontMono-Regular.ttf|2 MB"
  "Inconsolata Nerd Font Mono|Inconsolata|InconsolataNerdFontMono-Regular.ttf|2 MB"
)

catalogEntry() {  # catalogEntry <name>: print its catalog line
  local ENTRY
  for ENTRY in "${CATALOG[@]}"; do
    [[ ${ENTRY%%|*} == "$1" ]] && { echo "${ENTRY}"; return 0; }
  done
  return 1
}

download() {  # download <name>: fetch a catalog font into FONTS_DIR
  local ENTRY ARCHIVE FILE SIZE TMP
  ENTRY="$(catalogEntry "$1")" || return 1
  IFS="|" read -r _ ARCHIVE FILE SIZE <<< "${ENTRY}"
  TMP="$(mktemp -d)"
  echo "Downloading $1 (${SIZE})..."
  if curl -fL --progress-bar -o "${TMP}/font.tar.xz" "${NERD_FONTS}/${ARCHIVE}.tar.xz" \
    && tar -xJf "${TMP}/font.tar.xz" -C "${TMP}" "${FILE}"; then
    mkdir -p "${FONTS_DIR}"
    mv -f "${TMP}/${FILE}" "${FONTS_DIR}/$1.ttf"
    rm -rf "${TMP}"
    return 0
  fi
  rm -rf "${TMP}"
  echo "Couldn't download $1. Check your internet connection and try again."
  return 2
}

reload() {
  command -v termux-reload-settings &> /dev/null || return 0
  if [ "$1" == "async" ]; then
    termux-reload-settings &> /dev/null &
  else
    termux-reload-settings &> /dev/null
  fi
}

# Swap the font in one step. Termux reads font.ttf as soon as it's told to
# reload, and copying over the file in place could hand it half a font,
# which closes the app.
install_font() {  # install_font <file>
  cp -f "$1" "${TARGET}.new" && mv -f "${TARGET}.new" "${TARGET}"
}

apply() {
  if [ ! -f "${FONTS_DIR}/$1.ttf" ]; then
    [[ $2 == async ]] && return 1  # no downloads while browsing
    download "$1" || return
  fi
  install_font "${FONTS_DIR}/$1.ttf" && reload "$2"
}

# While browsing, wait until you've stayed on a font for a moment before
# switching to it. Holding the arrow key would otherwise ask Termux to load
# a dozen fonts a second.
browse() {  # browse <name>
  echo "$1" > "${PENDING}"
  (
    sleep 0.4
    [[ $(cat "${PENDING}" 2> /dev/null) == "$1" ]] && apply "$1" sync
  ) < /dev/null &> /dev/null &
  disown
}

save() {
  mkdir -p "$(dirname "${USED_LOG}")"
  echo "$1.ttf" > "${USED_LOG}"
}

installed() {
  local FILE
  for FILE in "${FONTS_DIR}"/*.ttf; do
    [ -f "${FILE}" ] && basename "${FILE}" .ttf
  done
}

list() {
  local ENTRY
  installed
  for ENTRY in "${CATALOG[@]}"; do
    [ -f "${FONTS_DIR}/${ENTRY%%|*}.ttf" ] || echo "${ENTRY%%|*}${DOWNLOAD_TAG}"
  done
}

preview() {
  if [[ $1 == *"${DOWNLOAD_TAG}" ]]; then
    local NAME="${1%"${DOWNLOAD_TAG}"}"
    printf "\n  \e[1m%s\e[0m\n\n" "${NAME}"
    printf "  Not on your phone yet.\n"
    printf "  Press Enter to download it (%s) and use it.\n" "$(catalogEntry "${NAME}" | cut -d'|' -f4)"
    return
  fi
  printf "\n  \e[1m%s\e[0m\n\n" "$1"
  printf "  ABCDEFGHIJKLM abcdefghijklm\n"
  printf "  0123456789 0O 1lI {}[]()<>\n"
  printf "  -> => != === <= >= :: |> //\n"
  printf "  \e[36m\uf07b \uf120 \ue0a0 \uf09b \ue73c \ue718\e[0m  \e[34m\ue0b6\e[44;30m powerline \e[0;34m\ue0b4\e[0m\n"
}

case "$1" in
  --apply)   browse "$2"; exit ;;
  --preview) preview "$2"; exit ;;
  random)    set -- "$(installed | shuf -n 1)" ;;
esac

if [ -n "$1" ]; then
  set -- "${1%"${DOWNLOAD_TAG}"}"
  apply "$1"
  STATUS=$?
  if (( STATUS == 0 )); then
    save "$1"
    echo -e "Font: \e[32m$1\e[0m"
    exit 0
  fi
  (( STATUS == 1 )) && echo "Unknown font '$1'. Run chfont to see the list."
  exit 1
fi

if ! command -v fzf &> /dev/null; then
  echo "chfont needs fzf: pkg install fzf"
  exit 1
fi

ORIGINAL="$(mktemp)"
rm -f "${PENDING}"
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

# Stop any switch still waiting, so it can't land after the choice below.
echo "" > "${PENDING}"
sleep 0.5
rm -f "${PENDING}"

CHOICE="${CHOICE%"${DOWNLOAD_TAG}"}"
if [ -n "${CHOICE}" ] && apply "${CHOICE}"; then
  save "${CHOICE}"
  echo -e "Font: \e[32m${CHOICE}\e[0m"
else
  [[ -s ${ORIGINAL} ]] && install_font "${ORIGINAL}"
  reload
  echo "Kept: ${CURRENT:-previous font}"
fi

rm -f "${ORIGINAL}"
