#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

# Works as a regular user with sudo and inside root Docker containers.
if (( EUID == 0 )); then
  SUDO=()
else
  SUDO=(sudo)
fi

# Optional Neovim PPA. Disable with USE_NEOVIM_PPA=0 in containers/releases
# where the PPA is unavailable.
if [[ "${USE_NEOVIM_PPA:-1}" == 1 ]]; then
  "${SUDO[@]}" apt-get update
  "${SUDO[@]}" apt-get install -y software-properties-common
  "${SUDO[@]}" add-apt-repository -y ppa:neovim-ppa/unstable
fi

# Install apt packages
"${SUDO[@]}" apt-get update
mapfile -t apt_packages < <(
  sed 's/#.*//' "$DEVSETUP/apt-packages.txt" | awk 'NF'
)
((${#apt_packages[@]} == 0)) ||
  "${SUDO[@]}" apt-get install -y "${apt_packages[@]}"

mkdir -p "$HOME/.local/bin"

# Install npm tools without sudo.
mapfile -t npm_packages < <(
  sed 's/#.*//' "$DEVSETUP/npm-packages.txt" | awk 'NF'
)
((${#npm_packages[@]} == 0)) ||
  npm install --global --prefix "$HOME/.local" "${npm_packages[@]}"

# Ubuntu installs fd as "fdfind".
if command -v fdfind >/dev/null; then
  ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
fi

# Oh My Zsh (cloned directly so it doesn't overwrite .zshrc)
[[ -d "$HOME/.oh-my-zsh" ]] ||
  git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"

# dotfiles
link my.zshrc     "$HOME/.zshrc"
link tmux.conf    "$HOME/.tmux.conf"
link ghostty      "$HOME/.config/ghostty"
link nvim         "$HOME/.config/nvim"
link my.gitconfig "$HOME/.gitconfig"
