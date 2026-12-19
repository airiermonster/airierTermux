#!/usr/bin/env bash

PACKAGES=(
  bat curl eza fastfetch fresh-editor fzf gh git
  imagemagick inotify-tools lf micro mosh neovim
  nodejs-lts openssh python tealdeer termux-api tilde
  tmux unzip wget zsh
)

# Print "name version download-size unit installed-size unit" per package.
function packageInfo() {

  apt show "$@" 2> /dev/null | awk '
    /^Package:/        { name = $2 }
    /^Version:/        { version = $2 }
    /^Download-Size:/  { download = $2; download_unit = $3; gsub(/,/, "", download)
                         # apt says "unknown" for some installed packages:
                         # there is nothing to download.
                         if (download == "unknown") { download = 0; download_unit = "kB" } }
    /^Installed-Size:/ { installed = $2; installed_unit = $3; gsub(/,/, "", installed) }
    /^$/ {
      if (name) print name, version, download, download_unit, installed, installed_unit
      name = version = download = download_unit = installed = installed_unit = ""
    }
    END { if (name) print name, version, download, download_unit, installed, installed_unit }'

}

function packages() {

  setCursor off

  AVAILABLE=()
  UNAVAILABLE=()
  KB_DOWNLOAD_SIZE=0
  MB_DOWNLOAD_SIZE=0

  KB_INSTALLED_SIZE=0
  MB_INSTALLED_SIZE=0

  echo -e "‏‏‎‏‏‎ ‎ ‎‏‏‎  ‎📦 Getting Information Packages"

  if wide; then
    echo -e "
    ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
    ┃                                 Information Packages                                ┃
    ┣━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┫
    ┃      Package Name              Version             Download           Installed     ┃
    ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛"
  else
    printf "\n  ${COLOR_WARNING}%-13s %-12s %9s %9s${COLOR_BASED}\n" "Package" "Version" "Download" "Installed"
  fi

  # One apt call for every package instead of six per package. Keep only
  # the first (newest) entry when a package lists several versions.
  declare -A PACKAGE_INFO
  while read -r NAME REST; do
    [[ -z "${PACKAGE_INFO[$NAME]}" ]] && PACKAGE_INFO[$NAME]="${REST}"
  done < <(packageInfo "${PACKAGES[@]}")

  for PACKAGE in "${PACKAGES[@]}"; do

    # A name apt could not resolve in the batch gets one more try on its own.
    [[ -z "${PACKAGE_INFO[$PACKAGE]}" ]] && PACKAGE_INFO[$PACKAGE]="$(packageInfo "${PACKAGE}" | head -n 1 | cut -d' ' -f2-)"
    # Still unknown: the mirror doesn't have it (Termux removed it, say).
    # Skip it so one missing package can't stop the rest.
    if [[ -z "${PACKAGE_INFO[$PACKAGE]}" ]]; then
      printf "  ${COLOR_SUCCESS}%-13.13s${COLOR_BASED} ${COLOR_DANGER}not available, skipped${COLOR_BASED}\n" "${PACKAGE}"
      UNAVAILABLE+=("${PACKAGE}")
      continue
    fi
    AVAILABLE+=("${PACKAGE}")

    PACKAGE_NAME=${PACKAGE}
    read -r VERSION DOWNLOAD_SIZE UNIT_DOWNLOAD_SIZE INSTALLED_SIZE UNIT_INSTALLED_SIZE <<< "${PACKAGE_INFO[$PACKAGE]}"

    if wide; then
      printf  "    ┃      ${COLOR_SUCCESS}%-13s${COLOR_BASED}          ${COLOR_WARNING}%10s${COLOR_BASED}              ${COLOR_WARNING}%-4s${COLOR_BASED} %-2s             ${COLOR_WARNING}%-4s${COLOR_BASED} %-2s     ┃\n" $PACKAGE_NAME $VERSION ${DOWNLOAD_SIZE} "${UNIT_DOWNLOAD_SIZE}" ${INSTALLED_SIZE} "${UNIT_INSTALLED_SIZE}"
      echo -e "    ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛"
    else
      printf "  ${COLOR_SUCCESS}%-13.13s${COLOR_BASED} %-12.12s %6s %-2s %6s %-2s\n" "${PACKAGE_NAME}" "${VERSION}" "${DOWNLOAD_SIZE}" "${UNIT_DOWNLOAD_SIZE}" "${INSTALLED_SIZE}" "${UNIT_INSTALLED_SIZE}"
    fi

    if [[ "${UNIT_DOWNLOAD_SIZE}" == "kB" && "${UNIT_INSTALLED_SIZE}" == "MB" ]]; then

      KB_DOWNLOAD_SIZE=$(echo "${KB_DOWNLOAD_SIZE} + ${DOWNLOAD_SIZE} / 1024" | bc -l | xargs -i printf "%'.1f" {})
      MB_INSTALLED_SIZE=$(echo "${MB_INSTALLED_SIZE} + ${INSTALLED_SIZE}" | bc -l | xargs -i printf "%'.1f" {})

    elif [[ "${UNIT_DOWNLOAD_SIZE}" == "MB" && "${UNIT_INSTALLED_SIZE}" == "kB" ]]; then

      MB_DOWNLOAD_SIZE=$(echo "${MB_DOWNLOAD_SIZE} + ${DOWNLOAD_SIZE}" | bc -l | xargs -i printf "%'.1f" {})
      KB_INSTALLED_SIZE=$(echo "${KB_INSTALLED_SIZE} + ${INSTALLED_SIZE} / 1024" | bc -l | xargs -i printf "%'.1f" {})

    elif [[ "${UNIT_DOWNLOAD_SIZE}" == "kB" && "${UNIT_INSTALLED_SIZE}" == "kB" ]]; then

      KB_DOWNLOAD_SIZE=$(echo "${KB_DOWNLOAD_SIZE} + ${DOWNLOAD_SIZE} / 1024" | bc -l | xargs -i printf "%'.1f" {})
      KB_INSTALLED_SIZE=$(echo "${KB_INSTALLED_SIZE} + ${INSTALLED_SIZE} / 1024" | bc -l | xargs -i printf "%'.1f" {})

    elif [[ "${UNIT_DOWNLOAD_SIZE}" == "MB" && "${UNIT_INSTALLED_SIZE}" == "MB" ]]; then

      MB_DOWNLOAD_SIZE=$(echo "${MB_DOWNLOAD_SIZE} + ${DOWNLOAD_SIZE}" | bc -l | xargs -i printf "%'.1f" {})
      MB_INSTALLED_SIZE=$(echo "${MB_INSTALLED_SIZE} + ${INSTALLED_SIZE}" | bc -l | xargs -i printf "%'.1f" {})

    fi

  done

  TOTAL_DOWNLOAD_SIZE=$(echo "${KB_DOWNLOAD_SIZE} + ${MB_DOWNLOAD_SIZE}" | bc -l | xargs -i printf "%'.1f" {})
  TOTAL_INSTALLED_SIZE=$(echo "${KB_INSTALLED_SIZE} + ${MB_INSTALLED_SIZE}" | bc -l | xargs -i printf "%'.1f" {})

  if wide; then
    printf    "    ┃     [ ${COLOR_WARNING}%5s${COLOR_BASED} ]  ─────────────────────────────────> ${COLOR_WARNING}%6s${COLOR_BASED} %-2s           ${COLOR_WARNING}%6s${COLOR_BASED} %-2s     ┃" "TOTAL" ${TOTAL_DOWNLOAD_SIZE} "MB" ${TOTAL_INSTALLED_SIZE} "MB"
    echo -e "\n    ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛"
  else
    printf "  ${COLOR_WARNING}%-26s${COLOR_BASED} %6s %-2s %6s %-2s\n" "Total" "${TOTAL_DOWNLOAD_SIZE}" "MB" "${TOTAL_INSTALLED_SIZE}" "MB"
  fi

  echo ""

}

