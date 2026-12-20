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
# Run on a phone, the real ones would drop the phone's wake lock
# (the uninstall test lets go of it) and the phone would sleep.
stub termux-wake-lock 'echo lock >> "$HOME/wake.log"'
stub termux-wake-unlock 'echo unlock >> "$HOME/wake.log"'
stub termux-media-scan ':'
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
bash "$FONTS" --apply "Hack Nerd Font Mono (download)"; sleep 1
check "browsing a download entry does not download it" '[[ ! -f "$HOME/.fonts/Hack Nerd Font Mono.ttf" ]]'
printf 'font B' > "${HOME}/.fonts/Font B.ttf"; printf 'font C' > "${HOME}/.fonts/Font C.ttf"
bash "$FONTS" --apply "Font B"; bash "$FONTS" --apply "Font C"; sleep 1.5
check "browsing fonts applies only where you stop" '[[ $(cat "$HOME/.termux/font.ttf") == "font C" ]]'
check "a font swap leaves no half-written file" '[[ ! -e $HOME/.termux/font.ttf.new ]]'
bash "${HOME}/.scripts/fonts/fonts.sh" "Font A" > /dev/null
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
# On a phone that already has tilde there's nothing to install.
if ! command -v tilde > /dev/null; then
  bash "${EDITOR_SH}" tilde > /dev/null
  check "cheditor installs a missing editor" '[[ -f $STUBS/tilde ]]'
else
  bash "${EDITOR_SH}" tilde > /dev/null
fi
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
check "folder shortcuts explain missing storage access" '[[ $(bash -c "eval \"\$(sed -n \"/^function _airier_cd_storage/,/^}/p\" \"$REPO/.aliases\" | sed \"s#/sdcard#/no-such-sdcard-here#g\")\"; _airier_cd_storage /no-such-sdcard-here/x" 2>&1) == *"storage"* ]]'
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

# --- Tools ------------------------------------------------------------------

stub ifconfig 'printf "lo: flags=73\n        inet 127.0.0.1  netmask 255.0.0.0\nrmnet_data2: flags=65\n        inet 10.45.3.9  netmask 255.255.255.252\nwlan0: flags=4163\n        inet 192.168.1.50  netmask 255.255.255.0\n"'
IPS="$(bash "${REPO}/.scripts/system/ip.sh")"
check "myip finds Wi-Fi and mobile data" '[[ $IPS == *"Wi-Fi        192.168.1.50"* && $IPS == *"Mobile data  10.45.3.9"* && $IPS != *127.0.0.1* ]]'
check "myip says when a network isn't there" '[[ $(bash "$REPO/.scripts/system/ip.sh" hotspot) == "Not connected to Hotspot." ]]'
rm -f "${STUBS}/ifconfig"
check "ytdl asks for a link instead of failing" '[[ $(bash "$REPO/.local/bin/ytdl" mp3 < /dev/null) == "Give a link: ytdl mp3 <link>" ]]'
if python3 -c pass 2> /dev/null; then
  check "the fastfetch config is valid" 'python3 -c "import json,re,sys; json.loads(re.sub(r\"(?m)^\\s*//.*$\", \"\", open(sys.argv[1]).read()))" "$REPO/.config/fastfetch/config.jsonc"'
fi
check "neofetch is gone from the package list" '! grep -qw neofetch "$REPO/helper/package.sh"'

# --- Doctor -----------------------------------------------------------------

DHOME="$(mktemp -d)"
mkdir -p "${DHOME}/.config/mytermux"
echo "${REPO}" > "${DHOME}/.config/mytermux/repo.path"
stub dpkg-query 'case "$*" in *" zsh"|*" git") echo "install ok installed" ;; esac'
DOC="$(HOME="${DHOME}" bash "${REPO}/.local/bin/airier" doctor 2>&1)"
DOC_STATUS=$?
NOT_INSTALLED="$(grep "Not installed:" <<< "${DOC}")"
check "doctor lists packages that aren't installed" '[[ $NOT_INSTALLED == *"Not installed: bat"* && " $NOT_INSTALLED " != *" git "* ]]'
check "doctor finds a missing oh-my-zsh" '[[ $DOC == *"oh-my-zsh is missing"* ]]'
check "doctor says it's broken with its exit code" '(( DOC_STATUS == 1 ))'
check "doctor offers the fixes" '[[ $DOC == *"doctor --fix can do this for you: "*"pkg install -y bat"* ]]'
rm -f "${STUBS}/dpkg-query"
rm -rf "${DHOME}"

