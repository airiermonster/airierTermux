#!/usr/bin/env bash
#
# Smoke tests for the bash parts of airierTermux. Termux-only commands (pkg,
# termux-reload-settings, rxfetch) are replaced with small stand-ins.
# Run by GitHub Actions; also runs anywhere with bash:
#   bash tests/smoke.sh

REPO="$(cd "$(dirname "$0")/.." && pwd)"
FAILED=0

check() {
  if eval "$2"; then
    echo "ok   $1"
  else
    echo "FAIL $1"
    FAILED=1
  fi
}

export HOME="$(mktemp -d)"
STUBS="$(mktemp -d)"
export PATH="${STUBS}:${PATH}"
cp -R "${REPO}/.scripts" "${REPO}/.config" "${REPO}/.colorscheme" "${REPO}/.termux" "${HOME}/"
mkdir -p "${HOME}/.fonts"
printf 'font A' > "${HOME}/.fonts/Font A.ttf"

stub() {  # stub <name> <body>
  printf '#!/usr/bin/env bash\n%s\n' "$2" > "${STUBS}/$1"
  chmod +x "${STUBS}/$1"
}
stub termux-reload-settings 'echo reload >> "$HOME/reloads"'
stub rxfetch 'echo FETCH'
stub pkg 'touch "$(dirname "$0")/${@: -1}"; chmod +x "$(dirname "$0")/${@: -1}"'

# --- Colors and fonts -------------------------------------------------------

COLORS="${HOME}/.scripts/colorscheme/colors.sh"
bash "${COLORS}" dracula > /dev/null
check "chcolor <name> applies the scheme" 'cmp -s "$HOME/.termux/colors.properties" "$HOME/.colorscheme/dracula.colors"'
check "chcolor <name> remembers it" '[[ $(cat "$HOME/.config/mytermux/colorscheme/used.log") == dracula.colors ]]'
check "chcolor <name> reloads Termux" '[[ -s $HOME/reloads ]]'
check "chcolor refuses unknown schemes" '! bash "$COLORS" no-such-scheme > /dev/null'
check "chcolor random picks a real scheme" 'bash "$COLORS" random > /dev/null && [[ -f $HOME/.colorscheme/$(sed "s/.colors$//" "$HOME/.config/mytermux/colorscheme/used.log").colors ]]'

bash "${HOME}/.scripts/fonts/fonts.sh" "Font A" > /dev/null
check "chfont <name> handles spaces" '[[ $(cat "$HOME/.termux/font.ttf") == "font A" ]]'

# Stand-in for the Nerd Fonts download: build a small archive on the spot.
stub curl 'while [[ $# -gt 1 ]]; do [[ $1 == -o ]] && { OUT=$2; shift; }; shift; done
D=$(mktemp -d); echo "hack font" > "$D/HackNerdFontMono-Regular.ttf"
tar -cJf "$OUT" -C "$D" HackNerdFontMono-Regular.ttf'
FONTS="${HOME}/.scripts/fonts/fonts.sh"
check "chfont marks fonts that need downloading" 'bash "$FONTS" --preview "Hack Nerd Font Mono (download)" | grep -q "Not on your phone yet"'
check "browsing a download entry does not download it" '! bash "$FONTS" --apply "Hack Nerd Font Mono (download)" && [[ ! -f "$HOME/.fonts/Hack Nerd Font Mono.ttf" ]]'
bash "${FONTS}" "Hack Nerd Font Mono" > /dev/null 2>&1
check "picking a download entry downloads and applies it" '[[ $(cat "$HOME/.termux/font.ttf") == "hack font" ]]'

# --- Login screen -----------------------------------------------------------

LOGIN="${HOME}/.scripts/system/login.sh"
check "login screen is off by default" 'timeout 3 bash "$LOGIN" < /dev/null'
printf 'my pass\nmy pass\n' | bash "${LOGIN}" --set > /dev/null
check "lockon stores a hash, not the password" '! grep -q "my pass" "$HOME/.config/mytermux/login/passwd"'
check "the right password unlocks" 'printf "my pass\n" | TERM=dumb timeout 5 bash "$LOGIN" > /dev/null 2>&1'
check "a wrong password stays locked" '! printf "nope\n" | TERM=dumb timeout 3 bash "$LOGIN" > /dev/null 2>&1'
bash "${LOGIN}" --off > /dev/null
check "lockoff removes it" '[[ ! -f $HOME/.config/mytermux/login/passwd ]]'

# --- Startup fetch ----------------------------------------------------------

AUTOSTART="${REPO}/.autostart"
( SHLVL=0 bash -c "source '${AUTOSTART}'; sleep 3" > "${HOME}/first-tab" ) &
sleep 1
check "the first session shows the fetch" 'grep -q FETCH "$HOME/first-tab"'
check "a second tab skips the fetch" '[[ -z $(SHLVL=0 bash -c "source \"$AUTOSTART\"" | grep FETCH) ]]'
check "a tmux pane skips the fetch" '[[ -z $(TMUX=1 SHLVL=0 bash -c "source \"$AUTOSTART\"" | grep FETCH) ]]'
wait
check "a new session after the first closed shows the fetch" '[[ -n $(SHLVL=0 bash -c "source \"$AUTOSTART\"" | grep FETCH) ]]'

