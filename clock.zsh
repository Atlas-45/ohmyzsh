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

source "$repo/plugins/emoji-clock/emoji-clock.plugin.zsh" || exit 2
date() {
  case $1 in
    +%I) print -r -- "$h" ;;
    +%M) print -r -- "$m" ;;
    *) return 2 ;;
  esac
}
setopt OCTAL_ZEROES
for h m expected in 08 09 🕗 09 15 🕤 11 59 🕛; do
  value=$(emoji-clock 2>errors)
  print -r -- "$h:$m   $value   arithmetic errors: $(grep -c . errors)"
  [[ $value == "$expected" && ! -s errors ]] || (( ++failures ))
done
minutes=keep hour=keep clock=keep
emoji-clock >/dev/null
[[ $minutes:$hour:$clock == keep:keep:keep && -o octalzeroes ]] ||
  (( ++failures ))

(( failures == 0 ))