# --- Full backup ------------------------------------------------------------

if command -v openssl > /dev/null; then
  BHOME="$(mktemp -d)"
  BDIR="$(mktemp -d)"
  mkdir -p "${BHOME}/.ssh" "${BHOME}/storage/shared" "${BHOME}/.cache"
  echo key > "${BHOME}/.ssh/id_ed25519"
  echo photo > "${BHOME}/storage/shared/photo.jpg"
  echo junk > "${BHOME}/.cache/junk"
  stub apt-mark 'echo mosh; echo zsh'
  ABK="${REPO}/.local/bin/airier-backup"
  HOME="${BHOME}" AIRIER_BACKUP_DIR="${BDIR}" AIRIER_BACKUP_PASS=testpass1 bash "${ABK}" > /dev/null
  BFILE="$(ls "${BDIR}"/airier-backup-*.tar.gz.enc 2> /dev/null | head -1)"
  check "airier backup makes a password-protected file" '[[ -s $BFILE ]] && ! tar -tzf "$BFILE" &> /dev/null'
  LISTED="$(AIRIER_BACKUP_PASS=testpass1 openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -pass env:AIRIER_BACKUP_PASS < "$BFILE" | tar -tzf -)"
  check "the backup has your keys but not phone files or caches" '[[ $LISTED == *.ssh/id_ed25519* && $LISTED == *backup-packages.txt* && $LISTED != *photo.jpg* && $LISTED != *junk* ]]'
  rm -rf "${BHOME}/.ssh"
  HOME="${BHOME}" AIRIER_BACKUP_DIR="${BDIR}" AIRIER_BACKUP_PASS=wrong AIRIER_YES=1 bash "${ABK}" restore "${BFILE}" > /dev/null 2>&1
  check "a wrong password changes nothing" '[[ ! -e $BHOME/.ssh ]]'
  stub apt-mark 'echo zsh'
  stub pkg 'echo "$*" > "$HOME/pkg.log"'
  HOME="${BHOME}" AIRIER_BACKUP_DIR="${BDIR}" AIRIER_BACKUP_PASS=testpass1 AIRIER_YES=1 bash "${ABK}" restore "${BFILE}" > /dev/null 2>&1
  check "restore puts your files back" '[[ $(cat "$BHOME/.ssh/id_ed25519") == key ]]'
  check "restore saves the current setup first" 'ls "$BHOME"/.airier-backups/before-backup-restore-*.tar.gz &> /dev/null'
  check "restore installs the missing packages" '[[ $(cat "$BHOME/pkg.log") == "install -y mosh" ]]'
  stub pkg 'touch "$(dirname "$0")/${@: -1}"; chmod +x "$(dirname "$0")/${@: -1}"'
  rm -f "${STUBS}/apt-mark"
  rm -rf "${BHOME}" "${BDIR}"
fi

# --- Git setup --------------------------------------------------------------

