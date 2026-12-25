kubectl () {
    command kubectl "$@"
    if [[ -z $KUBECTL_COMPLETE ]]
    then
        source <(command kubectl completion zsh)
        KUBECTL_COMPLETE=1
    fi
}

# sofka pinned to one cluster, so several can run side by side: ks production
ks() {
  sofka --context "eks-cluster-$1" -A
}

# Work: log in to an EKS cluster, e.g. eks-auth production
eks-auth() {
  local env="$1"
  local role="${2:-aws_administrators}"

  task -d "$HOME/dev/work/kubernetes-auth" "eks-$env" role="$role"
}

# ripgrep through delta: syntax highlighting, clickable file:line, n/N to jump
rgd() {
    rg --json "$@" | delta
}

### AWS SSO ###

if (( $+commands[aws-sso] )); then

__aws_sso_profile_complete() {
     local _args=${AWS_SSO_HELPER_ARGS:- -L error}
    _multi_parts : "($(aws-sso ${=_args} list --csv Profile))"
}

aws-sso-profile() {
    local _args=${AWS_SSO_HELPER_ARGS:- -L error}
    if [ -n "$AWS_PROFILE" ]; then
        echo "Unable to assume a role while AWS_PROFILE is set"
        return 1
    fi

    if [ -z "$1" ]; then
        echo "Usage: aws-sso-profile <profile>"
        return 1
    fi

    eval $(aws-sso ${=_args} eval -p "$1")
    if [ "$AWS_SSO_PROFILE" != "$1" ]; then
        return 1
    fi
}

aws-sso-clear() {
    local _args=${AWS_SSO_HELPER_ARGS:- -L error}
    if [ -z "$AWS_SSO_PROFILE" ]; then
        echo "AWS_SSO_PROFILE is not set"
        return 1
    fi
    eval $(aws-sso ${=_args} eval -c)
}

compdef __aws_sso_profile_complete aws-sso-profile
complete -C "$commands[aws-sso]" aws-sso

fi
