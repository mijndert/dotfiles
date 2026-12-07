# Loaded only when ~/.work exists (see .zshrc).

eks-auth() {
  local env="$1"
  local role="${2:-aws_administrators}"

  task -d "$HOME/dev/work/kubernetes-auth" "eks-$env" role="$role"
}

# k9s pinned to one cluster, so several can run side by side: k9c production
k9c() {
  k9s --context "eks-cluster-$1" -A
}
