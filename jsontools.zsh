#!/usr/bin/env zsh
# Usage: zsh -df jsontools.zsh /path/to/ohmyzsh
# Prepared with OpenAI Codex.
emulate -L zsh
(( $# == 1 && $+commands[ruby] )) || exit 2
JSONTOOLS_METHOD=ruby
source "${1:A}/plugins/jsontools/jsontools.plugin.zsh" || exit 2

for input in false null '{invalid}'; do
  result=$(print -rn -- "$input" | is_json)
  rc=$?
  printf '%-10s  %s  (exit %d)\n' "$input" "$result" "$rc"
done
