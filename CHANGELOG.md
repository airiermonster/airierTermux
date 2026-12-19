# Changelog

All changes airierTermux makes to the original
[myTermux](https://github.com/mayTermux/myTermux) by xShin.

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
