-- Hammerspoon configuration, symlinked to ~/.hammerspoon by setup.sh.
--
-- Hyper (⌘⌃⌥⇧) is produced by holding the right command key — see the
-- "hyper key" rule in Karabiner/karabiner.edn. Every binding hung off
-- `hyper` is guaranteed conflict-free with normal app shortcuts.

local hyper = { "cmd", "ctrl", "alt", "shift" }

require("hs.ipc")

local function focusedWindow()
  return hs.window.focusedWindow()
end

local function setWindowFrame(window, unitFrame, screen)
  local screenFrame = (screen or window:screen()):frame()
  window:setFrame({
    x = screenFrame.x + screenFrame.w * unitFrame.x,
    y = screenFrame.y + screenFrame.h * unitFrame.y,
    w = screenFrame.w * unitFrame.w,
    h = screenFrame.h * unitFrame.h,
  }, 0)
end

local function setFocusedWindowFrame(unitFrame)
  local window = focusedWindow()
  if window then
    setWindowFrame(window, unitFrame)
  end
end

local windowLayouts = {
  j = { x = 0, y = 1 / 2, w = 1, h = 1 / 2 },
  k = { x = 0, y = 0, w = 1, h = 1 / 2 },
  u = { x = 0, y = 0, w = 1 / 3, h = 1 },
  i = { x = 1 / 3, y = 0, w = 1 / 3, h = 1 },
  o = { x = 2 / 3, y = 0, w = 1 / 3, h = 1 },
  y = { x = 0, y = 0, w = 2 / 3, h = 1 },
  p = { x = 1 / 3, y = 0, w = 2 / 3, h = 1 },
}

for key, unitFrame in pairs(windowLayouts) do
  local layout = unitFrame
  hs.hotkey.bind(hyper, key, function()
    setFocusedWindowFrame(layout)
  end)
end

local leftHalf = { x = 0, y = 0, w = 1 / 2, h = 1 }
local rightHalf = { x = 1 / 2, y = 0, w = 1 / 2, h = 1 }

local function isWindowInLayout(window, unitFrame)
  local frame = window:frame()
  local screenFrame = window:screen():frame()
  local tolerance = 10
  local expected = {
    x = screenFrame.x + screenFrame.w * unitFrame.x,
    y = screenFrame.y + screenFrame.h * unitFrame.y,
    w = screenFrame.w * unitFrame.w,
    h = screenFrame.h * unitFrame.h,
  }

  return math.abs(frame.x - expected.x) <= tolerance
    and math.abs(frame.y - expected.y) <= tolerance
    and math.abs(frame.w - expected.w) <= tolerance
    and math.abs(frame.h - expected.h) <= tolerance
end

local function moveWindowByHalf(direction)
  local window = focusedWindow()
  if not window then
    return
  end

  local currentScreen = window:screen()
  if direction == "west" then
    if not isWindowInLayout(window, leftHalf) then
      setWindowFrame(window, leftHalf)
      return
    end

    local targetScreen = currentScreen:toWest()
    if targetScreen then
      window:moveToScreen(targetScreen, 0)
      setWindowFrame(window, rightHalf, targetScreen)
    end
  else
    if not isWindowInLayout(window, rightHalf) then
      setWindowFrame(window, rightHalf)
      return
    end

    local targetScreen = currentScreen:toEast()
    if targetScreen then
      window:moveToScreen(targetScreen, 0)
      setWindowFrame(window, leftHalf, targetScreen)
    end
  end
end

hs.hotkey.bind(hyper, "h", function()
  moveWindowByHalf("west")
end)

hs.hotkey.bind(hyper, "l", function()
  moveWindowByHalf("east")
end)

hs.hotkey.bind(hyper, "m", function()
  local window = focusedWindow()
  if window then
    window:maximize(0)
  end
end)

hs.hotkey.bind(hyper, "c", function()
  local window = focusedWindow()
  if not window then
    return
  end

  local windowFrame = window:frame()
  local screenFrame = window:screen():frame()
  windowFrame.x = screenFrame.x + (screenFrame.w - windowFrame.w) / 2
  windowFrame.y = screenFrame.y + (screenFrame.h - windowFrame.h) / 2
  window:setFrame(windowFrame, 0)
end)

-- Reload config with hyper+r, and automatically when any .lua file changes
hs.hotkey.bind(hyper, "r", function()
  hs.reload()
end)

hs.pathwatcher.new(os.getenv("HOME") .. "/.hammerspoon/", function(files)
  for _, file in ipairs(files) do
    if file:sub(-4) == ".lua" then
      hs.reload()
      return
    end
  end
end):start()

-- Example: run something and save the result as a file under version control.
-- Anything Hammerspoon computes (window layouts, script output, clipboard
-- history, ...) can be written straight into the dotfiles repo:
--
-- hs.hotkey.bind(hyper, "s", function()
--   local output = hs.execute("date; system_profiler SPDisplaysDataType", true)
--   local f = io.open(os.getenv("HOME") .. "/dotfiles/output/display-info.txt", "w")
--   f:write(output)
--   f:close()
--   hs.alert.show("Saved to dotfiles/output/display-info.txt")
-- end)

hs.alert.show("Hammerspoon config loaded")
