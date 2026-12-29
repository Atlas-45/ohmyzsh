#!/usr/bin/env zsh
# Usage: zsh -df alias-finder.zsh /path/to/ohmyzsh
# Prepared with OpenAI Codex.
emulate -L zsh
(( $# == 1 )) || exit 2
source "${1:A}/plugins/alias-finder/alias-finder.plugin.zsh" || exit 2
unalias -a
alias up='cd ..' equal='cd ..' parent='cd ..' ab='cd ab'
alias-finder --cheaper --exact "cd .."
