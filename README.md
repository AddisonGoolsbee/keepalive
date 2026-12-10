# keepalive

Keep a Mac awake, or let it sleep, from the menu bar or the command line.

`keepalive on` disables system sleep with `pmset -a disablesleep 1`, so the Mac stays up with the lid closed too. `keepalive off` turns that back off and kills any running `caffeinate`. The Hammerspoon menu bar item (☀︎ on, ☁︎ off) shows the mode, lists what is holding the Mac awake, and keeps the setting in step after a reboot, wake or unlock. While on, it also holds a `caffeinate -dim` so the display stays up.

### Setup

```
./setup.sh
keepalive setup
```

`setup.sh` installs Hammerspoon with Homebrew if it's missing, links `~/.local/bin/keepalive` and `~/.hammerspoon/keepalive.lua`, and starts Hammerspoon. If you have no `~/.hammerspoon/init.lua` it writes one that loads the module; otherwise add `keepaliveMenu = require("keepalive")` to yours.

`keepalive setup` asks for your password once and installs `/etc/sudoers.d/keepalive`, which lets you run exactly `pmset -a disablesleep 0` and `1` without a password. The menu has the same step.

### Usage

```
keepalive on | off | status | setup
```

`status` prints the mode, `SleepDisabled`, and every process holding a sleep assertion.
