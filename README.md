<h1 align="center">airierTermux</h1>

<p align="center">My personal Termux setup by Maximillian, built on <a href="https://github.com/mayTermux/myTermux">myTermux</a> by xShin</p>

<p align="center">
  <a href="./LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue.svg"></a>
</p>

## What's Included

The installer sets up zsh with oh-my-zsh (with history search, suggestions as you type and syntax highlighting), Neovim (NvChad, optional), tmux, the `lf` file manager, Nerd Fonts and 38 color schemes, plus these packages:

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

There are 38 color schemes, including Catppuccin (Mocha, Macchiato, Frappé, Latte), Tokyo Night (Night, Storm, Moon, Day), Rosé Pine (main, Moon, Dawn), Kanagawa (Wave, Dragon, Lotus) and Nord.

`chfont` also lists eight extra Nerd Fonts marked "download": Hack, Cascadia Code, Source Code Pro, Ubuntu Mono, Victor Mono, Mononoki, 0xProto and Inconsolata. Pick one and it downloads (2–3 MB) and applies.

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

Changed your mind? `airier restore` lists your backups (newest first) and puts back the one you pick. It saves your current files first, so a restore can be undone the same way.

Run `airier version` to see what you have installed.

When a new version is out, the first session of the day shows one line saying so. `airier check` looks right away; `airier check off` turns the reminder off.

### Saving your own changes

Changed an alias or a config file on your phone? `airier sync` copies your changes back into the repo, shows what changed, and after you say yes commits and pushes them to GitHub. It only copies files the repo already has, so your login password never leaves the phone. The first time, sign in to GitHub with `gh auth login` and then `gh auth setup-git`.

### Uninstalling

`airier uninstall` saves everything airierTermux added to `~/.airier-backups/`, removes it, puts back the files you had before installing, and switches the shell back to bash. Installed packages stay. It prints the one command that puts airierTermux back if you change your mind.

## Handy Commands

Type `tips` to search all of them. Enter puts the command on your prompt, so you can add to it or press Enter again to run it.

| Command | What it does |
| --- | --- |
| `storage` | Let Termux see your phone's files (the installer offers this too). Then `sd`, `dl`, `dcim`, `ss`, `ms` and `ds` jump to main storage, Downloads, Camera, Screenshots, Movies and Documents |
| Long commands | When a command takes over 30 seconds, you get an Android notification as it finishes, so you can use other apps meanwhile (needs the Termux:API app) |
| `zshspeed` | How long a new shell takes to start |
| `lockon` / `lockoff` | Turn on a password screen for new Termux sessions (only a salted hash is stored), or turn it off |
| `gitcom fix the login screen` | `git commit -m` without needing quotes |
| `convi in.mp4 out.mp4` | Convert a video to H.264 |
| Keyboard bar | The top row of extra keys is one-tap editing: SAVE, UNDO, COPY, PASTE, FIND, ALL, PGUP and PGDN. Swipe up on SAVE for redo, and on PASTE for the Android clipboard |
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

Open a fresh Termux and paste this one line:

```bash
curl -fsSL https://raw.githubusercontent.com/airiermonster/airierTermux/main/get.sh | bash
```

It installs git if needed, downloads airierTermux to `~/airierTermux` and starts the installer. Running it again later updates the folder and reinstalls.

  <details>
  <summary><strong>Or install by hand</strong></summary>

```bash
pkg install -y git
git clone --depth=1 https://github.com/airiermonster/airierTermux.git
cd airierTermux
./install.sh
```

  </details>

> It works on a phone held upright: on a narrow screen it shows plain lists instead of wide tables, so there's no need to zoom out.
>
> It asks two questions at the start: whether to set up Neovim with NvChad (say no if you don't use Neovim; Fresh is the default editor either way), and whether Termux may see your phone's files. After that it runs on its own.
>
> When it's done it opens your new zsh right away. There's no need to restart Termux.

## :camera_flash: Screenshots

> These screenshots are from the original myTermux project. To replace them with your own, see [docs/screenshots](docs/screenshots/README.md).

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

## Home Screen Shortcuts

Install the [Termux:Widget](https://f-droid.org/packages/com.termux.widget/) app, then add its widget to your home screen. It lists these one-tap shortcuts:

| Shortcut | What it does |
| --- | --- |
| Change theme | Opens the colors, fonts and prompt menu |
| Quick note | Opens today's note (`~/notes/YYYY-MM-DD.md`) in your editor |
| Files | Browses your phone's storage with `lf` |
| System info | Shows the fetch screen |
| Update airierTermux | Runs `airier update` |

If you turned on `lockon`, shortcuts ask for the password first. Add your own by putting a script in `~/.shortcuts/`.

## tmux

`tmux` splits the screen into panes and tabs. Tap a pane or tab to switch to it, and swipe to scroll back. Its bar uses your color scheme, so it changes with `chcolor`.

| Keys | What they do |
| --- | --- |
| Ctrl+b then `\|` / `-` | Split side by side / top and bottom |
| Ctrl+b then `c` | New tab |
| Ctrl+b then `x` | Close the pane (asks first) |
| ALT + arrows | Move between panes |
| ALT + 1–9 | Go to tab 1–9 |

Tap CTRL or ALT on the keyboard bar, then the next key. All the keys are listed at the top of `~/.tmux.conf`.

## Changes and License

airierTermux is a modified version of [myTermux](https://github.com/mayTermux/myTermux) by xShin, released under the GNU General Public License v3.0 like the original (see [LICENSE](LICENSE)). Maximillian modified it starting in December 2026. Every change is listed in [CHANGELOG.md](CHANGELOG.md) and in the git history.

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

- [catppuccin/termux](https://github.com/catppuccin/termux) Catppuccin (MIT)
- [folke/tokyonight.nvim](https://github.com/folke/tokyonight.nvim) Tokyo Night (Apache-2.0)
- [rose-pine/alacritty](https://github.com/rose-pine/alacritty) Rosé Pine (MIT)
- [rebelot/kanagawa.nvim](https://github.com/rebelot/kanagawa.nvim) Kanagawa (MIT)
- [nordtheme/alacritty](https://github.com/nordtheme/alacritty) Nord (MIT)
- [ryanoasis/nerd-fonts](https://github.com/ryanoasis/nerd-fonts) The fonts `chfont` downloads
