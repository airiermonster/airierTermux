#!/usr/bin/env bash

# The boxed tables need 101 columns. On a narrower screen, such as a phone
# held upright, the installer prints the same information as plain lists.
REQUIRE_COLS=101
COMPACT=""

# True when there's room for the boxed tables.
function wide() {

  [[ -z ${COMPACT} ]]

}

function screenSize() {

  # Read the size from the terminal itself, so nobody has to run
  # `export COLUMNS LINES` first.
  if [[ -z ${COLUMNS} || -z ${LINES} ]]; then
    read -r LINES COLUMNS < <(stty size < /dev/tty 2> /dev/null)
  fi

  COLUMNS=${COLUMNS:-80}
  LINES=${LINES:-24}
  export COLUMNS LINES

  if (( COLUMNS < REQUIRE_COLS )); then
    COMPACT=1
  fi

  ${1}

}
