#!/usr/bin/env zsh
# Usage: zsh -f SCRIPT /path/to/ohmyzsh
# Isolated local reproduction, prepared with OpenAI Codex.
emulate -L zsh
(( $# == 1 )) && [[ -d $1/lib ]] || exit 2
repo=${1:A}
tmp=$(mktemp -d) || exit 2
trap 'cd -q /; command rm -rf -- "$tmp"' EXIT
export HOME=$tmp ZDOTDIR=$tmp ZSH_CACHE_DIR=$tmp
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_ALLOW_PROTOCOL=file GIT_TERMINAL_PROMPT=0
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
cd "$tmp" || exit 2
integer failures=0

compdef() { :; }
source "$repo/plugins/git/git.plugin.zsh" || exit 2
command git init -q -b topic || exit 2
command git -c user.name=Local -c user.email=test@example.org \
  commit --allow-empty -qm fixture || exit 2

check_branch() {
  local name rc
  name=$(git_main_branch)
  rc=$?
  printf '%-24s %-16s exit %d\n' "$1" "$name" "$rc"
  [[ $name == "$2" && $rc == "$3" ]] || (( ++failures ))
}
check_branch 'No remote HEAD' master 1
command git update-ref refs/remotes/upstream/release/next HEAD || exit 2
command git symbolic-ref refs/remotes/upstream/HEAD \
  refs/remotes/upstream/release/next || exit 2
check_branch 'Upstream only' release/next 0
command git symbolic-ref refs/remotes/origin/HEAD \
  refs/remotes/origin/release/v2 || exit 2
check_branch 'Dangling origin HEAD' release/next 0
command git update-ref refs/remotes/origin/release/v2 HEAD || exit 2
command git branch origin/release/v2 || exit 2
check_branch 'Same local name' release/v2 0
command git branch main || exit 2
check_branch 'Local main' main 0

(( failures == 0 ))
