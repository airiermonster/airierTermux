#!/usr/bin/env bash

# Credits:
#   Bash Spinner : https://github.com/tlatsas/bash-spinner
#   WhiteSur-GTK-Theme (Line 148-217) : https://github.com/vinceliuice/WhiteSur-gtk-theme/blob/master/lib-core.sh

# Author: xShin
#
# Display awesome looping loading 
#
# Usage:
#   1. Source this file on your shell script
#   2. Start the animation:
#      start_ghost "[parameter1]" -> this parameter will display your message
#   3. Run your command
#   4. stop_ghost "[parameter1]" -> this parameter your command's exit status
#
# Also see: test.sh

export COLOR_DEFAULT="\033[0m"
export COLOR_BLUE="\033[1;34m"
export COLOR_MAGENTA="\033[1;35m"
export COLOR_CYAN="\033[1;36m"
export COLOR_GREEN="\033[1;32m"
export COLOR_RED="\033[1;31m"
export COLOR_YELLOW="\033[1;33m"

ICON="● " #  •
OK="SUCCESS"
NO="FAILED"

ARRAY_ANIMATION=(
  "${COLOR_BLUE}${ICON}${COLOR_GREEN}${ICON}${COLOR_YELLOW}${ICON}${COLOR_RED}${ICON}${COLOR_MAGENTA}${ICON}    "
  " ${COLOR_GREEN}${ICON}${COLOR_YELLOW}${ICON}${COLOR_RED}${ICON}${COLOR_MAGENTA}${ICON}${COLOR_BLUE}${ICON}   "
  "  ${COLOR_RED}${ICON}${COLOR_MAGENTA}${ICON}${COLOR_YELLOW}${ICON}${COLOR_BLUE}${ICON}${COLOR_GREEN}${ICON}  "
  "   ${COLOR_MAGENTA}${ICON}${COLOR_BLUE}${ICON}${COLOR_GREEN}${COLOR_YELLOW}${ICON}${ICON}${COLOR_RED}${ICON} "
  "    ${COLOR_BLUE}${ICON}${COLOR_GREEN}${ICON}${COLOR_RED}${ICON}${COLOR_YELLOW}${ICON}${COLOR_MAGENTA}${ICON}"
)

# How wide a message looks on screen: without colour codes.
function visibleLength() {
  local PLAIN
  PLAIN="$(printf '%b' "$1" | sed 's/\x1b\[[0-9;]*m//g')"
  echo "${#PLAIN}"
}

function screenColumns() {
  local COLS="${COLUMNS}"
  [[ -n ${COLS} ]] || COLS="$(stty size < /dev/tty 2> /dev/null | cut -d' ' -f2)"
  echo "${COLS:-80}"
}

function animation() {

 case $1 in

   start )

      # Five dots fit next to the message on a wide screen. On a phone the
      # line would wrap, and every frame would print a new broken line, so
      # use one dot that changes colour instead.
      local FRAMES=("${ARRAY_ANIMATION[@]}") MESSAGE="$2" COLS
      COLS=$(screenColumns)
      if (( $(visibleLength "$MESSAGE") + 16 > COLS )); then
        FRAMES=("${COLOR_BLUE}${ICON}" "${COLOR_GREEN}${ICON}" "${COLOR_YELLOW}${ICON}" "${COLOR_RED}${ICON}" "${COLOR_MAGENTA}${ICON}")
        # Still too long for one dot: shorten the message itself.
        if (( $(visibleLength "$MESSAGE") + 5 > COLS )); then
          MESSAGE="$(printf '%b' "$MESSAGE" | sed 's/\x1b\[[0-9;]*m//g; s/^ *//')"
          MESSAGE="  ${MESSAGE:0:$(( COLS - 8 ))}…"
        fi
      fi

      while true; do
        for i in 0 1 2 3 4 3 2 1; do
          printf "\r\033[2K${COLOR_DEFAULT}%b %b" "$MESSAGE" "${FRAMES[i]}"
          sleep 0.12
        done
      done

   ;;

   stop )

     if [[ -z ${3} ]]; then
       echo "Animation not running"
       exit 1
     fi

     kill ${3} > /dev/null 2>&1
     # Let it stop before writing over its line.
     while kill -0 ${3} 2> /dev/null; do sleep 0.02; done

     # 0 worked, 2 had nothing to do, anything else failed.
     local RESULT
     case $2 in
       0) RESULT="${COLOR_GREEN}${OK}${COLOR_DEFAULT}" ;;
       2) RESULT="${COLOR_YELLOW}SKIPPED${COLOR_DEFAULT}" ;;
       *) RESULT="${COLOR_RED}${NO}${COLOR_DEFAULT}" ;;
     esac

     # The whole line on one row: shorten the arrow, then the message, so
     # it never wraps on a narrow screen.
     local MESSAGE="${4}" COLS SHOWN
     COLS=$(screenColumns)
     SHOWN="$(printf '%b' "$RESULT" | sed 's/\x1b\[[0-9;]*m//g')"
     if (( $(visibleLength "$MESSAGE") + ${#SHOWN} + 10 <= COLS )); then
       printf "\r\033[2K${COLOR_DEFAULT}%b  --> [ %b ]\n" "$MESSAGE" "$RESULT"
     else
       MESSAGE="$(printf '%b' "$MESSAGE" | sed 's/\x1b\[[0-9;]*m//g; s/^ *//')"
       # "  " + message + " [ " + result + " ]", one column spare.
       local ROOM=$(( COLS - ${#SHOWN} - 8 ))
       (( ${#MESSAGE} > ROOM )) && MESSAGE="${MESSAGE:0:$(( ROOM - 1 ))}…"
       printf "\r\033[2K${COLOR_DEFAULT}  %s [ %b ]\n" "$MESSAGE" "$RESULT"
     fi

   ;;

   * )

      echo "invalid argument, try again with {start/stop}"
      exit 1

   ;;


  esac
}

function start_animation() {

  setCursor off
  animation_message="${1}"
  animation "start" "${1}" &
  animation_pid=${!}
  disown

}

function stop_animation() {

  local STATUS=$1
  animation "stop" "$STATUS" "$animation_pid" "$animation_message"
  unset animation_pid animation_message
  setCursor on
  return "$STATUS"

}
