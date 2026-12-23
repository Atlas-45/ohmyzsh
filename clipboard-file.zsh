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

# Simulate the macOS backend with plain files, never the system clipboard.
export BOARD="$tmp/board"
print -rl -- '#!/bin/sh' 'cat > "$BOARD"' > pbcopy
print -rl -- '#!/bin/sh' 'cat "$BOARD"' > pbpaste
chmod +x pbcopy pbpaste || exit 2
export PATH="$tmp:/bin:/usr/bin"
OSTYPE=darwin
[[ $commands[pbcopy] == "$tmp/pbcopy" ]] || exit 2
[[ $commands[pbpaste] == "$tmp/pbpaste" ]] || exit 2
source "$repo/lib/clipboard.zsh" || exit 2
print -rn -- original | clipcopy || exit 2
[[ $(cat "$BOARD") == original ]] || exit 2
clipcopy missing.txt 2>/dev/null
rc=$?
print -r -- "Missing file: exit $rc, mock clipboard = '$(cat "$BOARD")'"
[[ $rc != 0 && $(cat "$BOARD") == original ]] || (( ++failures ))
print -rn -- fresh > 'data file'
clipcopy 'data file' || exit 2
print -r -- "Regular file: mock clipboard = '$(cat "$BOARD")'"
[[ $(cat "$BOARD") == fresh ]] || (( ++failures ))
print -rn -- piped | clipcopy - || exit 2
print -r -- "Standard input: mock clipboard = '$(cat "$BOARD")'"
[[ $(cat "$BOARD") == piped ]] || (( ++failures ))

(( failures == 0 ))
