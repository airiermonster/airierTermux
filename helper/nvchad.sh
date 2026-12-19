#!/usr/bin/env bash

INSTALL_NVCHAD="yes"

# Ask before cloning anything, so skipping Neovim also skips its download.
# NvChad is the last entry in the repository lists in clone.sh.
function askNvChad() {

  while :; do
    read -p "    Set up Neovim with NvChad? (Fresh is the default editor either way) [Y/n] " ANSWER
    case "${ANSWER}" in
      ""|y|Y) INSTALL_NVCHAD="yes"; break ;;
      n|N)    INSTALL_NVCHAD="no";  break ;;
      *)      stat "ERROR" "Warning" "Unknown '${COLOR_DANGER}${ANSWER}${COLOR_BASED}'" ;;
    esac
  done

  if [[ ${INSTALL_NVCHAD} == "no" ]]; then
    unset 'REPOSITORY_LINKS[-1]' 'REPOSITORY_APIS[-1]' 'REPOSITORY_FULL_NAME[-1]' 'REPOSITORY_PATH[-1]'
  fi

}

function NvChad() {

  [[ ${INSTALL_NVCHAD} == "yes" ]] || return 0

  echo -e "\n‏‏‎‏‏‎ ‎ ‎‏‏‎  ‎📦 Setting up Neovim with NvChad\n"

  if [[ ! -d $HOME/NvChad ]]; then
    stat "RESULT" "Danger" "'${COLOR_DANGER}NvChad${COLOR_BASED}' wasn't cloned, skipping"
    return 0
  fi

  # Keep any Neovim setup that's already there.
  if [[ -d $HOME/.config/nvim ]]; then
    mv "$HOME/.config/nvim" "$HOME/.config/nvim.$(date +%Y.%m.%d-%H.%M.%S).backup"
  fi

  mkdir -p "$HOME/.config"
  mv "$HOME/NvChad" "$HOME/.config/nvim"

  # Install the plugins in the background instead of opening Neovim and
  # waiting for you to quit it.
  start_animation "       Installing ${COLOR_WARNING}'${COLOR_SUCCESS}NvChad plugins${COLOR_WARNING}'${COLOR_BASED} ..."
  # No keyboard for it (< /dev/null): Neovim and the git and build jobs it
  # starts must not touch the terminal the new shell is about to use.
  timeout 600 nvim --headless "+Lazy! sync" +qa < /dev/null &> /dev/null
  stop_animation $?

}
