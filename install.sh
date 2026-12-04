#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"

if [[ $(uname) == 'Darwin' ]]; then
  if ! command -v brew >/dev/null 2>&1; then
    echo 'Installing Homebrew...'
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    [ -d "/opt/homebrew" ] && HOMEBREW_PREFIX="/opt/homebrew" || HOMEBREW_PREFIX="/usr/local"
    eval "$("$HOMEBREW_PREFIX/bin/brew" shellenv)"
  fi

  echo 'Installing packages...'
  brew update
  brew bundle --file "$DOTFILES/Brewfile"

  ZSH_PATH="$(brew --prefix)/bin/zsh"
  if ! grep -Fxq "$ZSH_PATH" /etc/shells; then
    echo "$ZSH_PATH" | sudo tee -a /etc/shells >/dev/null
  fi
  [[ "$SHELL" == "$ZSH_PATH" ]] || chsh -s "$ZSH_PATH" "$USER"

  if ! /usr/bin/pgrep -q oahd; then
    echo "Installing Rosetta..."
    softwareupdate --install-rosetta --agree-to-license
  fi
fi

# Install zsh plugins
[ -d ~/.zsh/zsh-autosuggestions ] || \
  git clone https://github.com/zsh-users/zsh-autosuggestions ~/.zsh/zsh-autosuggestions

# Vim plug
[ -f ~/.vim/autoload/plug.vim ] || \
  curl -fLo ~/.vim/autoload/plug.vim --create-dirs \
    https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim

# Link dotfiles. home/ mirrors $HOME: every file in it is symlinked to the
# same relative path under $HOME. To add a config, put it in home/ and re-run.

# Remove dangling links into this repo left behind by moved or deleted files
find "$HOME" "$HOME/.ssh" -maxdepth 1 -type l -lname "$DOTFILES/*" ! -exec test -e {} \; -delete
find "$HOME/.config" -maxdepth 2 -type l -lname "$DOTFILES/*" ! -exec test -e {} \; -delete 2>/dev/null || true

(
  cd "$DOTFILES/home"
  find . -type f ! -name .DS_Store | while read -r f; do
    f="${f#./}"
    mkdir -p "$HOME/$(dirname "$f")"
    # A real file in the way is kept as <name>.bak, never overwritten
    if [[ -e "$HOME/$f" && ! -L "$HOME/$f" ]]; then
      mv "$HOME/$f" "$HOME/$f.bak"
      echo "Backed up existing ~/$f to ~/$f.bak"
    fi
    ln -sfn "$DOTFILES/home/$f" "$HOME/$f"
  done
)

# Install the global tool versions from ~/.config/mise/config.toml
command -v mise >/dev/null 2>&1 && mise install

# kubectx writes the current context to the first kubeconfig in $KUBECONFIG
# that exists. Make sure that is ~/.kube/config, not a generated cluster file.
mkdir -p ~/.kube
[ -s ~/.kube/config ] || (umask 077 && printf 'apiVersion: v1\nkind: Config\n' > ~/.kube/config)

# Install k9s theme
K9S_SKINS="${XDG_CONFIG_HOME:-$HOME/.config}/k9s/skins"
if [ ! -d "$K9S_SKINS" ] || [ -z "$(ls -A "$K9S_SKINS" 2>/dev/null)" ]; then
  mkdir -p "$K9S_SKINS"
  curl -fsSL https://github.com/catppuccin/k9s/archive/main.tar.gz \
    | tar xz -C "$K9S_SKINS" --strip-components=2 k9s-main/dist
fi

# TPM
[ -d ~/.tmux/plugins/tpm ] || \
  git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm

# Install vim plugins (requires the symlinked .vimrc above)
vim +PlugInstall +qall

# Install tmux plugins
~/.tmux/plugins/tpm/bin/install_plugins

echo "Done. For macOS defaults and Touch ID for sudo, run ./macos.sh"
