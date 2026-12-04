alias ..="cd .."
alias ...="cd ../.."
alias g="git"
alias h="history"
alias v="vim"
alias aws="noglob aws"
alias l="ls -lFG"
alias la="ls -laFG"
alias grep='grep --color=auto '
alias hosts='sudo vim /etc/hosts'
alias cp='cp -i'
alias mv='mv -i'
alias pullall='find . -type d -depth 1 -exec git --git-dir={}/.git --work-tree=$PWD/{} pull \;'
alias tf="tofu"
alias ap="ansible-playbook"
alias o="open"
alias t="tmux new -A -s main"
alias cat="bat -p --paging=never"
alias k="kubectl"
alias watch='watch '
alias tree="tree -C"
alias awsaccount="aws sts get-caller-identity --output text --query 'UserId' | cut -f 2 -d ':'"
alias cleanup="find . -name '*.DS_Store' -type f -ls -delete"
alias afk="open -a /System/Library/CoreServices/ScreenSaverEngine.app"
alias gcob="git branch --format='%(refname:short)' | fzf | xargs git switch"
alias k8stoot='k9s --kubeconfig ~/dev/personal/toot/platform/platform/configs/output/kubeconfig-test-metal.yaml -A'
alias preview='fzf --preview "bat --color=always --style=numbers --line-range=:500 {}"'
alias brewup='brew update && brew upgrade && cd ~/dev/personal/dotfiles && brew bundle && mise upgrade && brew autoremove && brew cleanup'
alias deletelocalsnapshots='for d in $(tmutil listlocalsnapshotdates | grep "-"); do sudo tmutil deletelocalsnapshots $d; done'
