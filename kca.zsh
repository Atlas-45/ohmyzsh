#!/usr/bin/env zsh
# Usage: zsh -df kca.zsh /path/to/ohmyzsh
emulate -LR zsh
unsetopt bgnice
root=${1:A}
export ZSH_CACHE_DIR=$(mktemp -d)
[[ -n $ZSH_CACHE_DIR ]] || exit 1
trap 'command rm -rf -- "$ZSH_CACHE_DIR"' EXIT
mkdir -p "$ZSH_CACHE_DIR/completions" || exit 1
compdef() { :; }
hash kubectl=/usr/bin/false
kubectl() {
  if [[ $1 == completion ]]; then
    print '# fixture'
    return 0
  fi
  [[ "$*" == "get pods --all-namespaces" ]] || return 91
  return 37
}
source "$root/plugins/kubectl/kubectl.plugin.zsh" || exit 1
for i in {1..100}; do
  [[ -s "$ZSH_CACHE_DIR/completions/_kubectl" ]] && break
  sleep 0.01
done
print -r -- '$ kubectl get pods --all-namespaces'
kubectl get pods --all-namespaces
print -r -- "Exit status: $?"
print -r -- '$ kca get pods'
kca get pods
print -r -- "Exit status: $?"
print -r -- '$ kca get pods && echo success || echo failure'
kca get pods && echo success || echo failure