function installPackages() {

  setCursor off

  echo -e "\n‏‏‎‏‏‎ ‎ ‎‏‏‎  ‎📦 Downloading Packages\n"

  # Install everything in one apt run: one dependency check and one download
  # pass instead of one per package.
  start_animation "       Installing ${COLOR_WARNING}'${COLOR_SUCCESS}${#AVAILABLE[@]} packages${COLOR_WARNING}'${COLOR_BASED} ..."
  pkg i -y "${AVAILABLE[@]}" < /dev/null &> /dev/null
  stop_animation $?

  for PACKAGE in "${AVAILABLE[@]}"; do

    # If the batch stopped early (a package missing from the mirror, say),
    # install the rest one at a time.
    if ! dpkg -s "${PACKAGE}" &> /dev/null; then
      start_animation "       Retrying ${COLOR_WARNING}'${COLOR_SUCCESS}${PACKAGE}${COLOR_WARNING}'${COLOR_BASED} ..."
      pkg i -y "${PACKAGE}" < /dev/null &> /dev/null
      dpkg -s "${PACKAGE}" &> /dev/null
      stop_animation $?
    fi

  done

  # The tldr pages, so "tldr tar" works straight away, even offline.
  if command -v tldr &> /dev/null; then
    start_animation "       Downloading ${COLOR_WARNING}'${COLOR_SUCCESS}tldr pages${COLOR_WARNING}'${COLOR_BASED} ..."
    timeout 120 tldr --update < /dev/null &> /dev/null
    stop_animation $?
  fi

  setCursor on

}
