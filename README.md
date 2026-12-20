<h1 align="center">airierTermux</h1>

<p align="center">
  A ready-made Termux setup for your Android phone: a good-looking shell, live themes,<br>
  a notepad-style text editor and handy shortcuts, installed with one line.
</p>

<p align="center">
  <a href="https://github.com/airiermonster/airierTermux/releases/latest"><img src="https://img.shields.io/github/v/release/airiermonster/airierTermux?label=version"></a>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue.svg"></a>
  <img src="https://img.shields.io/badge/Android-7%2B-green.svg">
</p>

<p align="center">
  <img src="https://user-images.githubusercontent.com/64394320/170211137-554dfd78-8424-4699-876c-7483b45de068.png" width="420" alt="airierTermux fetch screen">
</p>

airierTermux is by Maximillian, built on [myTermux](https://github.com/mayTermux/myTermux) by xShin. It keeps what made myTermux nice to look at, fixes what was broken, and makes it easy to install and use for people who are new to Termux. See [what changed from myTermux](#whats-new-compared-to-mytermux).

## Contents

- [Install it (step by step)](#install-it-step-by-step)
- [What's new compared to myTermux](#whats-new-compared-to-mytermux)
- [Using airierTermux](#using-airiertermux)
  - [Themes, colors and fonts](#themes-colors-and-fonts)
  - [SSH: connecting to your servers](#ssh-connecting-to-your-servers)
  - [Git and GitHub](#git-and-github)
  - [Text editors](#text-editors)
  - [The keyboard bar](#the-keyboard-bar)
  - [Text that fits your screen](#text-that-fits-your-screen)
  - [tldr: examples for any command](#tldr-examples-for-any-command)
  - [Rooted phones](#rooted-phones)
  - [Handy commands](#handy-commands)
  - [Home screen shortcuts](#home-screen-shortcuts)
  - [tmux: several terminals on one screen](#tmux-several-terminals-on-one-screen)
- [Updating, backups and uninstalling](#updating-backups-and-uninstalling)
  - [Back up everything, or move to a new phone](#back-up-everything-or-move-to-a-new-phone)
  - [Something not working? airier doctor](#something-not-working-airier-doctor)
- [What gets installed](#what-gets-installed)
- [Troubleshooting](#troubleshooting)
- [Screenshots](#screenshots)
- [Changes, license and credits](#changes-license-and-credits)

## Install it (step by step)

New to Termux? Follow these steps in order. You only do this once.

### What you need

- An Android phone or tablet with **Android 7 or newer**.
- A **Wi-Fi connection**. The install downloads a lot of packages, and it can take a while on a slow connection.
- Some free storage space.

### Step 1: Install the Termux app

Install Termux from **F-Droid**, not from the Google Play Store. Termux's own developers call the Play Store version an experimental branch.

1. On your phone, open [Termux on F-Droid](https://f-droid.org/en/packages/com.termux/).
2. Scroll down to the newest version and tap **Download APK**. You don't need the F-Droid app itself.
3. Open the downloaded file. If Android asks, allow your browser to install apps, then tap **Install**.

<details>
<summary><strong>Optional add-on apps (recommended)</strong></summary>

These add extra features. Install them from **the same place you got Termux** (F-Droid). Android refuses to install Termux apps that come from different places, with errors like "App not installed".

| App | What it adds |
| --- | --- |
| [Termux:API](https://f-droid.org/en/packages/com.termux.api/) | Battery level in the fetch screen, and a notification when a long command finishes |
| [Termux:Widget](https://f-droid.org/en/packages/com.termux.widget/) | [Home screen shortcuts](#home-screen-shortcuts) for themes, notes, files and updates |

airierTermux works without them; those features are just skipped.

</details>

### Step 2: Open Termux and update it

Open Termux. Wait for the first setup to finish and the `$` prompt to appear. Then type this and press Enter:

```bash
pkg update && pkg upgrade -y
```

If it stops and asks about a configuration file (`*** ... (Y/I/N/O/D/Z) [default=N] ?`), just press Enter.

> **How to paste into Termux:** copy the command, then long-press anywhere on the Termux screen and tap **Paste**.

### Step 3: Install airierTermux

Paste this one line and press Enter:

```bash
curl -fsSL https://raw.githubusercontent.com/airiermonster/airierTermux/main/get.sh | bash
```

It downloads airierTermux into a folder called `airierTermux` and starts the installer.

### Step 4: Answer three questions

The installer asks everything at the start. Press Enter to accept the answer in capitals (`[Y/n]` means yes):

1. **Install airierTermux?** Yes. Your current settings are backed up first.
2. **Set up Neovim with NvChad?** Say yes only if you use Neovim. Most people can say **n**; the notepad-style editor Fresh is set up either way.
3. **Let Termux see your phone's files?** Yes, if you want to open your Downloads and photos from Termux. Android then asks for permission: tap **Allow**.

Then it runs on its own. You can put the phone down. On a phone held upright it shows simple lists, so you never need to zoom out.

### Step 5: You're done

When it finishes, your new shell opens straight away, with no restart needed. Try:

- `tips` searches every command. Start here.
- `chtheme` changes colors, fonts and the prompt.
- `edit notes.txt` opens a file in the notepad-style editor.

<details>
<summary><strong>Prefer to install by hand?</strong></summary>

```bash
pkg install -y git
git clone --depth=1 https://github.com/airiermonster/airierTermux.git
cd airierTermux
./install.sh
```

The installer installs anything else it needs (`bc`, `curl`) by itself.

</details>

## What's new compared to myTermux

### Easier to use

| | myTermux | airierTermux |
| --- | --- | --- |
| Installing | Install git and bc, clone, run `export COLUMNS LINES`, zoom out until the installer agreed to run, answer Y/n before every step, restart Termux at the end | One line. Three questions at the start, then it runs on its own and opens the new shell when done |
| Phone held upright | "Please Zoom Out" | Works: narrow screens get simple lists |
| Changing colors and fonts | Numbered menus with no preview | Live pickers: the whole terminal changes as you scroll the list. Enter keeps it, Esc puts the old one back |
| Changing the prompt | Started a new shell on top of the old one each time | Changes the shell you're in, with a preview |
| Text editor | Neovim and nano | **Fresh** by default: works like a notepad, with touch, menus and Ctrl+S/C/V/Z. `cheditor` picks from ten editors |
| Keyboard bar | Arrow and modifier keys | Adds one-tap SAVE, UNDO, COPY, PASTE, FIND, ALL, PGUP and PGDN |
| Getting updates | Delete and reinstall | `airier update` keeps your colors, font, prompt, editor and password, and backs up first |
| Finding commands | Read the aliases file | `tips` searches them all |

### Fixed

- **Login screen:** myTermux had a fixed username and password (`xshin`/`xshin`), and Ctrl+C on it closed the Termux app. Now `lockon` sets your own password, stored only as a salted hash, and Ctrl+C does nothing.
- **Fetch on every tab:** the system info screen appeared in every new tab and tmux pane. Now it shows only in your first session.
- **Installer hangs:** without the Termux:API app, notification and battery calls could hang the install and the fetch. They now give up after 5 seconds.
- **Wrong download totals:** sizes with thousands separators didn't add up. Fixed, and package info is read in one go instead of six calls per package.
- **Slow installer:** about 39 seconds of fixed pauses removed, and all packages install in one run.
- **NvChad:** the install no longer opens Neovim halfway through. The `nvimplug`, `nvimtheme` and other shortcuts open files the current NvChad really has.
- **Aliases that lost their arguments:** `gitcom` and `convi` dropped part of what you typed. They work now, and stray `$1`/`$@` in other aliases are gone.
- **Theme log errors:** a mismatch between the saved theme and `.zshrc` caused errors when switching. Fixed.
- **zsh plugins fighting:** zsh-autocomplete can't work alongside Oh My Zsh and fought the history search for the arrow keys and Ctrl+R. It's removed, and syntax highlighting now loads last, as it must. New shells also do less work at startup; `zshspeed` shows how long yours takes.

### Added

- 38 color schemes, including Catppuccin, Tokyo Night, Rosé Pine, Kanagawa and Nord.
- Eight more Nerd Fonts, downloaded only when you pick one.
- Python, Node.js, GitHub CLI and fastfetch (instead of neofetch, which is no longer maintained).
- `airier update`, `restore`, `sync`, `check`, `doctor`, `backup` and `uninstall`.
- `gitsetup`: Git and GitHub ready in one step.
- SSH tools: saved servers with a picker, keys in one step, a wake lock, keep-alive, mosh, tmux on the server, a keyboard bar for servers, and SSH into the phone.
- Home screen shortcuts, a `tips` cheat sheet, easy tmux keys, phone storage shortcuts, and a notification when a long command finishes.
- Automatic checks and tests for the scripts on GitHub.

### Removed

- The music player (mpd, mpc, ncmpcpp) and clang.
- awesomeshot, which Termux no longer offers.
- neofetch, which stopped being maintained in 2024. `neo` and `neofetch` now run fastfetch.
- zsh-autocomplete, bgnotify (it can't notify on Termux) and tmux-themepack.

Every change is listed in [CHANGELOG.md](CHANGELOG.md).

## Using airierTermux

### Themes, colors and fonts

Every change applies straight away. You never need to restart Termux.

| Command | What it does |
| --- | --- |
| `chtheme` | One menu for colors, fonts and prompt. It keeps coming back until you press Esc |
| `chcolor` | Pick a color scheme. The whole terminal recolors as you move through the list |
| `chfont` | Pick a font. It changes as you move through the list |
| `chzsh` | Pick a prompt style, with a preview |

In the lists, use the arrow keys or type to search. **Enter** keeps the highlighted choice; **Esc** puts back the one you started with.

To skip the list, add a name: `chcolor dracula`, `chzsh simple`. Or try `chcolor random` and `chfont random`.

- **38 color schemes**, including Catppuccin (Mocha, Macchiato, Frappé, Latte), Tokyo Night (Night, Storm, Moon, Day), Rosé Pine (main, Moon, Dawn), Kanagawa (Wave, Dragon, Lotus), Nord, Dracula, Gruvbox, One Dark and Ayu.
- **Fonts:** Fira Code, JetBrains Mono and MesloLGS come installed, all Nerd Fonts 3 builds with the full set of icons that `ls`, the prompt and lf use. `chfont` also lists eight marked "download": Hack, Cascadia Code, Source Code Pro, Ubuntu Mono, Victor Mono, Mononoki, 0xProto and Inconsolata. Pick one and it downloads (2–3 MB) and applies. Scrolling past them doesn't download anything.

### SSH: connecting to your servers

airierTermux is set up for using your phone as an SSH client.

**Save a server once, then connect with a tap:**

```bash
hostadd      # answer a few questions: name, address, username, port
hosts        # pick a server from the list and connect
hosts home   # or connect straight to one
```

`hostadd` can also make a **home screen button** for the server (with Termux:Widget, listed as `SSH/name`). `hostrm home` forgets one, and `hostedit` opens your saved servers in the editor. Tab completes server names.

**Log in with a key instead of a password:**

| Command | What it does |
| --- | --- |
| `sshkey` | Makes your SSH key the first time (the modern ed25519 kind), shows it and copies it to the clipboard |
| `sshkey copy home` | Puts your key on a server. You type the password one last time |
| `sshkey github` | Adds your key to your GitHub account |

If you give the key a passphrase, you type it once and it's remembered until Termux closes.

**Staying connected on a phone.** Phones drop connections: the screen turns off, Android pauses apps in the background, Wi-Fi switches to mobile data. airierTermux handles this in four ways:

- **Wake lock:** while `ssh` or `mosh` is running, Termux holds a wake lock so Android doesn't stop it in the background. It's released when your last session ends. To skip it once, use `command ssh`.
- **Keep-alive:** a dead connection is noticed within about two minutes instead of freezing forever.
- **Fast reconnect:** a second session to the same server opens instantly, and stays ready for 10 minutes after you log out.
- **mosh** (optional, per server): stays connected through network changes and sleep. Answer yes to mosh in `hostadd`. The server needs mosh installed too (`sudo apt install mosh` on Debian or Ubuntu).

**Never lose your work:** answer yes to tmux in `hostadd` (or connect with `sshmux home`), and you land in a tmux session on the server. If the connection drops, connect again and you're back exactly where you were. The server needs tmux; without it you just get a normal session.

**A keyboard bar for servers:** `chkeys` swaps the top row to server keys: ^C (stop), ^R (search history), TMUX (tmux's Ctrl+b) and CLR (clear). Swipe up on them for ^D, ^Z, ^A and `~`, and on the arrows for HOME, END, PGUP and PGDN. Run `chkeys` again to get the standard keys back. Updates keep your choice.

**Log in to the phone from your PC:**

```bash
phonessh on    # starts an SSH server and shows the command to type on your PC
phonessh off   # stops it
```

The PC must be on the same Wi-Fi. The first time, it offers to set a Termux password. Turn it off when you're done, especially on public Wi-Fi.

<details>
<summary><strong>Your own ~/.ssh/config is safe</strong></summary>

airierTermux never replaces your `~/.ssh` folder or your keys. It adds two marked blocks to `~/.ssh/config`: saved servers at the top, and its defaults at the bottom, so anything you write yourself takes priority. Before the first change it saves a copy as `~/.ssh/config.before-airier`. `airier uninstall` moves your saved servers into `~/.ssh/config` so they keep working, and removes the rest.

</details>

### Git and GitHub

```bash
gitsetup
```

One command gets Git and GitHub ready. It signs you in to GitHub (you paste a code in your browser), sets your name and email for commits, and offers GitHub's private email so your real address isn't public. It sets sensible defaults (new repos use `main`, your editor opens for commit messages), makes an SSH key if you don't have one, adds it to GitHub, and checks that it works. Run it again any time: it shows what's set and only changes what you say.

Then clone with `gh repo clone NAME`.

### Text editors

**Fresh** opens by default. It works like a notepad: tap to place the cursor, drag to select, open menus, browse a file tree, and use the usual Ctrl+S (save), Ctrl+C, Ctrl+V and Ctrl+Z.

```bash
edit notes.txt
```

`edit` opens your default editor. So do git commit messages and the config shortcuts (`zshconf`, `aliasconf`, `termconf` and the rest).

Want another one? `cheditor` lists ten editors with a short description of each: Fresh, micro, Tilde, ne, dte, Helix, Neovim, Vim, Emacs and nano. It installs the one you pick if needed. `cheditor micro` switches straight away. micro and Tilde come installed, and Neovim (with NvChad, if you chose it) is still there.

### The keyboard bar

Two rows of seven big keys above the keyboard, the ones you need in a terminal:

```
ESC   /    -   HOME   ▲   END  PGUP
TAB  CTRL ALT   ◀     ▼    ▶   PGDN
```

Swipe up on a key for its second one: `/` gives `\`, `-` gives `|`, HOME gives `~`, END gives `$`, and ESC shows or hides the keyboard. In editors, use CTRL with a letter: CTRL then S saves, CTRL then Z undoes. Change the keys with `termconf`.

### Text that fits your screen

On a phone, long help text normally wraps back to the left edge and the columns fall apart. airierTermux wraps it under its own column instead:

```
  airier sync    send changes made here
                 to your GitHub
```

- **Help from any program is fitted**, not just ours: anything you run with `--help` or `-h`, or as `something help`, such as `gh repo --help` or `pip -h`. Lists, tables and `usage:` lines keep their shape. `df -h`, `du -h` and other commands where `-h` means "readable sizes" are left alone.
- **Zoom in or out and it lines up again.** Pinch to change the text size right after help, `tldr` or `ff`, and the screen is redrawn for the new width. Help is re-fitted from a saved copy, so nothing runs twice. Showing or hiding the keyboard doesn't redraw anything.
- **Fit anything else** by putting `h` in front: `h pkg list-installed`.
- **Turn it off** for one command by piping it (`gh repo --help | less`) or putting `command` in front. Turn it off for good with `export AIRIER_FIT=0` near the top of `~/.zshrc`.

### tldr: examples for any command

`tldr` shows the few ways a command is really used, instead of a full manual:

```
tldr tar        tldr ffmpeg        tldr git rebase
```

It's [tealdeer](https://tealdeer-rs.github.io/tealdeer/), the fast tldr written in Rust. The pages are downloaded during install, so it works offline, and they update by themselves once a month (or now with `tldr --update`). Pages are fitted to your screen like help is.

### Rooted phones

Root mode is off unless you turn it on, and only works on a rooted phone (Magisk, KernelSU or APatch):

```
airier root on
```

Allow Termux in the pop-up from your root app. Then:

- `sudo <command>` runs one command as root. It's airierTermux's own, because tsu can't find root on newer Magisk.
- `sudo -s` opens a root shell with a red `# root` prompt. It has its own home folder, `~/.suroot`, so root never leaves files in yours that you can't change. `exit` leaves it.
- `ip`, `arp`, `route` and `netstat` run as root, so they show everything instead of saying what Android hides. `ports` lists every open port and the program behind it.
- `airier doctor` checks that root still answers.

Turn it off with `airier root off`. Root can change Android itself, so take care with what you run as root.

### Handy commands

Type `tips` to search all of them. Enter puts the command on your prompt, so you can add to it or press Enter again to run it.

| Command | What it does |
| --- | --- |
| `tips` | Search every airierTermux command |
| `tldr tar` | Short examples for any command ([more](#tldr-examples-for-any-command)) |
| `h gh repo` | Fit any command's output to your screen ([more](#text-that-fits-your-screen)) |
| `lanscan` | List the devices on your Wi-Fi (needs `pkg install nmap`) |
| `ports` | What's listening on this phone |
| `airier root on` | Rooted phone? Use root: `sudo`, and network commands that show everything ([more](#rooted-phones)) |
| `storage` | Let Termux see your phone's files (if you said no during install) |
| `ss` | A framed screenshot of the terminal, like the ones below (needs root; `ss last` frames one you took) ([more](#screenshots)) |
| `sd` `dl` `dcim` `shots` `ms` `ds` | Jump to main storage, Downloads, Camera, Screenshots, Movies, Documents |
| `open file.pdf` | Open a file in an Android app |
| `hosts` / `hostadd` | Connect to a saved server / save one ([more](#ssh-connecting-to-your-servers)) |
| `lockon` / `lockoff` | Turn a password screen for new sessions on or off |
| `ff` / `neo` | Show system info (the fetch screen / fastfetch) |
| `disk` / `battery` | Show storage use / battery level |
| `largefile` | The 20 biggest things in this folder |
| `ls` / `la` / `lt` | List files with details (like `ls -l`) / including hidden files / as a tree |
| `lf` | Browse files |
| `gitsetup` | Get Git and GitHub ready: sign in, name and email, SSH key ([more](#git-and-github)) |
| `gitcom fix the typo` | `git commit -m` without needing quotes |
| `myip` | This phone's IP addresses (Wi-Fi, mobile data, VPN). `myip public` shows your public IP |
| `ytdl link` | Download a video to your phone's Downloads. `ytdl mp3 link` for just the audio |
| `convi in.mp4 out.mp4` | Convert a video to H.264 |
| `zshspeed` | How long a new shell takes to start |
| `q` / `c` | Close the session / clear the screen |

When a command takes more than 30 seconds, you get an Android notification as it finishes, so you can use other apps meanwhile (needs Termux:API).

### Home screen shortcuts

Install [Termux:Widget](https://f-droid.org/en/packages/com.termux.widget/) (from the same place as Termux), then long-press your home screen, choose **Widgets** and add the Termux widget. It lists these one-tap shortcuts:

| Shortcut | What it does |
| --- | --- |
| Change theme | Opens the colors, fonts and prompt menu |
| Quick note | Opens today's note (`~/notes/YYYY-MM-DD.md`) in your editor |
| Files | Browses your phone's storage |
| System info | Shows the fetch screen |
| Update airierTermux | Runs `airier update` |
| SSH/*name* | Connects to a server you saved with `hostadd` |

If you turned on `lockon`, shortcuts ask for the password first. Add your own by putting a script in `~/.shortcuts/`.

### tmux: several terminals on one screen

Type `tmux` to split the screen into panes and tabs. Tap a pane or tab to switch to it, and swipe to scroll back. Its bar uses your color scheme, so it changes with `chcolor`.

| Keys | What they do |
| --- | --- |
| Ctrl+b, then `\|` | Split side by side |
| Ctrl+b, then `-` | Split top and bottom |
| Ctrl+b, then `c` | New tab |
| Ctrl+b, then `x` | Close the pane (asks first) |
| ALT + arrow | Move between panes |
| ALT + 1–9 | Go to tab 1–9 |

On the keyboard bar, tap CTRL or ALT and then the next key. All the keys are listed at the top of `~/.tmux.conf`.

## Updating, backups and uninstalling

```bash
airier update
```

This downloads the latest airierTermux, applies it, installs any new packages and reloads your shell. Your color scheme, font, prompt, editor and password are kept. Every file it replaces is saved first in `~/.airier-backups/`, which keeps the newest 10 backups.

When a new version is out, your first session of the day shows one line saying so.

| Command | What it does |
| --- | --- |
| `airier update` | Get the latest version |
| `airier restore` | Undo an update: pick a backup to put back. It saves your current files first, so a restore can be undone too |
| `airier check` | Look for a new version now. `airier check off` turns the daily reminder off |
| `airier sync` | Save changes you made on your phone to your own GitHub copy (see below) |
| `airier backup` | Save all of Termux to your phone's storage ([more](#back-up-everything-or-move-to-a-new-phone)) |
| `airier doctor` | Check that everything works, and fix what it can ([more](#something-not-working-airier-doctor)) |
| `airier uninstall` | Put Termux back to how it was before airierTermux |
| `airier version` | Show the installed version |

<details>
<summary><strong>Using airierTermux from your own GitHub copy (airier sync)</strong></summary>

If you [fork](https://github.com/airiermonster/airierTermux/fork) this repo and install from your fork (use the "install by hand" steps with your fork's address), `airier sync` copies the changes you made on your phone (aliases, settings, themes) back into it. It shows what changed, and after you say yes it commits and pushes them to GitHub. It only copies files the repo already has, so your login password never leaves the phone.

The first time, sign in to GitHub with `gh auth login`, then run `gh auth setup-git`.

</details>

<details>
<summary><strong>Uninstalling</strong></summary>

`airier uninstall` first saves everything airierTermux added to `~/.airier-backups/`. Then it removes airierTermux, puts back the files you had before installing, switches the shell back to bash and restores the Termux welcome message. Installed packages stay. At the end it prints the one command that puts airierTermux back if you change your mind.

</details>

### Back up everything, or move to a new phone

`airier update` backups only cover airierTermux's own files. For everything else (your SSH keys and saved servers, scripts, notes and projects), use:

```bash
airier backup                 # save all of Termux; asks for a password
airier backup list            # see your backups
airier backup restore         # pick one and put it back
```

The backup goes to **Internal storage → airierTermux-backups**, so it survives uninstalling Termux and you can copy it to a computer. It also remembers which packages you installed, and a restore installs them again.

**Moving to a new phone:** copy the backup file into the same folder on the new phone, install Termux and airierTermux, then run `airier backup restore`.

The password matters: the backup has your SSH keys, and other apps with file access can read your storage. Without the password the backup can't be opened, so keep it somewhere safe. A restore saves your current setup to `~/.airier-backups` first, so it can be undone. Your phone's own files (`~/storage`) and caches aren't included.

### Something not working? airier doctor

```bash
airier doctor        # check everything
airier doctor --fix  # repair what it can
```

It checks the Termux app, packages, your shell and plugins, the font and colors, the Termux:API app, storage access, SSH and Git, and says how to fix each problem it finds. With `--fix` it does the safe repairs itself: installing missing packages, downloading oh-my-zsh or plugins again, fixing SSH file permissions, and so on.

## What gets installed

| Purpose | Packages |
| --- | --- |
| Shell and terminal | `zsh` with Oh My Zsh, `tmux`, `fzf`, `bat`, `eza`, `lf`, `inotify-tools` |
| Editors | `fresh-editor` (default), `micro`, `tilde`, `neovim` |
| Development | `git`, `gh` (GitHub CLI), `python`, `nodejs-lts` (with npm) |
| Help | `tealdeer` (tldr pages) |
| SSH | `openssh`, `mosh` |
| Downloads and archives | `curl`, `wget`, `unzip` |
| System info | `fastfetch`, `termux-api` |
| Images | `imagemagick` |

zsh plugins: history search with fzf (Ctrl+R), suggestions as you type, and syntax highlighting. Neovim with NvChad is set up only if you say yes during install.

## Troubleshooting

<details>
<summary><strong>"Permission denied" from ip, arp, route or netstat</strong></summary>

Android doesn't let apps read some network details without root, so these fail in any Termux. airierTermux catches them and shows what works instead:

| You type | You get |
| --- | --- |
| `ip a`, `ip link` | Your networks and addresses (from `ifconfig`, which still works) |
| `ifconfig wlan0` | That network only (plain Termux shows nothing here) |
| `ip neigh`, `arp -a` | A pointer to `lanscan`, which finds the devices on your Wi-Fi with nmap |
| `ip route`, `route -n` | A note, and `myip` for your addresses |
| `netstat` | A note, and `nmap localhost` for this phone's open ports |

`ss` takes a screenshot in airierTermux. The network tool is still there as `command ss`, and `ports` uses it for you.

</details>

<details>
<summary><strong>Termux or SSH closes by itself ("Process completed (signal 9)")</strong></summary>

Android stops apps that start many background processes, and some phones (Infinix, Tecno, Xiaomi, Samsung) are stricter than others. To stop it:

1. Settings > Apps > Termux > Battery: **Unrestricted** (or "Don't optimize"). Turn on Auto-start or Background activity if your phone has them.
2. Turn on Developer options (Settings > About phone, tap Build number 7 times), then in Developer options turn on **Disable child process restrictions**.

</details>

<details>
<summary><strong>"App not installed" when adding Termux:API or Termux:Widget</strong></summary>

All Termux apps must come from the same place. If Termux came from F-Droid, get the add-ons from F-Droid too. If you mixed them, uninstall all Termux apps and install them again from one place. Uninstalling Termux deletes its files, so back up anything you need first.

</details>

<details>
<summary><strong>Package downloads fail or are very slow</strong></summary>

Run `termux-change-repo`, pick a mirror close to you, then try again. Run `pkg update && pkg upgrade -y` before installing.

</details>

<details>
<summary><strong>The install stopped halfway</strong></summary>

Paste the install line again. It updates the `airierTermux` folder and starts over. Your old settings were backed up the first time.

</details>

<details>
<summary><strong>"Termux can't see your phone's files yet"</strong></summary>

Run `storage` and tap **Allow** when Android asks. If you said "Don't allow" before, open Android Settings → Apps → Termux → Permissions and allow Files (or Storage).

</details>

<details>
<summary><strong>Something else is wrong</strong></summary>

Run `airier doctor`. It lists what's broken and how to fix it, and `airier doctor --fix` repairs what it can.

</details>

<details>
<summary><strong>Icons show as boxes or question marks</strong></summary>

The font doesn't have the icons. Run `chfont` and pick any font; all the ones it lists include them.

</details>

## Screenshots

Take your own with `ss`. It frames the terminal like the pictures below: a window with a title bar, rounded corners and a shadow, on a colour gradient, the look of [Awesomeshot](https://github.com/Awesomesh0t/awesomeshot). Taking one needs root (`airier root on`). Without root, take a screenshot with your phone's buttons and run `ss last` to frame it.

| Command | What it does |
| --- | --- |
| `ss` | The terminal as it is now, cropped to the text |
| `ss 5` | Waits 5 seconds, then the whole screen, so you can switch apps |
| `ss last` | Frames the newest screenshot in your Screenshots folder |
| `ss photo.png` | Frames any picture |

They're saved in your Screenshots folder as `airier-<date>.png`; `shots` takes you there.

> These screenshots are from the original myTermux project. To replace them with your own, see [docs/screenshots](docs/screenshots/README.md). Taken with [Awesomeshot](https://github.com/mayTermux/awesomeshot); the fetch is [rxfetch](https://github.com/mayTermux/rxfetch-termux).

- **Fetch** (`rxfetch`, shown at the top). The picture below is from neofetch, which `neo` now replaces with fastfetch:

  ![neofetch](https://user-images.githubusercontent.com/64394320/170211168-9e44dab1-7047-4f12-985c-3608b93ee033.png)

- **Color schemes**

  <details>
  <summary>Show preview</summary>

  ![color schemes](https://i.ibb.co/4Vjdk89/out2.png)

  </details>

- **Neovim with NvChad**

  ![nvim](https://user-images.githubusercontent.com/64394320/170211252-e11d41cf-7674-40e5-b1f8-11ac3320a83f.png)

- **Color toys:** `pipesx`, and `panes`, `colorbars`, `bloks`

  ![pipes](https://user-images.githubusercontent.com/66439853/178114136-25a80169-2413-4a92-ac4b-e0df649da5f2.png)

  ![panes, bars and bloks](https://user-images.githubusercontent.com/66439853/178114094-1e1a9956-46f9-446b-a527-86b61e9c77e0.png)

<details>
<summary><strong>For developers: tests</strong></summary>

GitHub Actions checks every push: `bash -n` and `zsh -n` on all scripts, ShellCheck, loading the tmux config, and smoke tests for themes, fonts, the login lock, startup, editors, backups, the installer and uninstall. Run the tests yourself with `bash tests/smoke.sh` and `zsh tests/smoke.zsh`.

</details>

## Changes, license and credits

airierTermux is a modified version of [myTermux](https://github.com/mayTermux/myTermux) by xShin, released under the GNU General Public License v3.0 like the original (see [LICENSE](LICENSE)). Maximillian modified it starting in December 2026. Every change is listed in [CHANGELOG.md](CHANGELOG.md) and in the git history.

### Credits

- [xShin / mayTermux](https://github.com/mayTermux/myTermux): the original myTermux this is built on
- [siduck](https://github.com/siduck): NvChad and the onedark-siduck color scheme
- [owl4ce](https://github.com/owl4ce): dotfiles inspiration
- [adi1090x](https://github.com/adi1090x): Termux setup
- [bandithijo](https://github.com/bandithijo): the macOS-style screenshot script
- [lwotcynna](https://github.com/lwotcynna): myTermux contributor
- [nekonako](https://github.com/nekonako): the nekonako-djancoeg, nekonako-hue and nekonako-om-mar color schemes
- [Dotfiles Indonesia](https://t.me/dotfiles_id), [Vim Indonesia](https://t.me/VimID) and [Bashid.org](https://t.me/bashidorg)

### Color schemes and fonts

- [catppuccin/termux](https://github.com/catppuccin/termux): Catppuccin (MIT)
- [folke/tokyonight.nvim](https://github.com/folke/tokyonight.nvim): Tokyo Night (Apache-2.0)
- [rose-pine/alacritty](https://github.com/rose-pine/alacritty): Rosé Pine (MIT)
- [rebelot/kanagawa.nvim](https://github.com/rebelot/kanagawa.nvim): Kanagawa (MIT)
- [nordtheme/alacritty](https://github.com/nordtheme/alacritty): Nord (MIT)
- [ryanoasis/nerd-fonts](https://github.com/ryanoasis/nerd-fonts): the fonts `chfont` downloads
