# Powerlevel10k instant prompt. Keep near the top.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# ---------------------------------------------------------------- oh-my-zsh
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
ZSH_CUSTOM="${ZSH_CUSTOM:-$ZSH/custom}"
ZSH_THEME="powerlevel10k/powerlevel10k"
DISABLE_MAGIC_FUNCTIONS="true"
ENABLE_CORRECTION="false"
COMPLETION_WAITING_DOTS="true"

plugins=(git fzf extract zsh-autosuggestions zsh-history-substring-search zsh-syntax-highlighting)

# fzf plugin: find fzf shell scripts on Arch (/usr/share/fzf) or Debian (/usr/share/doc/fzf/examples)
for _d in /usr/share/fzf /usr/share/doc/fzf/examples; do
  [[ -d $_d ]] && export FZF_BASE=$_d && break
done
unset _d

source "$ZSH/oh-my-zsh.sh"

# ---------------------------------------------------------------- history
HISTCONTROL=ignoreboth
HISTORY_IGNORE="(\&|[bf]g|c|clear|history|exit|q|pwd|* --help)"
setopt HIST_IGNORE_SPACE HIST_IGNORE_DUPS SHARE_HISTORY
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down

# Colored man pages
export LESS_TERMCAP_md="$(tput bold 2>/dev/null; tput setaf 2 2>/dev/null)"
export LESS_TERMCAP_me="$(tput sgr0 2>/dev/null)"

# ---------------------------------------------------------------- PATH / env
export LANG=en_US.UTF-8
export PATH="$HOME/.local/bin:$PATH"

# Helix: Arch ships the binary as `helix`, upstream/Debian as `hx`
if command -v hx >/dev/null; then
  export EDITOR=hx
elif command -v helix >/dev/null; then
  alias hx="helix"
  export EDITOR=helix
fi
hxd() { kitty --detach --app-id kitty-helix "$EDITOR" "$@"; }

# nvm + auto-switch on .nvmrc
export NVM_DIR="$HOME/.nvm"
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
  source "$NVM_DIR/nvm.sh"
  autoload -U add-zsh-hook
  load-nvmrc() {
    local node_version="$(nvm version)"
    local nvmrc_path="$(nvm_find_nvmrc)"
    if [[ -n "$nvmrc_path" ]]; then
      local nvmrc_node_version=$(nvm version "$(cat "${nvmrc_path}")")
      if [[ "$nvmrc_node_version" = "N/A" ]]; then
        nvm install
      elif [[ "$nvmrc_node_version" != "$node_version" ]]; then
        nvm use
      fi
    elif [[ "$node_version" != "$(nvm version default)" ]]; then
      echo "Reverting to default Node version"
      nvm use default
    fi
  }
  add-zsh-hook chpwd load-nvmrc
  load-nvmrc
fi

# bun
export BUN_INSTALL="$HOME/.bun"
[[ -d "$BUN_INSTALL/bin" ]] && export PATH="$BUN_INSTALL/bin:$PATH"
[[ -s "$BUN_INSTALL/_bun" ]] && source "$BUN_INSTALL/_bun"

# Android SDK
if [[ -d "$HOME/Android/Sdk" ]]; then
  export ANDROID_HOME="$HOME/Android/Sdk"
  export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"
fi

# Temporal CLI
[[ -d "$HOME/.temporalio/bin" ]] && export PATH="$PATH:$HOME/.temporalio/bin"

# ---------------------------------------------------------------- aliases
alias c="clear"
alias please="sudo"
alias make="make -j$(nproc)"
alias jctl="journalctl -p 3 -xb"
alias tb="nc termbin.com 9999"
command -v eza  >/dev/null && alias ls="eza --icons --group-directories-first"
command -v batcat >/dev/null && ! command -v bat >/dev/null && alias bat="batcat"
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"

# yazi: cd into the dir you quit in
y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  command yazi "$@" --cwd-file="$tmp"
  IFS= read -r -d '' cwd < "$tmp"
  [[ "$cwd" != "$PWD" && -d "$cwd" ]] && builtin cd -- "$cwd"
  rm -f -- "$tmp"
}

# ---------------------------------------------------------------- local
# Machine-specific settings and SECRETS go in ~/.zshrc.local (never committed).
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local

# Prompt config. Run `p10k configure` to regenerate.
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh
