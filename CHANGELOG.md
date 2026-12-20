# Changelog

All changes airierTermux makes to the original
[myTermux](https://github.com/mayTermux/myTermux) by xShin.

## 1.5.3 (20 December 2026)

### Added

- `ss` takes a screenshot of the terminal, framed like the pictures in
  the README (the Awesomeshot look): cropped to the text, with a title
  bar, rounded corners and a shadow, on a colour gradient. It needs
  root; without it, `ss last` frames the screenshot you took with your
  phone's buttons. `ss 5` waits 5 seconds and takes the whole screen.

### Changed

- The Screenshots folder shortcut is now `shots` (it was `ss`).

### Fixed

- The tests can run on the phone itself. Before, one of them let go of
  the phone's wake lock, so the phone slept and an SSH session dropped.

## 1.5.2 (20 December 2026)

### Fixed

- chfont could close Termux while you moved through the list: it copied
  each font over the old one while Termux was reading it. Fonts are now
  swapped in one step, and only once you stop on one for a moment.
  chcolor swaps its file the same way.
- Icons showing as boxes. The bundled fonts were Nerd Fonts 2 builds,
  without the 6,900 Material Design icons that eza and others use now.
  They're replaced with Nerd Fonts 3.5.1 Mono builds of the same fonts:
  Fira Code, JetBrains Mono and MesloLGS. `airier update` switches the
  font you use to its new build and removes the old files.
- Zooming after `airier help` (or any of our help) now re-wraps it
  properly for the new width.
- `ss` said there was no Screenshots folder on phones that name it
  differently. It now tries Pictures/Screenshots, Pictures/Screenshot,
  DCIM/Screenshots and DCIM/Screenshot.

### Added

- Root mode for rooted phones, off unless you turn it on with
  `airier root on`. It gives you `sudo`, makes ip, arp, route and
  netstat run as root so they show everything, gives root shells a red
  `# root` prompt and their own home, and `airier doctor` checks it.
- `ports`: what's listening on this phone (every port and program with
  root, otherwise an nmap scan).

### Changed

- `ls` is a long list, like `ls -l`, with icons and folders first.

## 1.5.1 (20 December 2026)

### Fixed

- "Permission denied" from network commands. Android blocks apps from
  netlink and /proc/net, so `ip a`, `ip route`, `ip neigh`, `arp`,
  `route` and `netstat` failed. `ip a` and `ip link` now show your
  networks with ifconfig, and the rest say in one line what Android hides
  and what to use instead.
- `ifconfig` no longer warns about /proc/net/dev, and `ifconfig wlan0`
  shows that network instead of nothing.

### Added

- `lanscan`: list the devices on your Wi-Fi with nmap, since Android hides
  the list the phone already has.
- Troubleshooting for Termux or SSH closing by itself: Android's limit on
  background processes, and how to lift it.

## 1.5.0 (19 December 2026)

### Added

- Text that fits your screen. Help from any program (`--help`, `-h`,
  `x help`) wraps under its own column instead of back to the left
  edge, so name/description lists, bullet lists and `usage:` lines keep
  their shape. `h <command>` does the same for anything else.
- Zoom in or out right after help, `tldr` or `ff`, and the screen is laid
  out again for the new width. Help is re-fitted from a saved copy, so
  nothing runs twice; showing or hiding the keyboard doesn't redraw.
- tldr pages by default: tealdeer, the Rust client. The pages download
  during install (and on `airier update`), so `tldr tar` works offline,
  and they refresh monthly. `airier doctor` checks they're there.
- `fitcols`, the re-wrapper behind all this: `some-command | fitcols`.

### Changed

- Every airierTermux help screen (airier, airier backup, airier-ssh,
  gitsetup, ytdl, myip) is rewritten to fit 60 columns, and `tips`
  without fzf fits too.

## 1.4.2 (19 December 2026)

### Changed

