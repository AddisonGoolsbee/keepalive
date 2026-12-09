# awake

Keep a Mac awake, or let it sleep, from the menu bar or the command line.

`awake on` disables system sleep with `pmset -a disablesleep 1`, so the Mac stays up with the lid closed too. `awake off` turns that back off and kills any running `caffeinate`. The Hammerspoon menu bar item (☀︎ on, ☁︎ off) shows the mode, lists what is holding the Mac awake, and keeps the setting in step after a reboot, wake or unlock. While on, it also holds a `caffeinate -dim` so the display stays up.

### Setup

```
./setup.sh
awake setup
```

`setup.sh` installs Hammerspoon with Homebrew if it's missing, links `~/.local/bin/awake` and `~/.hammerspoon/awake.lua`, and starts Hammerspoon. If you have no `~/.hammerspoon/init.lua` it writes one that loads the module; otherwise add `awakeMenu = require("awake")` to yours.

`awake setup` asks for your password once and installs `/etc/sudoers.d/awake`, which lets you run exactly `pmset -a disablesleep 0` and `1` without a password. The menu has the same step.

### Usage

```
awake on | off | status | setup
```

`status` prints the mode, `SleepDisabled`, and every process holding a sleep assertion.
