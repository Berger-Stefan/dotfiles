# Dotfiles

Personal Linux desktop dotfiles for Sway, i3, Waybar, kitty, rofi, GTK/XFCE
theming, shell setup, helper scripts, and Neovim.

## Layout

The repository mirrors paths under `$HOME`, so a file like
`.config/sway/config` is installed as `~/.config/sway/config`.

Included:

- `.config/nvim`
- `.tmux.conf` (prefix `Ctrl-Space`, classic Monokai)
- `.config/sway`
- `.config/i3`
- `.config/waybar`
- `.config/kitty`
- `.config/rofi`
- `.config/gtk-3.0` and `.config/gtk-4.0`
- selected `.config/xfce4` terminal/theme settings
- `.zshrc`, `.bashrc`, `.profile`, `.gitconfig`
- `.local/bin/sway-nvidia` and `.local/bin/hyprland-nvidia`

## Install

Required font packages on Arch/EndeavourOS:

```sh
sudo pacman -S --needed ttf-jetbrains-mono-nerd ttf-nerd-fonts-symbols
```

Clone and run the installer:

```sh
git clone https://github.com/Berger-Stefan/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh --dry-run
./install.sh
```

The installer symlinks every tracked config file into `$HOME`. Existing files
are moved to `~/.dotfiles-backup-YYYYMMDD-HHMMSS` before linking.

## Notes

- Dated backup files from the workstation are intentionally not tracked.
- Neovim now lives under `.config/nvim` in this all-in-one layout.

## tmux

Install tmux and clone TPM once if it is missing:

```sh
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

SessionX uses `fzf`, `fzf-tmux` and `bat`. On macOS, run `brew install fzf bat`.

After linking the dotfiles, start tmux and press `Ctrl-Space` followed by
`Shift-I` to install the plugins. If tmux-fingers prompts for a binary,
choose **Download binary** on Apple Silicon or Linux x86-64.

With tmux 3.8, press `Ctrl-Space` to see the pink `PREFIX` label. After
300 ms the status bar expands to show pane, window, tool and session keys.
Use a shortcut immediately or while the hints are visible. Escape dismisses
the panel. Press `Ctrl-Space` twice to send the prefix to a nested tmux.

- `F` shows tmux-fingers hints. Type a letter to copy the highlighted match.
- `S` opens SessionX with session previews.
- `?` lists key bindings.

The hints use a root binding for `Ctrl-Space` and forward the next key to
tmux's prefix table. The built-in prefix option therefore reads `None`.