- A cleaner keyboard bar: two rows of seven big keys (ESC / - HOME ▲ END
  PGUP, then TAB CTRL ALT ◀ ▼ ▶ PGDN) instead of three crowded rows of
  nine. Extras are a swipe up: `\` `|` `~` `$`, and ESC shows or hides the
  keyboard. The server keys (`chkeys`) use the same two rows.
- `ff` (fastfetch) fits a phone held upright: short labels, plain numbers
  instead of bars, no kernel line, an airierTermux title (Termux has no
  user name to show), and the IP without `/24`.
- `airier update` is quieter: one "Already up to date" instead of two,
  and lines that don't wrap.

### Fixed

- rxfetch showed disk use as raw numbers: Termux's `df` ignores `-h`
  with `-P`. It now reads kilobytes and shows `25G / 227G (12%)`.

## 1.4.1 (19 December 2026)

Fixes for problems found installing on a phone.

### Fixed

- `permission denied: airier` at startup: the `airier` command was saved
  without its executable flag. The installer and `airier update` now make
  everything in `~/.local/bin` runnable, and the `airier` shortcut runs it
  through bash so this can't happen again.
- Package downloads failed as a batch because Termux disabled
  `awesomeshot`. It's removed, and the installer now skips any package the
  mirror doesn't have instead of failing the whole batch.
- The installer could stall after "Opening your new shell". Neovim's
  plugin install and the notifications no longer use the keyboard, and the
  terminal is reset before zsh starts.
- On a phone-width screen the progress lines wrapped and broke apart. They
  now always fit on one line.
- Files that a fresh Termux doesn't have yet showed `FAILED` during the
  backup step. They show `SKIPPED`.
- curl's row in the package list was misaligned.
- rxfetch: long values wrapped into the picture, the package count said
  "Unknown", disk use was blank on Android 16, the brand showed twice and
  the `up` line was out of line.
- The keyboard bar's top row had 8 keys and the others 9, so the columns
  didn't line up. Every row now has 9 (CUT added; ^A on the server keys).
- Arrow keys showed as `ij`, `IJ` and `ʼn` on phones whose font draws the
  arrow characters wrongly. They're now ▲ ◀ ▼ ▶.

## 1.4.0 (19 December 2026)

### Added

- `airier doctor` checks the Termux app, packages, shell, plugins, font,
  colors, Termux:API, storage access, SSH and Git, and says how to fix each
  problem. `airier doctor --fix` does the safe repairs itself.
- `airier backup` saves the whole Termux home folder (SSH keys, servers,
  scripts, projects) and the list of installed packages to phone storage,
  protected by a password. `airier backup restore` puts it back and
  installs the packages again, so you can move to a new phone.
- `gitsetup` signs in to GitHub, sets your name and email (with GitHub's
  private email on offer), sets defaults, and adds your SSH key to GitHub.

### Fixed

- `myip` works on any phone: it finds Wi-Fi, mobile data, hotspot and VPN
  addresses whatever the network is called, and `myip public` shows your
  public IP. It used to look for one maker's network names only.
- `ipconfig` explains itself on Android versions that block `ip`.
- `ytdl` uses yt-dlp instead of youtube-dl, which stopped working on most
  sites. It installs what it needs on first use, saves to your phone's
  Downloads and has `ytdl update`.

### Changed

- neofetch is replaced by fastfetch, with an airierTermux config that
  follows your color scheme. `neo` and `neofetch` run fastfetch, and
  `neoconf` edits its config.

## 1.3.0 (19 December 2026)

### Added

- Saved servers: `hostadd` asks a few questions and saves a server, `hosts`
  picks one and connects, `hostrm` and `hostedit` manage them, and Tab
  completes their names.
- A home screen button for each saved server (Termux:Widget, `SSH/name`).
- `sshkey`: make an ed25519 key, copy it to a server (`sshkey copy`) or to
  GitHub (`sshkey github`). One ssh-agent is shared by every session, so a
  passphrase is typed once until Termux closes. `gitssh` now runs
  `sshkey github`.
- A wake lock while `ssh` or `mosh` runs, so Android doesn't stop Termux
  in the background. The last session to end releases it.
- Keep-alive (a dead connection is noticed in about two minutes) and
  connection reuse (a second session to a server opens at once).
- mosh, per server, for connections that survive network changes.
- tmux on the server, per server or with `sshmux`, so a dropped
  connection loses nothing.
- `chkeys` switches the keyboard bar between editing keys and server keys.
- `phonessh on|off|status` lets your PC log in to the phone.

### Fixed

- The Update airierTermux and System info home screen shortcuts couldn't
  find `airier` and `rxfetch`.
- `myipconf` opened a file that doesn't exist.

### Changed

- airierTermux adds marked blocks to `~/.ssh/config` and never replaces
  your own settings or keys. It saves `~/.ssh/config.before-airier`
  before the first change.
- Removed the commented-out ssh-agent code from `.autostart`.

## 1.2.1 (19 December 2026)

### Fixed

- The one-line install didn't install `bc`, which the installer needs to
  add up download sizes. The installer now installs `bc`, `curl` and `git`
  itself if they're missing, whichever way you start it.

### Changed

- The README is rewritten: a step-by-step install guide for Termux
  beginners, a comparison with myTermux, and troubleshooting.

## 1.2.0 (19 December 2026)

### Added

- One-line install: `curl -fsSL https://raw.githubusercontent.com/airiermonster/airierTermux/main/get.sh | bash`.
- The installer asks everything at the start (install, NvChad, phone
  storage), then runs on its own.
