# Loaded only when ~/.work exists (see .zshrc).

eks-auth() {
  local env="$1"
  local role="${2:-aws_administrators}"

  task -d "$HOME/dev/work/kubernetes-auth" "eks-$env" role="$role"
}
