<h1 align="center">airierTermux</h1>

<p align="center">My personal Termux setup by Maximillian, built on <a href="https://github.com/mayTermux/myTermux">myTermux</a> by xShin</p>

<p align="center">
  <a href="./LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue.svg"></a>
</p>

## What's Included

The installer sets up zsh with oh-my-zsh, Neovim (NvChad), tmux, the `lf` file manager, Nerd Fonts and 23 color schemes, plus these packages:

| Purpose | Packages |
| --- | --- |
| Shell & terminal | `zsh` `tmux` `fzf` `bat` `eza` `lf` `inotify-tools` |
| Editors | `fresh-editor` (default) `micro` `tilde` `neovim` |
| Development | `git` `gh` (GitHub CLI) `python` `nodejs-lts` (with npm) `openssh` |
| Downloads & archives | `curl` `wget` `unzip` |
| System info | `fastfetch` `neofetch` `termux-api` |
| Screenshots | `awesomeshot` `imagemagick` |

## Switching Themes

Every change applies straight away. You never need to restart Termux.

| Command | What it does |
| --- | --- |
| `chtheme` | One menu for colors, fonts and prompt. Keeps coming back until you press Esc |
| `chcolor` | Pick a color scheme. The whole terminal recolors as you move through the list |
| `chfont` | Pick a font. The font changes as you move through the list |
| `chzsh` | Pick a prompt theme, with a preview. Applies to the shell you're in |

In the pickers, use the arrow keys or type to filter. Enter keeps the highlighted choice and Esc puts back the one you started with.

You can also skip the list: `chcolor dracula`, `chzsh simple`, `chcolor random`, `chfont random`.

## Text Editors

Fresh opens by default. It works like a notepad: tap to place the cursor, drag to select, menus, a file tree, and the usual Ctrl+S, Ctrl+C, Ctrl+V and Ctrl+Z. micro and Tilde are installed too, and Neovim (with NvChad) is still there for anyone who prefers it.

```bash
edit notes.txt
```

`edit` opens your default editor. So do git commit messages and every config shortcut (`zshconf`, `aliasconf`, `termconf` and the rest).

Run `cheditor` to pick a different default from a list. It also offers ne, dte, Helix, Vim, Emacs and nano, and installs the one you pick if it isn't installed yet. `cheditor micro` switches directly.

## Updating

```bash
airier update
```

This pulls the latest version from this repo, re-applies the dotfiles, installs any new packages and reloads your shell. Your color scheme, font, prompt theme and login password are kept. Every file it replaces is saved first in `~/.airier-backups/`.

Run `airier version` to see what you have installed.

## Handy Commands

| Command | What it does |
| --- | --- |
| `lockon` / `lockoff` | Turn on a password screen for new Termux sessions (only a salted hash is stored), or turn it off |
| `gitcom fix the login screen` | `git commit -m` without needing quotes |
| `convi in.mp4 out.mp4` | Convert a video to H.264 |
| `ff` / `rxfetch` | Show system info. The fetch screen appears on its own only in your first session, not in every tab or tmux pane |

## Video Installation

> Click the thumbnail to watch the install video. It's from the original myTermux project; the steps are the same.

