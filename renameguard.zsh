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

# Only local branch operations run Git. No remote is configured.
command git branch existing || exit 2
typeset -a pushes
git() {
  case $1 in
    branch) command git "$@" ;;
    push) pushes+=("$*"); return $push_rc ;;
    *) return 2 ;;
  esac
}
push_rc=0
grename topic existing 2>/dev/null
rc=$?
print -r -- "Local name collision: exit $rc, push attempts $#pushes"
(( rc != 0 && $#pushes == 0 )) || (( ++failures ))
pushes=()
push_rc=7
grename topic renamed
rc=$?
print -r -- "Rejected first push:  exit $rc, push attempts $#pushes"
(( rc == 7 && $#pushes == 1 )) || (( ++failures ))
pushes=()
push_rc=0
grename renamed final
rc=$?
print -r -- "Successful rename:    exit $rc, push attempts $#pushes"
[[ $rc == 0 && $#pushes == 2 && $pushes[1] == 'push origin :renamed' &&
   $pushes[2] == 'push --set-upstream origin final' ]] || (( ++failures ))

(( failures == 0 ))
