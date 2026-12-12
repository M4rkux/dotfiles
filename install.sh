#!/usr/bin/env bash
# Terminal setup: zsh + oh-my-zsh + powerlevel10k, helix.
# Optional desktop setup: Umbriel compositor + Noctalia shell configs (--desktop).
# Works on Debian/Ubuntu-based (PikaOS, Pop!_OS...), Arch-based and Fedora.
#
# Usage: ./install.sh [--skip-packages] [--no-chsh] [--desktop]
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
ZSH_DIR="$HOME/.oh-my-zsh"
ZSH_CUSTOM="$ZSH_DIR/custom"
HELIX_CONFIG_REPO="https://github.com/M4rkux/helix-config.git"

SKIP_PACKAGES=0
DO_CHSH=1
DO_DESKTOP=0
for arg in "$@"; do
  case "$arg" in
    --skip-packages) SKIP_PACKAGES=1 ;;
    --no-chsh) DO_CHSH=0 ;;
    --desktop) DO_DESKTOP=1 ;;
    -h|--help) sed -n '2,7p' "$0"; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }

# ------------------------------------------------------------------ packages
PKGS_COMMON=(zsh git curl unzip fontconfig fzf bat zoxide)

install_pkgs() {
  if have apt-get; then
    info "Debian/Ubuntu-based system (apt)"
    sudo apt-get update
    # One by one so a missing package doesn't abort the rest
    for p in "${PKGS_COMMON[@]}" xz-utils eza helix yazi; do
      sudo apt-get install -y "$p" || warn "apt: '$p' not available, skipping"
    done
  elif have pacman; then
    info "Arch-based system (pacman)"
    sudo pacman -S --needed --noconfirm "${PKGS_COMMON[@]}" xz eza helix yazi
  elif have dnf; then
    info "Fedora-based system (dnf)"
    for p in "${PKGS_COMMON[@]}" xz eza helix yazi; do
      sudo dnf install -y "$p" || warn "dnf: '$p' not available, skipping"
    done
  else
    warn "Unknown package manager. Install manually: ${PKGS_COMMON[*]} eza helix"
  fi
}

# Fallback: upstream Helix release when the distro has no package
install_helix_upstream() {
  have hx || have helix && return 0
  [[ "$(uname -m)" == "x86_64" ]] || { warn "No helix package; install it manually"; return 0; }
  info "Installing Helix from GitHub releases"
  local url tmp
  url=$(curl -fsSL https://api.github.com/repos/helix-editor/helix/releases/latest \
        | grep -o '"browser_download_url": *"[^"]*x86_64-linux\.tar\.xz"' | cut -d'"' -f4)
  [[ -n "$url" ]] || { warn "Could not find Helix release"; return 0; }
  tmp=$(mktemp -d)
  if ! curl -fsSL "$url" | tar -xJ -C "$tmp"; then
    warn "Helix download failed; install it manually"; rm -rf "$tmp"; return 0
  fi
  rm -rf "$HOME/.local/share/helix-bin"
  mkdir -p "$HOME/.local/share" "$HOME/.local/bin"
  mv "$tmp"/helix-* "$HOME/.local/share/helix-bin"
  ln -sf "$HOME/.local/share/helix-bin/hx" "$HOME/.local/bin/hx"
  rm -rf "$tmp"
}

# ------------------------------------------------------------------ zsh
install_ohmyzsh() {
  if [[ ! -d "$ZSH_DIR" ]]; then
    info "Installing oh-my-zsh"
    git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$ZSH_DIR"
  fi
  clone() { [[ -d "$2" ]] || git clone --depth=1 "$1" "$2"; }
  info "Installing powerlevel10k and zsh plugins"
  clone https://github.com/romkatv/powerlevel10k.git                 "$ZSH_CUSTOM/themes/powerlevel10k"
  clone https://github.com/zsh-users/zsh-autosuggestions.git         "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
  clone https://github.com/zsh-users/zsh-syntax-highlighting.git     "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
  clone https://github.com/zsh-users/zsh-history-substring-search.git "$ZSH_CUSTOM/plugins/zsh-history-substring-search"
}

