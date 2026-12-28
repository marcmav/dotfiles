# dotfiles

My terminal setup: zsh with vim keys, Alacritty and tmux, plus Neovim tweaks and a Firefox theme.
It runs on [Omarchy](https://omarchy.org) (Arch Linux with Hyprland).

The real files live in this repo. Each program finds its config through a symlink, so there
is only ever one copy, and editing either path edits the same file.

- [Set up a new PC](#set-up-a-new-pc)
- [What is in here](#what-is-in-here)
- [Everyday use](#everyday-use)
- [zsh](#zsh)
- [Alacritty and the font](#alacritty-and-the-font)
- [tmux](#tmux)
- [Neovim](#neovim)
- [Firefox and LibreWolf](#firefox-and-librewolf)
- [Undo or go back to bash](#undo-or-go-back-to-bash)
- [Troubleshooting](#troubleshooting)

## Set up a new PC

Start from a working Omarchy install.

1. **Clone the repo.** The links point at this folder, so put it where it will stay.

   ```sh
   mkdir -p ~/Code/src/open_source
   cd ~/Code/src/open_source
   git clone https://github.com/marcmav/dotfiles.git
   cd dotfiles
   ```

2. **Install the packages** listed in `packages.txt` (Arch) and `packages-aur.txt` (AUR, through `yay`).

   ```sh
   ./install.sh --packages
   ```

3. **Link the configs.** Preview first if you like.

   ```sh
   ./install.sh --dry-run
   ./install.sh
   ```

4. **Make Alacritty your default terminal.** Omarchy opens foot otherwise, which has no vi mode for
   [copying text on screen](#copy-text-already-on-screen).

   ```sh
   omarchy default terminal alacritty
   ```

5. **Make zsh your login shell**, then log out and back in.

   ```sh
   chsh -s /usr/bin/zsh
   ```

6. **Finish the parts a script can't do:**
   - Turn on the Firefox theme: see [Firefox](#firefox-and-librewolf).
   - Add the Neovim language extras: see [Neovim](#neovim).

7. **Check the result.**

   ```sh
   ./install.sh --check
   ```

## What is in here

| In this repo | Linked from | What it is |
| --- | --- | --- |
| `zsh/zshrc` | `~/.zshrc` | Interactive shell: history, completion, prompt, plugins, keys |
| `zsh/zprofile` | `~/.zprofile` | Login shell: Omarchy's `PATH` |
| `alacritty/alacritty.toml` | `~/.config/alacritty/alacritty.toml` | Terminal |
| `tmux/tmux.conf` | `~/.config/tmux/tmux.conf` | Terminal multiplexer |
| `fontconfig/fonts.conf` | `~/.config/fontconfig/fonts.conf` | Default monospace font |
| `nvim/…` | `~/.config/nvim/…` | Only the Neovim files I changed |
| `firefox/chrome/` | `chrome` in each Firefox and LibreWolf profile | Browser theme |
| `install.sh` | | Creates the links, installs packages, checks the setup |
| `packages.txt`, `packages-aur.txt` | | Packages to install |

This repo is public, so secrets and settings for one PC go in `~/.zshrc.local`. That file is
optional and never committed. Create it if you need it.

**Not included:** git settings, Hyprland, the Omarchy bar, themes and the other terminals (kitty, foot,
ghostty). The prompt comes from Omarchy's own `~/.config/starship.toml`, which I haven't changed.

## Everyday use

**Change something:** edit the file as usual, for example `nvim ~/.zshrc`, then commit it here.

```sh
cd ~/Code/src/open_source/dotfiles
git diff
git commit -am "zsh: describe the change"
git push
```

**Get changes from another PC:** run `git pull`. Existing links pick them up straight away. Run
`./install.sh` again only if a file was added.

**Add another config:** move the file into the repo, add a `"path/in/repo|where/it/belongs"` line
to `links` in `install.sh`, and run `./install.sh`. Look for secrets before you commit.

**Switching branches changes your live setup**, because the links point into this folder. A
branch without `zsh/`, for example, leaves `~/.zshrc` pointing at nothing.

### install.sh

| Command | What it does |
| --- | --- |
| `./install.sh` | Creates the links. Safe to run again |
| `./install.sh --dry-run` | Shows what would happen and changes nothing |
| `./install.sh --check` | Lists broken links, missing packages and the wrong login shell |
| `./install.sh --packages` | Installs missing packages, using `sudo` |

It never deletes a file. Anything in the way moves to `~/.local/state/dotfiles/backups/<date>/`.

## zsh

### Vim modes

Each command line starts in insert mode, so you can type normally. The prompt shows `❯` in insert
mode and `❮` in normal and visual mode.

| Key | Mode | What it does |
| --- | --- | --- |
| `jj` or `Esc` | insert | Go to normal mode |
| `Esc` | visual | Go to normal mode |
| `i` `a` `I` `A` | normal | Go back to insert mode |
| `v` `V` `Ctrl-V` | normal | Select characters, lines or a block |
| `w` `b` `e` `0` `$` | normal, visual | Move |
| `d` `c` `y` `p` | normal, visual | Delete, change, copy, paste |
| `yy` or `Y` | normal | Copy the whole line |
| `ci"` `diw` and so on | normal | Change or delete inside quotes, a word and so on |
| `u` / `U` | normal | Undo / redo |
| `k` / `j` | normal | Go up or down into the text already on screen (see below) |
| `.` | normal | Repeat the last change |
| `vv` | normal | Open the command line in Neovim |
| `gp` / `gP` | normal | Paste from the system clipboard |

`y`, `yy` and `Y` copy to the system clipboard, and so do deletes and changes (`d`, `c`, `x`).
`p` pastes the system clipboard, so it also works for text copied from the screen or another program.

### Copy text already on screen

1. Press `jj`, then `k`. The cursor leaves the prompt and goes to the start of the line above it.
   `j` goes down instead.
2. Go to the line with `j` and `k`. `Ctrl-U` and `Ctrl-D` jump further. Counts like `5k` only work in tmux.
3. Press `v` to select characters or `V` for whole lines, then move to extend the selection.
4. Press `y`. The text goes to the system clipboard and you are back at the prompt, in normal mode.

To copy one line, skip step 3 and press `Y` on it. `y` needs a selection.

Press `i` to come back without copying. In a command of several lines, `j` and `k` first move inside it.

zsh can't reach text that is already printed, so `j` and `k` turn on the vi mode of the terminal itself:
Alacritty's, or tmux's copy mode inside tmux. In Alacritty they do that by pressing `F19`, `F20` or
`F21` for you with `wtype`. In other terminals, over ssh and in Neovim's terminal, `k` and `j` go through
the command history instead. `Up` and `Down` always do.

### Other keys

| Key | What it does |
| --- | --- |
| `Up` / `Down` | Search history for commands starting with what you typed |
| `Right` or `End` | Accept the grey suggestion |
| `Tab` / `Shift-Tab` | Complete, then move through the menu |
| `Ctrl-R` | Search history with fzf |
| `Ctrl-T` | Pick a file with fzf |
| `Alt-C` | Pick a folder with fzf and go there |
| `Ctrl-Left` / `Ctrl-Right` | Move by word |

### How zshrc is organised

The order matters in a few places, so keep it when you edit:

1. **Environment and PATH** from Omarchy, then `EDITOR=nvim`.
2. **History:** 32,768 entries in `~/.zsh_history`, shared between open terminals. A command that
   repeats the previous one, or starts with a space, isn't saved.
3. **Completion:** ignores upper and lower case.
4. **Prompt and tools:** starship, mise, zoxide and try.
5. **Plugins and keys:** vi mode first, because it overwrites key bindings, then fzf and the arrow
   keys, then suggestions, with syntax highlighting last.
6. **Omarchy's aliases and functions**, after the plugins so an alias like `cd` can't change how
   a plugin works.
7. **`~/.zshrc.local`**, last, so it can override anything.

### Plugins

| Package | What it adds |
| --- | --- |
| `zsh-vi-mode` | Normal, insert and visual modes |
| `zsh-autosuggestions` | Grey suggestions from history |
| `zsh-syntax-highlighting` | Colours commands as you type |
| `zsh-completions` | More `Tab` completions |

They come from pacman and the AUR, so they update with the system. There is no plugin manager.

### Aliases and functions from Omarchy

`zshrc` loads Omarchy's own files from `/usr/share/omarchy/default/bash/` instead of copying them,
so Omarchy updates still arrive. A few to know:

| Command | What it does |
| --- | --- |
| `ls` `lsa` `lt` | Lists with eza: normal, with hidden files, as a tree |
| `cd name` | Normal `cd`, or jumps to a folder you've visited before |
| `ff` / `eff` | Find a file / find it and open it in Neovim |
| `n` | Open Neovim, in the current folder if you give no file |
| `g` `gcm` `gcam` | `git`, commit with a message, commit everything with a message |
| `t` | Attach to tmux, or start it |
| `ga name` / `gd` | Create / remove a git worktree and its branch |

Run `alias` to see them all.

Those files are written for bash, and some parts don't work in zsh. `zshrc` has its own versions of
`format-drive`, `lsw`, the check that decides when `ssh` reconnects, window titles, herdr tab names
and `omarchy` completion. If Omarchy changes its versions, these don't follow.

## Alacritty and the font

- Iosevka Nerd Font Mono, size 9, with no window decorations.
- Colours come from the current Omarchy theme, so they change with it. Selected text swaps its colours
  instead, because some themes make it unreadable.
- It always opens zsh, whatever your login shell is, so zsh must be installed. To change that, edit
  `shell` and `SHELL` in `alacritty.toml`.

`omarchy font set "Font Name"` edits `alacritty.toml` and `fonts.conf` through the links. The change
shows up in `git diff` here, ready to commit.

## tmux

The prefix is `Ctrl-Space`, or `Ctrl-B`. Windows and panes count from 1, and new ones open in the
current folder.

| Without the prefix | What it does |
| --- | --- |
| `Alt-Enter` / `Alt-Shift-Enter` | New pane below / to the right |
| `Alt-Esc` | Close the pane |
| `Ctrl-Alt-Arrow` | Move between panes |
| `Ctrl-Alt-Shift-Arrow` | Resize the pane |
| `Alt-1` to `Alt-9` | Go to that window |
| `Alt-Left` / `Alt-Right` | Previous / next window |
| `Alt-Shift-Left` / `Alt-Shift-Right` | Move the window |
| `Alt-Up` / `Alt-Down` | Previous / next session |

| After the prefix | What it does |
| --- | --- |
| `c` `r` `k` | New, rename, close window |
| `C` `R` `K` | New, rename, close session |
| `h` `v` `x` | New pane below, new pane to the right, close pane |
| `[` | Copy mode: `v` or `V` selects, `y` copies, `Y` copies the line, `i` leaves |
| `q` | Reload the config |

tmux keeps the shell it started with. After switching to zsh, close every session so it starts again.

## Neovim

This is [LazyVim](https://www.lazyvim.org) as set up by Omarchy's `omarchy-nvim` package. Only the
files I changed are here, so that package has to be set up first.

| Key | What it does |
| --- | --- |
| `jj` | Leave insert mode, or terminal mode |
| `U` | Redo |
| `Ctrl-D` `Ctrl-U` `n` `N` | Same as usual, but keep the cursor centred |
| `Ctrl-Backspace` | Close the buffer |
| `Space t` | Open or close a terminal (`Space` is the leader key) |

- **Options:** relative line numbers, and no formatting on save.
- **File tree:** Neo-tree opens with every file. It needs the `editor.neo-tree` extra, which
  Omarchy turns on by default.
- **Formatting Lua:** `stylua.toml` uses 4 spaces and 120 columns.

LazyVim keeps its extras in a file it rewrites itself, so that file isn't here. On a new PC, open
`:LazyExtras` and turn on `lang.angular`, `lang.astro`, `lang.svelte`, `lang.tex` and
`lang.typescript`.

## Firefox and LibreWolf

`userChrome.css` hides the tab bar, the close button and the sidebar header, and squares off every
corner. With no tab bar, use the browser's vertical tabs in the sidebar.

`install.sh` links the theme into every profile that has been opened at least once. For each one:

1. Open `about:config`.
2. Set `toolkit.legacyUserProfileCustomizations.stylesheets` to `true`.
3. Restart the browser.

After creating a new profile, open it once and run `./install.sh` again.

## Undo or go back to bash

Remove the `shell` and `SHELL` lines from `alacritty/alacritty.toml`, change the login shell, then
log out and back in. Your bash files were never changed.

```sh
chsh -s /usr/bin/bash
```

To stop using one of these configs, delete its link and put your old file back from
`~/.local/state/dotfiles/backups/`.

```sh
rm ~/.zshrc
mv ~/.local/state/dotfiles/backups/<date>/.zshrc ~/.zshrc
```

## Troubleshooting

**A config stopped following the repo.** Some programs, including a few Omarchy updates, replace a
link with a normal file. `./install.sh --check` marks it `not-link` and prints a `diff` command.
Copy anything you want to keep into the repo, then run `./install.sh` to restore the link.

**`zshrc: … is not installed`.** Run `./install.sh --packages`.

**`y` on printed text copies nothing.** Select something with `v` or `V` first, or use `Y` for the whole
line.

**`k` in normal mode shows the previous command instead of moving up the screen.** That window isn't
Alacritty or tmux. `omarchy default terminal` prints which terminal opens by default.

**Something still opens bash.** Alacritty opens zsh by itself. Other terminals follow the login shell,
so log out and back in after `chsh`. Close every tmux session too.

**A zsh change broke something.** `zsh -n ~/.zshrc` finds syntax errors, and `zsh -f` starts a shell
without any config.

## License

[MIT](LICENSE)
