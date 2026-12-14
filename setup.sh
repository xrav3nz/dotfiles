#!/usr/bin/env bash
set -euo pipefail

DOT_PATH="$(cd "$(dirname "$0")" >/dev/null && pwd -P)"
export PATH="$HOME/.local/bin:$PATH"
backup_dir=

# Keep one backup directory per run, preserving paths relative to HOME.
backup_dotfile() {
  if [[ -z "$backup_dir" ]]; then
    local timestamp
    timestamp="$(date +%Y-%m-%d_%H-%M-%S)"
    mkdir -p -m 700 "$DOT_PATH/.backups"
    backup_dir="$(mktemp -d "$DOT_PATH/.backups/$timestamp.XXXXXX")"
    echo "Backing up existing dotfiles in $backup_dir"
  fi
  mkdir -p "$(dirname "$backup_dir/$1")"
  mv "$HOME/$1" "$backup_dir/$1"
}

link_dotfile() {
  local source="$DOT_PATH/$1" target="$HOME/$2" backup=""
  [[ "$target" -ef "$source" ]] && return 0

  if [[ ! -e "$source" ]]; then
    echo "Missing dotfile: $source" >&2
    return 1
  fi

  mkdir -p "$(dirname "$target")"
  if [[ -e "$target" || -L "$target" ]]; then
    backup_dotfile "$2"
    backup="$backup_dir/$2"
  fi

  if ! ln -s "$source" "$target"; then
    if [[ -n "$backup" && ! -e "$target" && ! -L "$target" ]]; then
      mv "$backup" "$target"
    fi
    return 1
  fi
}

# System packages
if command -v apt-get >/dev/null; then
  sudo apt-get update
  sudo apt-get install -y \
    zsh tmux git curl unzip build-essential \
    autoconf libssl-dev libyaml-dev libreadline-dev zlib1g-dev libffi-dev libgmp-dev \
    universal-ctags xclip
fi

if [[ "$(basename "${SHELL:-}")" != "zsh" ]] && command -v zsh >/dev/null; then
  chsh -s "$(command -v zsh)"
fi

# Dotfile links
link_dotfile zsh/zshrc .zshrc
link_dotfile tmux/tmux.conf .tmux.conf
link_dotfile vim .vim
link_dotfile git .config/git
link_dotfile nvim .config/nvim
link_dotfile kitty .config/kitty
link_dotfile rex/init.lua .config/rex/init.lua
link_dotfile mise/config.toml .config/mise/config.toml

if [[ "$OSTYPE" == darwin* ]]; then
  link_dotfile aerospace .config/aerospace
  link_dotfile borders .config/borders
fi

# Tools
if ! command -v mise >/dev/null; then
  curl https://mise.run | sh
fi
mise install

tpm_dir="$HOME/.tmux/plugins/tpm"
if [[ ! -e "$tpm_dir" && ! -L "$tpm_dir" ]]; then
  git clone https://github.com/tmux-plugins/tpm "$tpm_dir"
fi
if [[ -x "$tpm_dir/bin/install_plugins" ]]; then
  "$tpm_dir/bin/install_plugins" || echo "tpm: run prefix + I inside tmux to install plugins"
else
  echo "Check $tpm_dir. The existing TPM installation has no executable bin/install_plugins." >&2
fi

# Follow-up
if [ ! -f "${DOT_PATH}/git/config.local" ]; then
  echo "NOTE: create ${DOT_PATH}/git/config.local for machine-specific git config"
fi

echo "Open a new zsh shell and restart any running Vim or Neovim instances."
echo "In an existing tmux session, press prefix + r. Reload Kitty if it's running."
if [[ "$OSTYPE" == darwin* ]]; then
  echo "If running, reload AeroSpace and restart Borders."
fi

# Check the file we linked even if the shell sets REX_CONFIG.
if command -v rex >/dev/null; then
  rex config check "$HOME/.config/rex/init.lua"
  rex config reload --autostart=false || echo "Rex reload pending. Run 'rex config reload' in Rex." >&2
else
  echo "Rex CLI not found. Run 'rex config check ~/.config/rex/init.lua && rex config reload' in Rex."
fi
