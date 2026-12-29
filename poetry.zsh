#!/usr/bin/env zsh
# Usage: zsh -df poetry.zsh /path/to/ohmyzsh
# Requires Poetry 2 without the optional shell plugin.
emulate -LR zsh
root=${1:A}
test_home=$(mktemp -d) || exit 1
trap 'command rm -rf -- "$test_home"' EXIT
export HOME=$test_home
cd "$test_home" || exit 1
unset VIRTUAL_ENV
poetry --version || exit 1
poetry shell --help &>/dev/null && exit 2
# Suppress completion generation while sourcing the plugin.
saved_path=$PATH
path=()
source "$root/plugins/poetry/poetry.plugin.zsh"
PATH=$saved_path
print -r -- '$ poetry env activate'
poetry env activate 2>/dev/null
print -r -- "Exit status: $?"
print -r -- '$ psh'
psh 2>/dev/null
print -r -- "Exit status: $?"
print -r -- '$ psh && echo success || echo failure'
psh 2>/dev/null && echo success || echo failure
