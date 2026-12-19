#!/usr/bin/env bash

function utility() {

  cp ~/.fonts/JetBrains\ Mono\ Medium\ Nerd\ Font\ Complete.ttf $PREFIX/share/fonts/TTF/ 2> /dev/null
  
  chsh -s zsh

  # SSH: keep-alive and fast reconnect defaults, and the saved-servers file.
  bash "${HOME}/.local/bin/airier-ssh" setup

  if [[ -f $PREFIX/etc/motd ]]; then
    
    mkdir $HOME/motd/
    mv $PREFIX/etc/motd $HOME/motd/motd.backup

  fi

}


# Phone storage: lets Termux see Downloads, Camera photos and so on, and makes
# the ~/storage shortcuts. Android shows its own permission dialog.
function askStorage() {

  [[ -d ${HOME}/storage ]] && return 0
  command -v termux-setup-storage &> /dev/null || return 0

  while :; do
    read -p "    Let Termux see your phone's files (Downloads, photos)? You can do it later with: storage [Y/n] " ANSWER
    case "${ANSWER}" in
      ""|y|Y)
        echo "    Android will ask for permission: tap Allow."
        termux-setup-storage
        break
        ;;
      n|N) break ;;
      *)   stat "ERROR" "Warning" "Unknown '${COLOR_DANGER}${ANSWER}${COLOR_BASED}'" ;;
    esac
  done

}
