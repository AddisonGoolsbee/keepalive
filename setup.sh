#!/bin/zsh
# Idempotent: installs Hammerspoon if it's missing, links the awake command and the menu bar module, and starts Hammerspoon.
set -euo pipefail
[[ $(uname) == Darwin ]] || exit 0
here=${0:A:h}
path=(/opt/homebrew/bin /usr/local/bin $path)
mkdir -p "$HOME/.local/bin" "$HOME/.hammerspoon"
ln -sfn "$here/bin/awake" "$HOME/.local/bin/awake"
ln -sfn "$here/awake.lua" "$HOME/.hammerspoon/awake.lua"
[[ -d /Applications/Hammerspoon.app ]] || brew install --cask --quiet hammerspoon
[[ -e $HOME/.hammerspoon/init.lua ]] || print -r -- 'hs.autoLaunch(true)
awakeMenu = require("awake")' > "$HOME/.hammerspoon/init.lua"
pgrep -x Hammerspoon >/dev/null || open -g /Applications/Hammerspoon.app
