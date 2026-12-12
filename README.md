# dotfiles

My terminal setup: **zsh** + oh-my-zsh + powerlevel10k, **kitty** (Catppuccin Mocha), **alacritty** (Nord), **helix** ([helix-config](https://github.com/M4rkux/helix-config)).

Tested on Arch/CachyOS; the installer also supports Debian/Ubuntu-based distros (PikaOS, Pop!_OS, ...) and Fedora.

## Install

```sh
git clone https://github.com/M4rkux/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

Options:

- `--skip-packages`: don't install system packages, only set up zsh, fonts and configs
- `--no-chsh`: don't change the default shell

## What it does

1. Installs packages: `zsh git curl fzf bat eza zoxide kitty alacritty helix yazi` (missing ones are skipped; Helix falls back to the upstream release).
2. Installs oh-my-zsh, powerlevel10k, zsh-autosuggestions, zsh-syntax-highlighting and zsh-history-substring-search into `~/.oh-my-zsh`.
3. Installs the MesloLGS Nerd Font.
4. Symlinks the configs from this repo. Existing files are moved to `~/.dotfiles-backup/<timestamp>/`.
5. Clones the helix config into `~/.config/helix`.
6. Sets zsh as the default shell.

## Secrets and machine-specific settings

Put them in `~/.zshrc.local`. It is sourced by `.zshrc` and never committed.

## Layout

```
zsh/.zshrc                 -> ~/.zshrc
zsh/.p10k.zsh              -> ~/.p10k.zsh
kitty/kitty.conf           -> ~/.config/kitty/kitty.conf
kitty/current-theme.conf   -> ~/.config/kitty/current-theme.conf
alacritty/alacritty.toml   -> ~/.config/alacritty/alacritty.toml
```

Since the files are symlinks, edit them anywhere and commit from `~/dotfiles`.
