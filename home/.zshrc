have() { (( $+commands[$1] )) }
src()  { [[ -r $1 ]] && source "$1" }

brew=${HOMEBREW_PREFIX:-/opt/homebrew}

typeset -U path fpath
path=($brew/{bin,sbin} ~/.local/bin $path)

export EDITOR=hx
export VISUAL=hx
export HOMEBREW_NO_ANALYTICS=1
export RIPGREP_CONFIG_PATH=~/.config/ripgrep/config
export BAT_THEME="Catppuccin Mocha"

# Kubernetes: every kubeconfig that exists is merged into one view, so kubectl,
# sofka and helm all follow the context picked with kubectx. ~/.kube/config comes
# first because that is where the current context gets written.
kubeconfigs=(
  ~/.kube/config
  ~/kubeconfigs/*-kubeconfig(N)
)
export KUBECONFIG=${(j.:.)kubeconfigs}
unset kubeconfigs

# vi keys on the command line, in every shell (set before plugins bind keys)
bindkey -v

export ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE="20"
export ZSH_AUTOSUGGEST_USE_ASYNC=1

HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY EXTENDED_HISTORY HIST_IGNORE_ALL_DUPS \
       HIST_IGNORE_SPACE HIST_REDUCE_BLANKS HIST_VERIFY

fpath+=($brew/share/zsh/site-functions)
autoload -U promptinit
promptinit
prompt pure 2>/dev/null || PROMPT='%~ %# '

autoload -Uz bashcompinit; bashcompinit
autoload -Uz compinit
() {
  setopt local_options extended_glob
  if [[ -n ~/.zcompdump(#qNmh-24) ]]; then
    compinit -C
  else
    compinit
    touch ~/.zcompdump
  fi
}

src ~/.config/zsh/aliases.zsh
src ~/.config/zsh/functions.zsh
src ~/.config/zsh/fzf.zsh

# fzf-tab must load after compinit and before autosuggestions
src "$brew/opt/fzf-tab/share/fzf-tab/fzf-tab.zsh"
src "$brew/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
have fzf        && source <(fzf --zsh)
have direnv     && eval "$(direnv hook zsh)"
have mise       && eval "$(mise activate zsh)"
have zoxide     && eval "$(zoxide init zsh)"
have zsh-patina && eval "$(zsh-patina activate)"

# Put the bar cursor back at every prompt
_cursor_bar() { print -n '\e[6 q' }
precmd_functions+=(_cursor_bar)

# Redraw the tmux status bar at every prompt
if [[ -n $TMUX ]]; then
  _tmux_refresh() { tmux refresh-client -S &! }
  precmd_functions+=(_tmux_refresh)
fi

# machine-specific settings that do not belong in the repo
src ~/.zshrc.local

unset brew
