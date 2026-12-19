#!/usr/bin/env bash

HELPERS=(
  colors animation banner package switchcase
  dotfiles clone themes nvchad utility
  stat signal screen cursor finish
)

for HELPER in ${HELPERS[@]}; do
  source $(pwd)/helper/${HELPER}.sh
done

# The installer itself needs these: bc adds up the download sizes, curl
# looks up repository sizes, git clones. A fresh Termux may lack bc and git.
function requirements() {

  local NEED=() CMD
  for CMD in bc curl git; do
    command -v "${CMD}" &> /dev/null || NEED+=("${CMD}")
  done
  (( ${#NEED[@]} )) || return 0
  echo "Installing what the installer needs first: ${NEED[*]}"
  pkg install -y "${NEED[@]}" || { echo "Couldn't install ${NEED[*]}. Run: pkg update, then try again."; exit 1; }

}

function main() {

  trap 'handleInterruptByUser "Interrupt by User"' 2

  requirements
  clear
  banner
  askQuestions

  packages
  switchCase "Install" "Packages" installPackages

  dotFiles
  backupDotFiles
  switchCase "Install" "Dotfiles" installDotFiles

  repositories
  switchCase "Clone" "Repositories" cloneRepository

  zshTheme
  switchCase "Install" "ZSH Themes" installZshTheme

  NvChad
  utility

  mainAlert
  startShell

}

screenSize main
