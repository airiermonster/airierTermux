#!/usr/bin/env bash
#
# airierTermux one-line installer. In a fresh Termux, run:
#
#   curl -fsSL https://raw.githubusercontent.com/airiermonster/airierTermux/main/get.sh | bash
#
# It installs git if needed, downloads airierTermux to ~/airierTermux (or
# updates it if it's already there) and starts the installer.
#
# Everything is inside main(), so a download that stops halfway can't run
# half a script.

main() {
  local REPO_URL="${AIRIER_REPO:-https://github.com/airiermonster/airierTermux.git}"
  local DIR="${AIRIER_DIR:-${HOME}/airierTermux}"

  if [[ ${PREFIX} != *com.termux* && -z ${AIRIER_FORCE} ]]; then
    echo "airierTermux is for Termux on Android. (Set AIRIER_FORCE=1 to run it anyway.)"
    return 1
  fi

  if ! command -v git &> /dev/null; then
    echo "Installing git..."
    pkg install -y git || { echo "Couldn't install git. Run: pkg update, then try again."; return 1; }
  fi

  if [[ -d ${DIR}/.git ]]; then
    echo "Updating ${DIR}..."
    git -C "${DIR}" pull --ff-only || { echo "Couldn't update ${DIR}. Move it away and try again."; return 1; }
  elif [[ -e ${DIR} ]]; then
    echo "${DIR} already exists and isn't airierTermux. Move it away or set AIRIER_DIR to another folder."
    return 1
  else
    echo "Downloading airierTermux..."
    git clone --depth=1 "${REPO_URL}" "${DIR}" || { echo "Download failed. Check your connection and try again."; return 1; }
  fi

  cd "${DIR}" || return 1
  # The installer asks questions, so give it the keyboard, not this pipe.
  if { : < /dev/tty; } 2> /dev/null; then
    exec bash install.sh < /dev/tty
  else
    exec bash install.sh
  fi
}

main "$@"
