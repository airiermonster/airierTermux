#!/usr/bin/env bash

MYTERMUX_VERSION="1.4.2"

function alertFinish() {

  echo -e "\n    ✅ airierTermux v${MYTERMUX_VERSION} is installed. Opening your new shell...\n"

}

# Termux:API commands wait forever if the Termux:API app is missing, so
# give each a few seconds and move on.
function alertNotification() {

  IMAGE_PATH="${HOME}/.config/mytermux/alert/images"
  IMAGE_FILE_NAME="finish.png"

  timeout 5 termux-notification --sound -t "airierTermux v${MYTERMUX_VERSION} has been installed" --image-path ${IMAGE_PATH}/${IMAGE_FILE_NAME}

}

function alertTorch() {

  timeout 5 termux-toast -b "#A8D7FE" -c "#373E4D" -g middle "airierTermux v${MYTERMUX_VERSION} has been installed"

}


# Remember where the repo lives so `airier update` can find it later.
function saveRepoPath() {

  mkdir -p "${HOME}/.config/mytermux"
  pwd > "${HOME}/.config/mytermux/repo.path"
  git rev-parse HEAD > "${HOME}/.config/mytermux/applied.commit" 2> /dev/null

}

function mainAlert() {

  saveRepoPath
  alertFinish
  alertNotification < /dev/null &> /dev/null
  alertTorch < /dev/null &> /dev/null

}

# Replace the installer with the new zsh so the setup is live right away,
# no Termux restart needed. New sessions start in zsh too (chsh above).
function startShell() {

  cd "${HOME}"
  # Stop a progress animation that might still be running, and put the
  # terminal back to normal in case a step left it in a strange mode.
  [[ -n ${animation_pid} ]] && kill "${animation_pid}" 2> /dev/null
  stty sane < /dev/tty 2> /dev/null
  printf '\e[?25h'
  echo -e "    If nothing shows up in a few seconds, close Termux completely and open it again.\n"
  # Count the new zsh as a fresh session so the fetch screen shows.
  export SHLVL=0
  if { : < /dev/tty; } 2> /dev/null; then
    exec zsh -l < /dev/tty > /dev/tty 2>&1
  fi
  exec zsh -l

}
