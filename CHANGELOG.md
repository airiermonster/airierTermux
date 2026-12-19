# Changelog

All changes airierTermux makes to the original
[myTermux](https://github.com/mayTermux/myTermux) by xShin.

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
