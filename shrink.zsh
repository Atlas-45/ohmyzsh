#!/usr/bin/env zsh
# Usage: zsh -df shrink.zsh /path/to/ohmyzsh
emulate -LR zsh
root=${1:A}
HOME=$(mktemp -d) || exit 1
trap 'command rm -rf -- "$HOME"' EXIT
mkdir -p "$HOME/projects/src/battery" || exit 1
source "$root/plugins/shrink-path/shrink-path.plugin.zsh" || exit 1
cd "$HOME/projects/src/battery" || exit 1
print -r -- '$ cd ~/projects/src/battery'
print -r -- '$ zstyle :prompt:shrink_path fish yes'
zstyle ':prompt:shrink_path' fish yes
print -r -- '$ shrink_path'
shrink_path
print -r -- '$ shrink_path -f'
shrink_path -f
print -r -- '$ zstyle :prompt:shrink_path last 2'
zstyle ':prompt:shrink_path' last 2
print -r -- '$ shrink_path'
shrink_path
