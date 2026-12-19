#!/usr/bin/env bash
#
# cheditor - pick your default text editor.
#
# Used by `edit`, git commit messages and every *conf shortcut.
# Picking one that isn't installed installs it first.
#   Enter  use the highlighted editor
#   Esc    keep the current one
#
# Also: cheditor micro   switch directly

USED_LOG="${HOME}/.config/mytermux/editor/used.log"
SELF="$(realpath "$0")"

# name | Termux package | command | what it's like
EDITORS="fresh|fresh-editor|fresh|Notepad-style: menus, mouse, file tree, Ctrl+S/C/V/Z
micro|micro|micro|Tap to place the cursor, drag to select, Ctrl+S/C/V/Z
tilde|tilde|tilde|Classic menu bar (Alt or F10), mouse, Ctrl+S/C/V/Z
ne|ne|ne|Menus on Esc, Ctrl keys, very light
dte|dte|dte|Small and fast, Ctrl keys, mouse
helix|helix|hx|Modal like Vim, with language support built in
neovim|neovim|nvim|Modal, with the NvChad setup included
vim|vim|vim|The classic modal editor
emacs|emacs|emacs|Emacs keys, endless extensions
nano|nano|nano|Comes with Termux"

field() {  # field <editor name> <1-4>
  echo "${EDITORS}" | awk -F'|' -v n="$1" -v f="$2" '$1 == n { print $f }'
}

installed() {
  command -v "$(field "$1" 3)" &> /dev/null
}

list() {
  local NAME MARK
  echo "${EDITORS}" | cut -d'|' -f1 | while read -r NAME; do
    if installed "${NAME}"; then MARK="●"; else MARK="○"; fi
    printf "%s %-7s %s\n" "${MARK}" "${NAME}" "$(field "${NAME}" 4)"
  done
}

preview() {
  local NAME="$1"
  printf "\n  \e[1m%s\e[0m  %s\n\n" "${NAME}" "$(field "${NAME}" 4)"
  if installed "${NAME}"; then
    printf "  \e[32m● installed\e[0m, opens with: %s\n" "$(field "${NAME}" 3)"
  else
    printf "  \e[33m○ not installed\e[0m, Enter installs it (pkg install %s)\n" "$(field "${NAME}" 2)"
  fi
}

use() {
  local NAME="$1" PACKAGE COMMAND
  PACKAGE="$(field "${NAME}" 2)"
  COMMAND="$(field "${NAME}" 3)"
  if [[ -z ${COMMAND} ]]; then
    echo "Unknown editor '${NAME}'. Run cheditor to see the list."
    return 1
  fi
  if ! installed "${NAME}"; then
    echo "Installing ${PACKAGE}..."
    pkg install -y "${PACKAGE}" || { echo "Couldn't install ${PACKAGE}."; return 1; }
  fi
  mkdir -p "$(dirname "${USED_LOG}")"
  echo "${COMMAND}" > "${USED_LOG}"
  echo -e "Default editor: \e[32m${NAME}\e[0m (opens with ${COMMAND})"
}

case "$1" in
  --preview) preview "$2"; exit ;;
  "") ;;
  *) use "$1"; exit ;;
esac

if ! command -v fzf &> /dev/null; then
  echo "cheditor needs fzf: pkg install fzf"
  exit 1
fi

CURRENT="$(cat "${USED_LOG}" 2> /dev/null)"
CURRENT_NAME="$(echo "${EDITORS}" | awk -F'|' -v c="${CURRENT}" '$3 == c { print $1 }')"
START="$(list | awk -v n="${CURRENT_NAME}" '$2 == n { print NR }')"

CHOICE="$(list | fzf \
  --prompt "editor › " \
  --header "now: ${CURRENT_NAME:-fresh} · ● installed · Enter use · Esc cancel" \
  --layout reverse --height 100% --cycle \
  --bind "start:pos(${START:-1})" \
  --preview "'${SELF}' --preview {2}" \
  --preview-window down,5,border-top | awk '{ print $2 }')"

if [[ -n ${CHOICE} ]]; then
  use "${CHOICE}"
else
  echo "Kept: ${CURRENT_NAME:-fresh}"
fi
