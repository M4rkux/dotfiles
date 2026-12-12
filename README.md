# dotfiles

My setup: **zsh** + oh-my-zsh + powerlevel10k and **helix**, plus desktop configs for the **Umbriel** compositor and the **Noctalia** shell.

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
- `--no-desktop`: skip the Umbriel and Noctalia configs (by default they are copied; the packages themselves are not installed)

## What it does

1. Installs packages: `zsh git curl fzf bat eza zoxide helix yazi` (missing ones are skipped; Helix falls back to the upstream release).
2. Installs oh-my-zsh, powerlevel10k, zsh-autosuggestions, zsh-syntax-highlighting and zsh-history-substring-search into `~/.oh-my-zsh`.
3. Installs the MesloLGS Nerd Font.
4. Symlinks the zsh and helix configs from this repo and copies the Umbriel and Noctalia configs (unless `--no-desktop`). Existing files are moved to `~/.dotfiles-backup/<timestamp>/`.
5. Sets zsh as the default shell.

## Secrets and machine-specific settings

Put them in `~/.zshrc.local`. It is sourced by `.zshrc` and never committed.

## Layout

```
zsh/.zshrc                 -> ~/.zshrc
zsh/.p10k.zsh              -> ~/.p10k.zsh
helix/config.toml          -> ~/.config/helix/config.toml
helix/languages.toml       -> ~/.config/helix/languages.toml
umbriel/config.toml        -> ~/.config/umbriel/config.toml   (copied)
noctalia/config.toml       -> ~/.config/noctalia/config.toml  (copied)
```

The zsh and helix files are symlinks: edit them anywhere and commit from `~/dotfiles`.

The desktop configs are copies, because each machine adds its own settings to them. Copy changes back by hand and leave out machine-specific parts.

## Desktop: per-machine settings

The repo copies leave these out. Add them on each machine:

- **Umbriel**: `[output.<name>]` modes, scale and position (names from `umbriel outputs`), and any `default_output` window rules.
- **Noctalia**: `shell.avatar_path`, `[wallpaper.default] path`, `notification.monitors` and `location.address`. Location auto-detect is on by default. Changes you make in the settings UI are saved to `~/.local/state/noctalia/settings.toml`, not to this file.
