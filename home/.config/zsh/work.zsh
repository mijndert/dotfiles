# Loaded only when ~/.work exists (see .zshrc).

alias k8sprod='k9s --kubeconfig ~/kubeconfigs/eks-cluster-production-kubeconfig -A'
alias k8sstaging='k9s --kubeconfig ~/kubeconfigs/eks-cluster-staging-kubeconfig -A'
alias k8sqa='k9s --kubeconfig ~/kubeconfigs/eks-cluster-qa-kubeconfig -A'
alias k8sdev='k9s --kubeconfig ~/kubeconfigs/eks-cluster-dev-kubeconfig -A'

eks-auth() {
  local env="$1"
  local role="${2:-aws_administrators}"

  task -d "$HOME/dev/work/kubernetes-auth" "eks-$env" role="$role"
}
