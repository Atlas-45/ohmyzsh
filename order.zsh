#!/usr/bin/env zsh
# Usage: zsh -df order.zsh /path/to/ohmyzsh
emulate -LR zsh
root=${1:A}
test_home=$(mktemp -d) || exit 1
trap 'command rm -rf -- "$test_home"' EXIT
cd "$test_home" || exit 1
mkdir -p cache || exit 1
for plugin in git npm docker; do
  mkdir -p "custom/plugins/$plugin" || exit 1
  print -r -- "print '$plugin' >> \"\$HOME/order\"" > "custom/plugins/$plugin/$plugin.plugin.zsh"
done
fresh_shell() {
  env -i HOME="$test_home" ZDOTDIR="$test_home" ZSH="$root" \
    PATH=/usr/bin:/bin:/usr/sbin:/sbin LANG=en_US.UTF-8 \
    zsh -df +o bgnice -c 'source "$HOME/.zshrc"; "$@"' zsh "$@"
}
run_case() {
  local layout=$1
  shift
  cat > .zshrc <<'ZSHRC'
zstyle ':omz:update' mode disabled
ZSH_THEME=""
ZSH_CACHE_DIR="$HOME/cache"
ZSH_CUSTOM="$HOME/custom"
ZSHRC
  if [[ $layout == single ]]; then
    print -r -- 'plugins=(git)' >>.zshrc
  else
    print -r -- $'plugins=(\n  git\n)' >>.zshrc
  fi
  print -r -- 'source "$ZSH/oh-my-zsh.sh"' >>.zshrc
  print -r -- "$layout-line list, starting with git"
  print -r -- "$ omz plugin enable $*"
  fresh_shell omz plugin enable "$@" >setup.log 2>&1 || return 1
  : > order
  fresh_shell true || return 1
  print -r -- "Loaded: $(paste -sd ' ' - <order)"
}
run_case single npm git docker npm || exit 1
print
run_case multi npm docker
