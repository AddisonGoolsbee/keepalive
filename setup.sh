#!/bin/zsh
# Idempotent: installs Hammerspoon if it's missing, links the keepalive command and the menu bar module, and starts Hammerspoon.
set -euo pipefail
[[ $(uname) == Darwin ]] || exit 0
here=${0:A:h}
path=(/opt/homebrew/bin /usr/local/bin $path)
mkdir -p "$HOME/.local/bin" "$HOME/.hammerspoon"
ln -sfn "$here/bin/keepalive" "$HOME/.local/bin/keepalive"
ln -sfn "$here/keepalive.lua" "$HOME/.hammerspoon/keepalive.lua"
[[ -d /Applications/Hammerspoon.app ]] || brew install --cask --quiet hammerspoon
[[ -e $HOME/.hammerspoon/init.lua ]] || print -r -- 'hs.autoLaunch(true)
keepaliveMenu = require("keepalive")' > "$HOME/.hammerspoon/init.lua"
pgrep -x Hammerspoon >/dev/null || open -g /Applications/Hammerspoon.app