# ------------------------------------------------------------------ fonts
install_fonts() {
  local dir="$HOME/.local/share/fonts/MesloLGS-NF"
  fc-list 2>/dev/null | grep -qi "MesloLGS NF" && return 0
  info "Installing MesloLGS Nerd Font (for powerlevel10k icons)"
  mkdir -p "$dir"
  local base="https://github.com/romkatv/powerlevel10k-media/raw/master"
  for f in "MesloLGS NF Regular.ttf" "MesloLGS NF Bold.ttf" "MesloLGS NF Italic.ttf" "MesloLGS NF Bold Italic.ttf"; do
    curl -fsSL -o "$dir/$f" "$base/${f// /%20}"
  done
  fc-cache -f "$dir" >/dev/null
}

# ------------------------------------------------------------------ links
link() { # link <repo-file> <target>
  local src="$DOTFILES/$1" dst="$2"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then return 0; fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    mkdir -p "$BACKUP"
    mv "$dst" "$BACKUP/"
    warn "Backed up $dst -> $BACKUP/"
  fi
  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  info "Linked $dst"
}

link_configs() {
  link zsh/.zshrc                  "$HOME/.zshrc"
  link zsh/.p10k.zsh               "$HOME/.p10k.zsh"

  if [[ ! -f "$HOME/.zshrc.local" ]]; then
    cp "$DOTFILES/zsh/zshrc.local.example" "$HOME/.zshrc.local"
    info "Created ~/.zshrc.local (put secrets and machine-specific stuff there)"
  fi
}

# Desktop configs are copied, not linked: each machine adds its own outputs,
# wallpapers and avatar, and those must not end up in this repo.
copy_config() { # copy_config <repo-file> <target>
  local src="$DOTFILES/$1" dst="$2"
  if [[ -e "$dst" ]] && cmp -s "$src" "$dst"; then return 0; fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    mkdir -p "$BACKUP"
    mv "$dst" "$BACKUP/"
    warn "Backed up $dst -> $BACKUP/"
  fi
  mkdir -p "$(dirname "$dst")"
  cp "$src" "$dst"
  info "Copied $dst"
}

copy_desktop_configs() {
  [[ "$DO_DESKTOP" == 1 ]] || return 0
  copy_config umbriel/config.toml  "$HOME/.config/umbriel/config.toml"
  copy_config noctalia/config.toml "$HOME/.config/noctalia/config.toml"
  have umbriel || warn "umbriel not installed; config copied anyway"
  have noctalia || warn "noctalia not installed; config copied anyway"
}

install_helix_config() {
  local dir="$HOME/.config/helix"
  if [[ -d "$dir/.git" ]]; then
    info "Updating helix config"
    git -C "$dir" pull --ff-only || warn "Could not update $dir"
    return 0
  fi
  if [[ -e "$dir" ]]; then
    mkdir -p "$BACKUP"; mv "$dir" "$BACKUP/"; warn "Backed up $dir -> $BACKUP/"
  fi
  info "Cloning helix config"
  git clone "$HELIX_CONFIG_REPO" "$dir"
}

set_shell() {
  [[ "$DO_CHSH" == 1 ]] || return 0
  local zsh_path; zsh_path="$(command -v zsh || true)"
  [[ -n "$zsh_path" ]] || { warn "zsh not installed"; return 0; }
  if [[ "$(getent passwd "$USER" | cut -d: -f7)" != "$zsh_path" ]]; then
    info "Changing default shell to zsh"
    chsh -s "$zsh_path" || warn "chsh failed; run: chsh -s $zsh_path"
  fi
}

# ------------------------------------------------------------------ main
[[ "$SKIP_PACKAGES" == 1 ]] || install_pkgs
[[ "$SKIP_PACKAGES" == 1 ]] || install_helix_upstream
install_ohmyzsh
install_fonts
link_configs
copy_desktop_configs
install_helix_config
set_shell

info "Done. Open a new terminal (or run: exec zsh)."
if [[ -d "$BACKUP" ]]; then info "Old files saved in $BACKUP"; fi
