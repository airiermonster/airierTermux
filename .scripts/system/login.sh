#!/usr/bin/env bash
#
# Optional password screen for new Termux sessions.
#
#   lockon    set (or change) your password and turn the screen on
#   lockoff   turn it off
#
# Only a salted SHA-256 hash of the password is stored, in
# ~/.config/mytermux/login/passwd (readable by you only).
#
# This keeps casual eyes out of your terminal. It is not real security:
# anyone holding the unlocked phone can open a Termux failsafe session.
#
# Based on the login screen from myTermux by xShin.

RED="\e[91m"
YELLOW="\e[93m"
GREEN="\e[92m"
DEFAULT="\e[39m"

PASSWD_FILE="${HOME}/.config/mytermux/login/passwd"

hashPassword() {
  printf '%s:%s' "$1" "$2" | sha256sum | cut -d' ' -f1
}

readPassword() {
  local PROMPT="$1" CHAR
  PASSWORD=""
  while IFS= read -p "${PROMPT}" -r -s -n 1 CHAR; do
    [[ -z ${CHAR} ]] && break
    if [[ ${CHAR} == $'\177' || ${CHAR} == $'\b' ]]; then
      if [[ -n ${PASSWORD} ]]; then
        PASSWORD="${PASSWORD%?}"
        PROMPT=$'\b \b'
      else
        PROMPT=""
      fi
      continue
    fi
    PROMPT='*'
    PASSWORD+="${CHAR}"
  done
  echo
}

setPassword() {
  readPassword "New password: "
  local FIRST="${PASSWORD}"
  if [[ -z ${FIRST} ]]; then
    echo -e "${YELLOW}Empty password, nothing changed.${DEFAULT}"
    exit 1
  fi
  readPassword "Repeat password: "
  if [[ ${FIRST} != "${PASSWORD}" ]]; then
    echo -e "${RED}Passwords don't match, nothing changed.${DEFAULT}"
    exit 1
  fi
  local SALT
  SALT="$(head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n')"
  mkdir -p "$(dirname "${PASSWD_FILE}")"
  ( umask 077; echo "${SALT}:$(hashPassword "${SALT}" "${FIRST}")" > "${PASSWD_FILE}" )
  chmod 600 "${PASSWD_FILE}"
  echo -e "${GREEN}Login screen is on.${DEFAULT} New Termux sessions will ask for this password."
}

case "$1" in
  --set)
    setPassword
    exit
    ;;
  --off)
    rm -f "${PASSWD_FILE}"
    echo "Login screen is off."
    exit
    ;;
esac

# Nothing to check against: the screen is off.
[[ -f ${PASSWD_FILE} ]] || exit 0

IFS=: read -r SALT HASH < "${PASSWD_FILE}"

# Ctrl-C does nothing here, so the screen can't be skipped with it.
trap '' INT

clear
while true; do
  echo -e "\nWelcome to Termux!\n"
  readPassword "Password: "
  if [[ $(hashPassword "${SALT}" "${PASSWORD}") == "${HASH}" ]]; then
    unset PASSWORD
    clear
    break
  fi
  echo -e "\nStatus: ${RED}Wrong password.${DEFAULT}"
  sleep 1
  clear
done
