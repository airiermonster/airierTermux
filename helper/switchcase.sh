#!/usr/bin/env bash

function switchCase() {

  # Every question is asked up front (askQuestions), so the steps just run.
  if [[ -n ${AIRIER_YES} ]]; then
    ${3}
    return
  fi

  setCursor on

  read -p "    ${1} ${2}? [Y/n] " SWITCH_CASE

  case "$SWITCH_CASE" in

    "" )
      ${3}
    ;;

    y|Y )
      ${3}
    ;;

    n|N )
      stat "ERROR" "Warning" "${COLOR_DANGER}Abort.${COLOR_BASED}"
      exit 1
    ;;

    * )
      stat "ERROR" "Warning" "Unknown '${COLOR_DANGER}${SWITCH_CASE}${COLOR_BASED}'"
      switchCase "${1}" "${2}" "${3}"
    ;;

  esac

}

# Ask everything at the start, so the rest of the install runs on its own.
function askQuestions() {

  setCursor on

  while :; do
    read -p "    Install airierTermux? Your current dotfiles are backed up first. [Y/n] " ANSWER
    case "${ANSWER}" in
      ""|y|Y) break ;;
      n|N)    stat "ERROR" "Warning" "${COLOR_DANGER}Abort.${COLOR_BASED}"; exit 1 ;;
      *)      stat "ERROR" "Warning" "Unknown '${COLOR_DANGER}${ANSWER}${COLOR_BASED}'" ;;
    esac
  done

  askNvChad
  askStorage

  echo -e "    Thanks. The rest runs on its own; you can put the phone down.\n"
  AIRIER_YES=1

}