[![myTermux Thumbnail](https://user-images.githubusercontent.com/64394320/170211137-554dfd78-8424-4699-876c-7483b45de068.png)](https://www.youtube.com/watch?v=sYkNxK_44Zg "myTermux - Installation")

## Installation Dependencies

> **Attention!**
>
> - [Termux must be **F-Droid** Version](https://f-droid.org/en/packages/com.termux/) because Termux from Playstore no longer maintained because there are some problems with the Playstore publishing
> - [Termux:API must be installed](https://f-droid.org/en/packages/com.termux.api/) airierTermux uses Termux:API commands from Termux:API like fetch `termux-battery-status`

  <details open>
  <summary><strong>Update Repository & Upgrade Package</strong></summary>

```bash
pkg update && pkg upgrade
```

  </details>

  <details>
  <summary><strong>git & bc</strong></summary>

- Package `git` for cloning or downloading repository
- Package `bc` for calculate repository size which will be cloning or downloading

```bash
pkg i -y git bc
```

  </details>

## Installation airierTermux

  <details open>
  <summary><strong>Clone or Download This Repository</strong></summary>

```bash
git clone --depth=1 https://github.com/airiermonster/airierTermux.git
```

  </details>

  <details>
  <summary><strong>Run Script Installer</strong></summary>

- Move to Folder

```bash
cd airierTermux
```

- export variable `COLUMNS` and `LINES`

> This variable function so that the installer script can read the
> `column` and `row` widths of Termux Application so that later it
> matches the output during the installation process.

```bash
export COLUMNS LINES
```

- Execute Installer

```bash
./install.sh
```

![Error](https://user-images.githubusercontent.com/64394320/170210843-a4ee5203-2892-4083-81a8-fe89981cac80.png)

> If you get error message `Please Zoom Out`.
> Zoom Out on Termux Application then run again the script

> If the row and column widths of the application are correct,
> the script will automatically run, like this:

![banner_out](https://user-images.githubusercontent.com/64394320/170211059-9d740d4f-b657-4da5-a319-a3e09af0be3b.png)

> Then follow the installation until it's finished. When it's done it opens your new zsh right away. There's no need to restart Termux.

  </details>

## :camera_flash: Screenshots

> Screenshots are from the original myTermux project.

> This screenshot take by [**Awesomeshot**](https://github.com/mayTermux/awesomeshot) and system fetch by [**rxfetch-termux**](https://github.com/mayTermux/rxfetch-termux)

- System Fetch

  > rxfetch

  ![rxfetch](https://user-images.githubusercontent.com/64394320/170211137-554dfd78-8424-4699-876c-7483b45de068.png)

  > neofetch

  ![neofetch_out](https://user-images.githubusercontent.com/64394320/170211168-9e44dab1-7047-4f12-985c-3608b93ee033.png)

- Colorschemes

  <details>
  <summary>Show Preview</summary>

  ![colorscheme](https://i.ibb.co/4Vjdk89/out2.png)

  </details>

- [NVIM] - Text Editor

  ![nvim_out](https://user-images.githubusercontent.com/64394320/170211252-e11d41cf-7674-40e5-b1f8-11ac3320a83f.png)

  <details>
  <summary>Show Theme</summary>

  ![NvChad Theme](https://i.ibb.co/6DqyPqT/final-text-editor.png)

  </details>

- [COLORTOYS] - Pipes

  ![pipes](https://user-images.githubusercontent.com/66439853/178114136-25a80169-2413-4a92-ac4b-e0df649da5f2.png)

- [COLORTOYS] - Panes, Bar, Bloks

  ![panes-bar-bloks](https://user-images.githubusercontent.com/66439853/178114094-1e1a9956-46f9-446b-a527-86b61e9c77e0.png)

- [NYANCAT]

  ![nyancat_out](https://user-images.githubusercontent.com/64394320/170211265-40e42967-1aee-40ad-9a39-11e9a45139ee.png)

## Credits

- [xShin / mayTermux](https://github.com/mayTermux/myTermux) Original myTermux project this setup is based on
- [siduck](https://github.com/siduck) Neovim Setup (NvChad), Colorscheme (onedark-siduck)
- [owl4ce](https://github.com/owl4ce) First time getting to know dotfiles
- [adi1090x](https://github.com/adi1090x) Termux Setup
- [bandithijo](https://github.com/bandithijo) Awesome screenshot like MacOS using imagemagick script
- [lwotcynna](https://github.com/lwotcynna) Contibutor
- [nekonako](https://github.com/nekonako) Colorscheme nekonako-djancoeg, nekonako-hue, nekonako-om-mar
- [Dotfiles Indonesia](https://t.me/dotfiles_id)
- [Vim Indonesia](https://t.me/VimID)
- [Bashid.org](https://t.me/bashidorg)

## Colorscheme

- [catppuccin/termux](https://github.com/catppuccin/termux)