# --- Default editor ---------------------------------------------------------

EDITOR_SH="${HOME}/.scripts/editor/editor.sh"
bash "${EDITOR_SH}" tilde > /dev/null
check "cheditor installs a missing editor" '[[ -f $STUBS/tilde ]]'
check "cheditor remembers the command" '[[ $(cat "$HOME/.config/mytermux/editor/used.log") == tilde ]]'
bash "${EDITOR_SH}" helix > /dev/null
check "helix is saved as its command, hx" '[[ $(cat "$HOME/.config/mytermux/editor/used.log") == hx ]]'
check "cheditor refuses unknown editors" '! bash "$EDITOR_SH" notepad > /dev/null'

# --- Uninstall --------------------------------------------------------------

UHOME="$(mktemp -d)"
mkdir -p "${UHOME}/.config/mytermux" "${UHOME}/.oh-my-zsh"
cp -R "${REPO}/.local" "${REPO}/.aliases" "${UHOME}/"
echo "${REPO}" > "${UHOME}/.config/mytermux/repo.path"
echo "my own zshrc" > "${UHOME}/.zshrc.2020.01.01-00.00.00.backup"
echo "airier zshrc" > "${UHOME}/.zshrc"
stub chsh 'echo "$*" > "$HOME/chsh.log"'
HOME="${UHOME}" bash "${UHOME}/.local/bin/airier" uninstall -y > /dev/null 2>&1
check "uninstall puts back the file from before" '[[ $(cat "$UHOME/.zshrc") == "my own zshrc" ]]'
check "uninstall removes airierTermux files" '[[ ! -e $UHOME/.aliases && ! -e $UHOME/.oh-my-zsh ]]'
check "uninstall switches back to bash" '[[ $(cat "$UHOME/chsh.log") == "-s bash" ]]'
check "uninstall saves a backup first" 'ls "$UHOME"/.airier-backups/uninstall-*.tar.gz > /dev/null 2>&1'
rm -rf "${UHOME}"

# --- Backups ----------------------------------------------------------------

PHOME="$(mktemp -d)"
mkdir -p "${PHOME}/.airier-backups"
for i in $(seq -w 1 14); do touch -d "2026-12-01 10:${i}" "${PHOME}/.airier-backups/update-x${i}.tar.gz"; done
touch -d "2026-11-01" "${PHOME}/.airier-backups/uninstall-old.tar.gz"
HOME="${PHOME}" bash -c "source <(sed -n '/^BACKUP_DIR=/p;/^pruneBackups()/,/^}/p' '${REPO}/.local/bin/airier'); pruneBackups" > /dev/null
check "only the newest 10 update backups are kept" '[[ $(ls "$PHOME"/.airier-backups/update-*.tar.gz | wc -l) -eq 10 && ! -f $PHOME/.airier-backups/update-x01.tar.gz ]]'
check "uninstall backups are never pruned" '[[ -f $PHOME/.airier-backups/uninstall-old.tar.gz ]]'
rm -rf "${PHOME}"

# --- One-line installer -----------------------------------------------------

check "get.sh refuses to run outside Termux" '! PREFIX=/usr bash "$REPO/get.sh" > /dev/null'
check "a half-downloaded get.sh runs nothing" '[[ -z $(head -c 600 "$REPO/get.sh" | AIRIER_FORCE=1 bash 2> /dev/null) ]]'

# --- Shell setup ------------------------------------------------------------

check "zsh-syntax-highlighting is the last plugin" '[[ $(sed -n "/^plugins=(/,/^)/p" "$REPO/.zshrc" | grep -v "^)" | tail -1 | tr -d " ") == zsh-syntax-highlighting ]]'
check "zsh-autocomplete is not loaded" '! sed -n "/^plugins=(/,/^)/p" "$REPO/.zshrc" | grep -q zsh-autocomplete'
check "every tips line has a command and a description" '! grep -v "^#" "$REPO/.scripts/system/tips.txt" | grep -qvP "^[^\t]+\t[^\t]+$"'
check "folder shortcuts explain missing storage access" '[[ $(bash -c "shopt -s expand_aliases; source \"$REPO/.aliases\" 2> /dev/null; _airier_cd_storage /no-such-sdcard-here" 2>&1) == *"storage"* ]]'
for SHORTCUT in "${REPO}"/.shortcuts/*; do
  check "shortcut '${SHORTCUT##*/}' asks for the login password first" "grep -q 'login.sh' \"${SHORTCUT}\""
done

# --- SSH --------------------------------------------------------------------