GHOME="$(mktemp -d)"
stub gh 'case "$1 $2" in "auth status") exit 0 ;; "api user") case "$*" in *name*) echo "Test Person" ;; *login*) echo tperson ;; *id*) echo 4242 ;; esac ;; "ssh-key list") exit 0 ;; *) exit 0 ;; esac'
stub ssh 'echo "Hi tperson! You have successfully authenticated, but GitHub does not provide shell access."; exit 1'
mkdir -p "${GHOME}/.ssh"
: > "${GHOME}/.ssh/id_ed25519"
echo "ssh-ed25519 AAAATEST phone" > "${GHOME}/.ssh/id_ed25519.pub"
printf '\ny\n\n' | HOME="${GHOME}" GIT_CONFIG_NOSYSTEM=1 bash "${REPO}/.local/bin/gitsetup" > /dev/null 2>&1
check "gitsetup takes your name from GitHub" '[[ $(HOME="$GHOME" git config --global user.name) == "Test Person" ]]'
check "gitsetup offers the private GitHub email" '[[ $(HOME="$GHOME" git config --global user.email) == 4242+tperson@users.noreply.github.com ]]'
check "gitsetup sets main as the default branch" '[[ $(HOME="$GHOME" git config --global init.defaultBranch) == main ]]'
rm -f "${STUBS}/gh" "${STUBS}/ssh"
rm -rf "${GHOME}"

# --- Install fixes (1.4.1) --------------------------------------------------

check "every command in .local/bin is executable in git" '! git -C "$REPO" ls-files -s .local/bin | grep -v "^100755"'
check "awesomeshot is gone (Termux disabled it)" '! grep -qw awesomeshot "$REPO/helper/package.sh"'
# Count the keys in each row: commas outside { } and quotes, plus one.
keyCounts() {
  grep -h "^    \[" "$@" | awk '{
    line = $0; sub(/^ *\[/, "", line); sub(/\],? *\\$/, "", line); sub(/\] *\\$/, "", line)
    depth = 0; q = 0; n = 1
    for (i = 1; i <= length(line); i++) {
      c = substr(line, i, 1)
      if (c == "\047" || c == "\"") q = !q
      else if (!q && c == "{") depth++
      else if (!q && c == "}") depth--
      else if (!q && depth == 0 && c == ",") n++
    }
    print n
  }' | sort -u | xargs
}
check "every keyboard row has seven keys" '[[ $(keyCounts "$REPO/.config/mytermux/keys/edit.keys" "$REPO/.config/mytermux/keys/ssh.keys") == 7 ]]'
check "the keyboard bar has two rows" '[[ $(grep -c "^    \[" "$REPO/.config/mytermux/keys/edit.keys") == 2 && $(grep -c "^    \[" "$REPO/.config/mytermux/keys/ssh.keys") == 2 ]]'
check "the old layout really was uneven (the test can tell)" '[[ $(git -C "$REPO" show 1e9963e:.config/mytermux/keys/edit.keys | keyCounts -) == "8 9" ]]'
check "the arrow keys use symbols every phone font has" '! grep -qE "[\x27](UP|DOWN|LEFT|RIGHT)[\x27]" "$REPO/.config/mytermux/keys/edit.keys" "$REPO/.config/mytermux/keys/ssh.keys" "$REPO/.termux/termux.properties"'
check "the editing keys match termux.properties" 'grep -qF "$(sed -n 2p "$REPO/.config/mytermux/keys/edit.keys")" "$REPO/.termux/termux.properties"'

