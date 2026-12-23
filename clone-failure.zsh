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

source "$repo/lib/functions.zsh" || exit 2
command git init -q --bare project.git || exit 2
mkdir sandbox && cd sandbox || exit 2
takegit "$tmp/project.git/" 2>/dev/null
rc=$?
print -r -- "First clone:  exit $rc, directory ${PWD:t}"
[[ $rc == 0 && $PWD == "$tmp/sandbox/project" ]] || exit 2
cd "$tmp/sandbox" || exit 2
print -r -- occupied > project/local.txt
takegit "$tmp/project.git" 2>/dev/null
rc=$?
print -r -- "Repeat clone: exit $rc, directory ${PWD:t}"
[[ $rc != 0 && $PWD == "$tmp/sandbox" && -f project/local.txt ]] ||
  (( ++failures ))

(( failures == 0 ))
