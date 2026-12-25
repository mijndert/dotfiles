# fzf: same Catppuccin Mocha colours as the tmux session picker (prefix + K)
export FZF_DEFAULT_OPTS="\
--height=60% --layout=reverse --border=rounded --info=inline-right \
--color=bg:-1,bg+:-1,gutter:#1e1e2e,fg:#cdd6f4,fg+:#fab387,hl:#89b4fa,hl+:#89b4fa \
--color=pointer:#fab387,marker:#a6e3a1,prompt:#89b4fa,query:#cdd6f4,header:#6c7086,info:#6c7086 \
--color=separator:#45475a,scrollbar:#45475a,border:#45475a,preview-border:#45475a \
--bind=ctrl-/:toggle-preview"

# fd finds the candidates: hidden files included, .gitignore respected
if have fd; then
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
  export FZF_CTRL_T_COMMAND='fd --hidden --follow --exclude .git'
  export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
  _fzf_compgen_path() { fd --hidden --follow --exclude .git . "$1" }
  _fzf_compgen_dir()  { fd --type d --hidden --follow --exclude .git . "$1" }
fi

# Preview a file with bat, a directory with tree
_fzf_preview='if [[ -d {} ]]; then tree -C -L 2 {} | head -200; else bat --color=always --style=numbers --line-range=:500 {}; fi'
export FZF_CTRL_T_OPTS="--preview '$_fzf_preview'"
export FZF_ALT_C_OPTS="--preview 'tree -C -L 2 {} | head -200'"
unset _fzf_preview

# fzf-tab: completion menu in fzf, with the options above and previews for paths
zstyle ':completion:*' menu no
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':fzf-tab:*' use-fzf-default-opts yes
zstyle ':fzf-tab:*' switch-group '<' '>'
zstyle ':fzf-tab:complete:(cd|z|ls|tree|bat|hx|vim|code|less|cp|mv|rm|open):*' fzf-preview \
  'if [[ -d $realpath ]]; then tree -C -L 2 $realpath | head -200; elif [[ -f $realpath ]]; then bat --color=always --style=numbers --line-range=:500 $realpath; fi'
