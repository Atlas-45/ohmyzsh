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

source "$repo/lib/cli.zsh" || exit 2
plugins=(git npm)
print -rl -- 'plugins=() # git stays here' 'other=(git npm)' \
  'plugins=(git npm)' > .zshrc
omz plugin disable git 2>/dev/null || exit 2
cat .zshrc
expected=$'plugins=() # git stays here\nother=(git npm)\nplugins=(npm)'
[[ $(<.zshrc) == "$expected" ]] || (( ++failures ))
print -rl -- 'plugins=( ) # git stays' 'plugins=(' '  git' '  npm' ')' > .zshrc
omz plugin disable git 2>/dev/null || exit 2
[[ $(<.zshrc) == $'plugins=( ) # git stays\nplugins=(\n  npm\n)' ]] ||
  (( ++failures ))

(( failures == 0 ))