# Progress lines must fit a phone screen, or each frame wraps into a new line.
PROGRESS="$(COLUMNS=53 bash -c 'setCursor() { :; }; source "$0/helper/animation.sh"; for m in .zshrc rounded-custom.zsh-theme joshskidmore/zsh-fzf-history-search; do start_animation "       Installing \e[93m${m}\e[0m ..."; sleep 0.3; stop_animation 0; done; start_animation "       Backup .autostart ..."; sleep 0.2; stop_animation 2' "$REPO" | tr '\r' '\n' | sed 's/\x1b\[[0-9;?]*[A-Za-z]//g')"
# The widest line, in characters (not bytes: ● … ━ take several each).
maxWidth() {
  local LINE MAX=0
  while IFS= read -r LINE; do
    LINE="$(LC_ALL=C.UTF-8 bash -c 'echo ${#1}' _ "$LINE")"
    (( LINE > MAX )) && MAX=$LINE
  done
  echo "$MAX"
}
check "progress lines fit a 53-column screen" '(( $(maxWidth <<< "$PROGRESS") <= 53 ))'
check "nothing to back up says SKIPPED, not FAILED" '[[ $PROGRESS == *"Backup .autostart ...  --> [ SKIPPED ]"* ]]'

stub getprop 'case $1 in ro.product.board) echo Infinix-X6850 ;; ro.com.google.clientidbase) echo android-transsion ;; ro.product.brand) echo Infinix ;; ro.product.model) echo "Infinix X6850" ;; esac'
stub uname '[[ $1 == -r ]] && echo 6.12.58-android16-6-g59d87130986d-ab15472332-4k || echo Android'
stub uptime 'echo "up 1 day, 8 hours, 27 minutes"'
stub free 'echo "      total used"; echo "Mem:   8050 5658"'
# Like Termux's df: kilobytes, whatever -h says.
stub df 'echo "Filesystem 1K-blocks Used Available Use% Mounted on"; echo "/dev/block/dm-50 115343360 39845888 75497472 35% /data"'
stub dpkg-query 'for i in 1 2 3; do echo .; done'
FETCH="$(COLUMNS=53 SHELL=/bin/zsh bash "${REPO}/.local/bin/rxfetch" | sed 's/\x1b\[[0-9;]*m//g')"
check "rxfetch fits a 53-column screen" '(( $(maxWidth <<< "$FETCH") <= 53 ))'
check "rxfetch counts packages and shows disk use" '[[ $FETCH == *"pkgs   3 (dpkg)"* && $FETCH == *"disk   38G / 110G (35%)"* ]]'
check "rxfetch shows the phone model once" '[[ $FETCH == *"phone  Infinix X6850"* ]]'
for s in getprop uname uptime free df dpkg-query; do rm -f "${STUBS}/${s}"; done

# --- Text that fits the screen ----------------------------------------------

PY=""
for p in python3 python; do "$p" -c pass 2> /dev/null && { PY=$p; break; }; done
for f in airier airier-backup airier-ssh airier-shot gitsetup ytdl; do
  check "$f help fits a 70-column screen" '(( $(bash "$REPO/.local/bin/$f" help 2> /dev/null | maxWidth) <= 70 ))'
done
check "sudo --help fits a 70-column screen" '(( $(bash "$REPO/.local/bin/airier-sudo" --help 2> /dev/null | maxWidth) <= 70 ))'
check "myip help fits a 70-column screen" '(( $(bash "$REPO/.scripts/system/ip.sh" help | maxWidth) <= 70 ))'
if [[ -n $PY ]]; then
  FIT="$(printf '%s\n' \
    '  airier sync      save changes you made on this phone to your GitHub repo' \
    '- Extract all files from archive.tar.gz to the current directory, keeping owners:' \
    'short line  stays' | FITCOLS_WIDTH=40 "$PY" -I "$REPO/.local/bin/fitcols")"
  check "fitcols keeps lines within the width" '(( $(maxWidth <<< "$FIT") <= 40 ))'
  check "fitcols puts a long description under a narrow name" '[[ $(sed -n 1p <<< "$FIT") == "  airier sync" && $(sed -n 2p <<< "$FIT") == "      save"* ]]'
  check "fitcols wraps a list item under its text" '[[ $(sed -n 5p <<< "$FIT") == "  to the"* ]]'
  WIDE="$(printf '  sync    save changes you made on this phone to your GitHub repo\n' | FITCOLS_WIDTH=40 "$PY" -I "$REPO/.local/bin/fitcols")"
  check "fitcols wraps a description under its column" '[[ $(sed -n 2p <<< "$WIDE") == "          "[a-z]* ]]'
  check "fitcols leaves short lines alone" '[[ $(tail -1 <<< "$FIT") == "short line  stays" ]]'
  check "fitcols twice changes nothing" '[[ $(FITCOLS_WIDTH=40 "$PY" -I "$REPO/.local/bin/fitcols" <<< "$FIT") == "$FIT" ]]'
  COLOR="$(printf '  \e[1mname\e[0m      a description long enough to wrap around twice here\n' | FITCOLS_WIDTH=30 "$PY" -I "$REPO/.local/bin/fitcols")"
  check "fitcols keeps colours and measures without them" '[[ $COLOR == *$'"'"'\e[1mname\e[0m'"'"'* ]] && (( $(sed "s/\x1b\[[0-9;]*m//g" <<< "$COLOR" | maxWidth) <= 30 ))'
  check "fitcols --save keeps the unwrapped text" 'printf "a  b\n" | "$PY" -I "$REPO/.local/bin/fitcols" --save "$HOME/fitcopy" > /dev/null && [[ $(cat "$HOME/fitcopy") == "a  b" ]]'
fi
check "tealdeer is in the package list" 'sed -n "/^PACKAGES=(/,/^)/p" "$REPO/helper/package.sh" | grep -qw tealdeer'
check "the zsh setup loads fit.zsh" 'grep -q "^source \$HOME/.scripts/zsh/fit.zsh" "$REPO/.zshrc"'
check "the zsh setup loads android.zsh" 'grep -q "^source \$HOME/.scripts/zsh/android.zsh" "$REPO/.zshrc"'
check "the ss Screenshots shortcut isn't overridden" '! grep -qE "^(function ss|ss\(\))" "$REPO/.scripts/zsh/android.zsh"'
check "shots finds a Screenshot folder without the s" 'SD="$HOME/sd"; mkdir -p "$SD/Pictures/Screenshot"; eval "$(sed -n "/^function _airier_cd_storage/,/^}/p" "$REPO/.aliases" | sed "s#/sdcard#$SD#g")"; LIST="$(grep "^alias shots=" "$REPO/.aliases" | sed "s#.*_airier_cd_storage ##; s#\"\$##; s#/sdcard#$SD#g")"; ( _airier_cd_storage $LIST > /dev/null && [[ $PWD == "$SD/Pictures/Screenshot" ]] )'
check "ss takes a screenshot, and isn't the folder any more" 'grep -q "^function ss" "$REPO/.aliases" && sed -n "/^function ss/,/^}/p" "$REPO/.aliases" | grep -q airier-shot && ! grep -q "^alias ss=" "$REPO/.aliases"'
check "ss can be loaded by the tests without running" '( source "$REPO/.local/bin/airier-shot" )'
if command -v magick > /dev/null; then
  # A pretend Termux screenshot: status bar, terminal with one block of
  # text, extra keys (with a margin of background), then the keyboard.
  SHOT="$HOME/shot"; mkdir -p "$SHOT"
  magick -size 200x400 xc:"#101010" \
    -fill "#161616" -draw "rectangle 0,0 199,19" \
    -fill white -draw "rectangle 30,50 80,60" \
    -fill black -draw "rectangle 8,300 191,358" \
    -fill "#202124" -draw "rectangle 0,360 199,399" "$SHOT/raw.png"
  printf "background=#101010\n" > "$SHOT/colors"
  check "ss crops a screenshot to the terminal's text" '( mkdir -p "$HOME/.termux" && cp "$SHOT/colors" "$HOME/.termux/colors.properties" && source "$REPO/.local/bin/airier-shot" && cropTerminal "$SHOT/raw.png" "$SHOT/cut.png" ) && [[ $(magick identify -format "%wx%h" "$SHOT/cut.png") == 131x91 ]]'
  # 131x91 of text, plus the title bar, border, shadow and margin.
  # The top-left corner is the gradient's pink.
  check "ss frames it with a title bar, shadow and gradient" '( source "$REPO/.local/bin/airier-shot" && frame "$SHOT/cut.png" "$SHOT/framed.png" ) && [[ $(magick identify -format "%wx%h" "$SHOT/framed.png") == 357x377 ]] && [[ $(magick "$SHOT/framed.png" -format "%[pixel:p{0,0}]" info:) == "srgb(200,80,192)" ]]'
fi
check "df -h and du -h are never re-wrapped" 'grep -q "(df|du|free|ls|sort" "$REPO/.scripts/zsh/fit.zsh"'

# --- Fonts and root -----------------------------------------------------------

check "every bundled font is a Nerd Fonts 3 Mono build" '[[ $(ls "$REPO/.fonts" | grep -vc "Nerd Font Mono") == 0 && $(ls "$REPO/.fonts" | wc -l) == 8 ]]'
check "the default font is one of the bundled fonts" 'cmp -s "$REPO/.termux/font.ttf" "$REPO/.fonts/$(sed "s/\.ttf$//" "$REPO/.config/mytermux/fonts/used.log").ttf"'
check "every renamed font has its new file" 'sed -n "/^FONT_RENAMES=(/,/^)/p" "$REPO/.local/bin/airier" | grep "|" | sed "s/.*|//; s/\"$//" | while read -r N; do [[ -f "$REPO/.fonts/$N.ttf" ]] || exit 1; done'
FH="$(mktemp -d)"; mkdir -p "$FH/.fonts" "$FH/.termux" "$FH/.config/mytermux/fonts"
printf 'old medium' > "$FH/.fonts/Fira Code Medium Nerd Font Complete Mono.ttf"; printf 'old bold' > "$FH/.fonts/Fira Code Bold Nerd Font.ttf"
printf 'new medium' > "$FH/.fonts/Fira Code Medium Nerd Font Mono.ttf"; printf 'new bold' > "$FH/.fonts/Fira Code Bold Nerd Font Mono.ttf"
printf 'old medium' > "$FH/.termux/font.ttf"; echo "Fira Code Bold Nerd Font.ttf" > "$FH/.config/mytermux/fonts/used.log"
HOME="$FH" bash -c "$(sed -n "/^FONT_RENAMES=(/,/^)/p; /^upgradeFonts() {/,/^}/p" "$REPO/.local/bin/airier"); upgradeFonts" > /dev/null
check "update swaps the font in use for its new build" '[[ $(cat "$FH/.termux/font.ttf") == "new medium" ]]'
check "update fixes an out-of-date font note" '[[ $(cat "$FH/.config/mytermux/fonts/used.log") == "Fira Code Medium Nerd Font Mono.ttf" ]]'
check "update removes the old fonts" '[[ ! -e "$FH/.fonts/Fira Code Bold Nerd Font.ttf" && ! -e "$FH/.fonts/Fira Code Medium Nerd Font Complete Mono.ttf" ]]'
rm -rf "$FH"
# A rooted phone has su, so these two only run where there's none.
ROOTED=""
for SU in /debug_ramdisk/su /sbin/su /system/sbin/su /system/bin/su /system/xbin/su /su/bin/su /magisk/.core/bin/su; do
  [[ -x $SU ]] && ROOTED=1
done
[[ -z $ROOTED ]] && check "sudo says so on a phone without root" '[[ $(bash "$REPO/.local/bin/airier-sudo" id 2>&1) == *"isn'"'"'t rooted"* ]]'
check "sudo quotes what it hands to su" 'eval "$(grep "^quote()" "$REPO/.local/bin/airier-sudo")"; ARG="it'"'"'s \$HOME; x"; [[ $(sh -c "printf %s $(quote "$ARG")") == "$ARG" ]]'
check "sudo in zsh is ours, not tsu" 'grep -q "^function sudo" "$REPO/.scripts/zsh/android.zsh" && grep -q "airier-sudo" "$REPO/.scripts/zsh/android.zsh"'
check "root mode doesn't install tsu" '! grep -q "pkg i -y tsu" "$REPO/.local/bin/airier"'
[[ -z $ROOTED ]] && check "airier root on refuses on a phone without root" '! bash "$REPO/.local/bin/airier" root on > /dev/null 2>&1 && [[ ! -f $HOME/.config/mytermux/root.on ]]'
check "ls is the long list" 'grep -q "^alias ls=\"eza -l " "$REPO/.aliases"'

# --- Aliases ----------------------------------------------------------------

check "gitcom keeps the whole message" '[[ $(bash -c "git() { printf \"<%s>\" \"\$@\"; }; source \"$REPO/.aliases\" 2> /dev/null; gitcom fix the login") == "<commit><-m><fix the login>" ]]'

rm -rf "${HOME}" "${STUBS}"
exit "${FAILED}"
