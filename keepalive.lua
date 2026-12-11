local home = os.getenv("HOME")
local keepalive = home .. "/.local/bin/keepalive"
local stateDir = home .. "/.local/state"
local stateFile = stateDir .. "/keepalive"
local caffeinateArgs = { "-dim", "-w", tostring(hs.processInfo.processID) }
local caffeinateCommand = "/usr/bin/caffeinate " .. table.concat(caffeinateArgs, " ")

local M = {}
-- A new item lands leftmost, which on a full notched menu bar is behind the notch, so pin it near the right edge.
hs.settings.set("NSStatusItem Preferred Position com.adgoolsb.keepalive", 280)
M.bar = hs.menubar.new(true, "com.adgoolsb.keepalive")

local function isOn()
  return hs.fs.attributes(stateFile) ~= nil
end

local function sleepDisabled()
  return hs.execute("/usr/bin/pmset -g"):match("SleepDisabled%s+(%d)")
end

local function passwordless()
  local _, ok = hs.execute("/usr/bin/sudo -n -l /usr/bin/pmset -a disablesleep 1")
  return ok
end

local function refresh()
  local on = isOn()
  M.bar:setTitle(on and "☀︎" or "☁︎")
  M.bar:setTooltip(on and "keepalive on" or "keepalive off")
end

local enforce

local function startCaffeinate()
  M.caffeinate = hs.task.new("/usr/bin/caffeinate", function()
    M.caffeinate = nil
    if isOn() then M.retry = hs.timer.doAfter(5, enforce) end
  end, caffeinateArgs)
  M.caffeinate:start()
end

local function killStrays()
  for pid, args in hs.execute("/bin/ps -axo pid=,args="):gmatch("(%d+) ([^\n]+)") do
    if args == caffeinateCommand then hs.execute("/bin/kill " .. pid) end
  end
end

enforce = function()
  local on = isOn()
  local want = on and "1" or "0"
  if sleepDisabled() ~= want then
    local _, ok = hs.execute("/usr/bin/sudo -n /usr/bin/pmset -a disablesleep " .. want)
    if not ok then hs.alert.show("keepalive: pmset needs passwordless sudo, run Set up from the menu", 6) end
  end
  local running = M.caffeinate and M.caffeinate:isRunning()
  if on and not running then startCaffeinate() end
  if not on and running then M.caffeinate:terminate() end
  refresh()
end

local function run(mode)
  M.task = hs.task.new(keepalive, function(code, out, err)
    M.task = nil
    enforce()
    if code ~= 0 then hs.alert.show("keepalive " .. mode .. " failed: " .. (err ~= "" and err or out), 6) end
  end, { mode })
  M.task:start()
end

local function menu()
  local out = hs.execute(keepalive .. " status")
  local on = isOn()
  local items = {
    { title = on and "Keepalive: on" or "Keepalive: off", disabled = true },
    { title = out:match("SleepDisabled%s+(%d)") == "1" and "System sleep disabled" or "System sleep allowed", disabled = true },
  }
  local holders, keys = {}, {}
  for line in out:gmatch("[^\n]+") do
    local pid, name, kind = line:match("pid (%d+)%((.-)%):.-%s(Prevent%S+) named")
    if pid then
      local key = name .. " " .. pid
      if not holders[key] then table.insert(keys, key) end
      holders[key] = holders[key] and (holders[key] .. ", " .. kind) or kind
    end
  end
  table.sort(keys)
  if #keys > 0 then
    table.insert(items, { title = "-" })
    table.insert(items, { title = "Holding sleep assertions:", disabled = true })
    for _, key in ipairs(keys) do
      table.insert(items, { title = "  " .. key .. ": " .. holders[key], disabled = true })
    end
  end
  table.insert(items, { title = "-" })
  local busy = M.task ~= nil
  if not passwordless() then
    table.insert(items, { title = "Set up passwordless pmset…", disabled = busy, fn = function() run("setup") end })
  end
  table.insert(items, { title = "Turn on", checked = on, disabled = busy or on, fn = function() run("on") end })
  table.insert(items, { title = "Turn off", checked = not on, disabled = busy or not on, fn = function() run("off") end })
  return items
end

M.bar:setMenu(menu)
M.watcher = hs.pathwatcher.new(stateDir, function(paths)
  for _, path in ipairs(paths) do
    if path == stateFile then return enforce() end
  end
end):start()
M.wake = hs.caffeinate.watcher.new(function(event)
  if event == hs.caffeinate.watcher.systemDidWake or event == hs.caffeinate.watcher.screensDidUnlock then enforce() end
end):start()
killStrays()
enforce()

return M