SHOME="$(mktemp -d)"
ASSH="${REPO}/.local/bin/airier-ssh"
mkdir -p "${SHOME}/.ssh"
printf 'Host work\n  HostName w.example.com\n  ServerAliveInterval 5\n' > "${SHOME}/.ssh/config"
sshG() { command ssh -F "$SHOME/.ssh/config" -G "$1" 2> /dev/null | awk -v k="$2" '$1 == k { print $2; exit }'; }
HOME="${SHOME}" bash "${ASSH}" setup
cp "${SHOME}/.ssh/config" "${SHOME}/first"
HOME="${SHOME}" bash "${ASSH}" setup
check "ssh setup keeps your own config" 'grep -q "HostName w.example.com" "$SHOME/.ssh/config" && [[ -f $SHOME/.ssh/config.before-airier ]]'
check "ssh setup twice changes nothing" 'cmp -s "$SHOME/first" "$SHOME/.ssh/config"'
if command -v ssh > /dev/null; then
  check "your own ssh settings win over the defaults" '[[ $(sshG work serveraliveinterval) == 5 ]]'
  check "the keep-alive default applies to other servers" '[[ $(sshG other serveraliveinterval) == 30 && $(sshG other controlmaster) == auto ]]'
fi
HOME="${SHOME}" bash "${ASSH}" add home me@10.0.0.2:2222 --tmux > /dev/null
HOME="${SHOME}" bash "${ASSH}" add vps root@vps.example.com --mosh --no-button > /dev/null
if command -v ssh > /dev/null; then
  check "hostadd saves user, address and port" '[[ $(sshG home user) == me && $(sshG home hostname) == 10.0.0.2 && $(sshG home port) == 2222 ]]'
fi
check "hostadd refuses a name that's taken" '! HOME="$SHOME" bash "$ASSH" add home x@y > /dev/null'
check "hostadd makes a home screen button" '[[ -x $SHOME/.shortcuts/SSH/home ]] && [[ ! -e $SHOME/.shortcuts/SSH/vps ]]'
check "hosts lists every server" '[[ $(HOME="$SHOME" bash "$ASSH" hostnames | xargs) == "home vps work" ]]'
HOME="${SHOME}" bash "${ASSH}" rm home > /dev/null
check "hostrm forgets the server and its button" '[[ $(HOME="$SHOME" bash "$ASSH" hostnames | xargs) == "vps work" && ! -e $SHOME/.shortcuts/SSH/home ]]'
check "hostrm leaves your own entries alone" '! HOME="$SHOME" bash "$ASSH" rm work > /dev/null && grep -q "Host work" "$SHOME/.ssh/config"'

stub ssh 'echo "ssh $*" >> "$HOME/ssh.log"; sleep "${STUB_SLEEP:-0}"'
stub mosh 'echo "mosh $*" >> "$HOME/ssh.log"'
stub termux-wake-lock 'echo lock >> "$HOME/wake.log"'
stub termux-wake-unlock 'echo unlock >> "$HOME/wake.log"'
HOME="${SHOME}" bash "${ASSH}" connect vps > /dev/null
check "a server saved with --mosh connects with mosh" 'grep -q "^mosh --experimental-remote-ip=remote vps" "$SHOME/ssh.log"'
HOME="${SHOME}" bash "${ASSH}" mux work > /dev/null
check "sshmux opens tmux on the server" 'grep -q "^ssh -t work .*tmux new-session -A -s airier" "$SHOME/ssh.log"'
rm -f "${SHOME}/wake.log"
( HOME="${SHOME}" STUB_SLEEP=2 bash "${ASSH}" run ssh a ) &
sleep 1
HOME="${SHOME}" bash "${ASSH}" run ssh b
check "a second session shares the wake lock" '[[ $(cat "$SHOME/wake.log" | xargs) == lock ]]'
wait
check "the wake lock is released after the last session" '[[ $(cat "$SHOME/wake.log" | xargs) == "lock unlock" ]]'

mkdir -p "${SHOME}/.termux" "${SHOME}/.config/mytermux"
cp "${REPO}/.termux/termux.properties" "${SHOME}/.termux/"
cp -R "${REPO}/.config/mytermux/keys" "${SHOME}/.config/mytermux/"
HOME="${SHOME}" bash "${ASSH}" keys > /dev/null
check "chkeys switches to the server keys" 'grep -q "display: \"TMUX\"" "$SHOME/.termux/termux.properties" && grep -q "^allow-external-apps" "$SHOME/.termux/termux.properties"'
HOME="${SHOME}" bash "${ASSH}" keys > /dev/null
check "chkeys switches back exactly" 'cmp -s "$SHOME/.termux/termux.properties" "$REPO/.termux/termux.properties"'

HOME="${SHOME}" bash "${ASSH}" unsetup
check "uninstall keeps saved servers in your ssh config" 'grep -q "Host vps" "$SHOME/.ssh/config" && grep -q "Host work" "$SHOME/.ssh/config" && ! grep -q airierTermux "$SHOME/.ssh/config"'
rm -f "${STUBS}/ssh" "${STUBS}/mosh"
rm -rf "${SHOME}"

# --- Aliases ----------------------------------------------------------------

check "gitcom keeps the whole message" '[[ $(bash -c "git() { printf \"<%s>\" \"\$@\"; }; source \"$REPO/.aliases\" 2> /dev/null; gitcom fix the login") == "<commit><-m><fix the login>" ]]'

rm -rf "${HOME}" "${STUBS}"
exit "${FAILED}"
