#!/usr/bin/env bash

VERSION="1.4.1"
BUILD_DATE="19 December 2026"
AUTHOR="Maximillian"

function banner() {

  if ! wide; then
    echo -e "
  ${COLOR_SUCCESS}airierTermux${COLOR_BASED} v${VERSION}
  by ${AUTHOR} · ${BUILD_DATE}
"
    return
  fi

  echo -e "
    ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
    ┃        _       _            _____                              ┃
    ┃  __ _ (_) _ _ (_) ___  _ _ |_   _| ___  _ _  _ __   _  _ __ __ ┃
    ┃ / _\` || || '_|| |/ -_)| '_|  | |  / -_)| '_|| '  \ | || |\ \ / ┃
    ┃ \__,_||_||_|  |_|\___||_|    |_|  \___||_|  |_|_|_| \_,_|/_\_\ ┃
    ┃                                                                ┃
    ┃                  🚀 Version    : ${VERSION}                         ┃
    ┃                  📅 Build Date : ${BUILD_DATE}              ┃
    ┃                  ⚙️ Author     : ${AUTHOR}                    ┃
    ┃                                                                ┃
    ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
  "
}