- Phone storage: the installer offers access, `storage` asks later, and the
  folder shortcuts (`dl`, `dcim`, `ss` and the rest) say what to do instead of
  failing when access isn't granted. New: `dcim` for Camera photos.
- Home screen shortcuts for Termux:Widget: Change theme, Quick note, Files,
  System info and Update airierTermux. They respect `lockon`.
- `tips`: search every command and put the one you pick on your prompt.
- An Android notification when a command over 30 seconds finishes.
- `zshspeed` shows how long a new shell takes to start.
- tmux: easy split keys, ALT shortcuts, splits that open in the current
  folder, and a bar that follows your color scheme.
- Backups are pruned to the newest 10. Uninstall backups are always kept.

### Fixed

- zsh plugins no longer clash. zsh-autocomplete is removed: it can't work
  alongside Oh My Zsh and fought fzf history search for the arrow keys and
  Ctrl+R. zsh-syntax-highlighting now loads last, as it must.
- Removed bgnotify, which can't notify on Termux.

### Changed

- Faster startup: no completion permission scan on every shell, no
  subshell to pick the editor, and Oh My Zsh reminds about updates instead
  of stopping to ask.
- tmux-themepack is no longer downloaded.

## 1.1.0 (19 December 2026)

### Added

- `airier sync`: copy changes you made on the phone back into your repo, then
  commit and push them after you confirm. Your login password is never copied.
- `airier check` and a one-line reminder in the first session of the day when
  a new version is out. Turn it off with `airier check off`.
- `airier uninstall`: save the current setup, remove airierTermux, put back
  the files you had before, and switch back to bash.
- 15 color schemes: Catppuccin Mocha, Macchiato, Frappé and Latte; Tokyo
  Night, Storm, Moon and Day; Rosé Pine, Moon and Dawn; Kanagawa Wave, Dragon
  and Lotus; and Nord.
- `chfont` lists eight more Nerd Fonts and downloads the one you pick: Hack,
  Cascadia Code, Source Code Pro, Ubuntu Mono, Victor Mono, Mononoki, 0xProto
  and Inconsolata.
- This changelog and a license notice in the README.

### Fixed

- The Neovim shortcuts (`nvimplug`, `nvimtheme` and the rest) open the files
  the current NvChad uses. Shortcuts for files NvChad no longer has are gone.

### Removed

- Unused files: `.lang-icons` and `optional/neovim-settings`.

## 1.0.0 (19 December 2026)

First airierTermux release.

### Changed

- New name, banner and author: airierTermux by Maximillian.
- Fresh is the default editor. `edit` opens it, and `cheditor` picks another
  (micro, Tilde, ne, dte, Helix, Neovim, Vim, Emacs or nano) and installs it.
- Color, font and prompt changes apply live, with no Termux restart:
  `chcolor`, `chfont`, `chzsh` and the `chtheme` menu preview as you move.
- The installer runs faster, fits a phone held upright, asks before setting up
  NvChad, clones repositories shallowly and opens zsh when it finishes.
- The fetch screen shows only in your first session, not every tab.
- Termux:API calls time out instead of hanging when the app isn't installed.

### Added

- Packages: Python, Node.js, GitHub CLI, fastfetch, Fresh, micro and Tilde.
- `airier update` and `airier restore`, with a backup before every change.
- `lockon` and `lockoff`: a password screen that stores only a salted hash.
- Editing keys on the keyboard bar: SAVE, UNDO, COPY, PASTE, FIND, ALL, PGUP
  and PGDN.
- Syntax checks, ShellCheck and smoke tests on GitHub Actions.

### Removed

- The music player (mpd, mpc, ncmpcpp) and clang.
