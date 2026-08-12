local BRAVE_BUNDLE_ID = "com.brave.Browser"
local TOGGLE_LABELS = {
  ["Minimize Tabs"] = true,
  ["Expand Tabs"] = true,
  ["Show Tabs"] = true,
}

local log = hs.logger.new("brave-to-arc", "info")
local expandedByWindowID = {}

local function toggleButtonLabel(element)
  for _, attribute in ipairs({ "AXTitle", "AXDescription", "AXHelp" }) do
    local value = element:attributeValue(attribute)
    if type(value) == "string" and TOGGLE_LABELS[value] then
      return value
    end
  end

  return nil
end

local function findToggleButton(element, remainingDepth)
  if not element or remainingDepth < 0 then
    return nil
  end

  if element:attributeValue("AXRole") == "AXButton" and toggleButtonLabel(element) then
    return element
  end

  for _, child in ipairs(element:attributeValue("AXChildren") or {}) do
    local match = findToggleButton(child, remainingDepth - 1)
    if match then
      return match
    end
  end

  return nil
end

local function toggleBraveVerticalTabs()
  local app = hs.application.frontmostApplication()
  if not app or app:bundleID() ~= BRAVE_BUNDLE_ID then
    return
  end

  local focusedWindow = app:focusedWindow()
  local windowElement = focusedWindow and hs.axuielement.windowElement(focusedWindow)
  local button = findToggleButton(windowElement, 10)

  if not button then
    log.ef("Could not find Brave's vertical-tabs toggle in the focused window")
    return
  end

  local label = toggleButtonLabel(button)
  local result, err = button:performAction("AXPress")
  if not result then
    log.ef("Could not press Brave's %s button: %s", label or "toggle", err or "unknown error")
  elseif focusedWindow then
    expandedByWindowID[focusedWindow:id()] = label ~= "Minimize Tabs"
  end
end

local function rememberWindowState(window)
  if not window then
    return
  end

  local button = findToggleButton(hs.axuielement.windowElement(window), 10)
  local label = button and toggleButtonLabel(button)
  if label then
    expandedByWindowID[window:id()] = label == "Minimize Tabs"
  end
end

local function restoreWindowState(window)
  if not window then
    return
  end

  local button = findToggleButton(hs.axuielement.windowElement(window), 10)
  local label = button and toggleButtonLabel(button)
  if not label then
    return
  end

  local currentExpanded = label == "Minimize Tabs"
  local desiredExpanded = expandedByWindowID[window:id()]
  if desiredExpanded == nil then
    expandedByWindowID[window:id()] = currentExpanded
    return
  end

  if currentExpanded ~= desiredExpanded then
    button:performAction("AXPress")
  end
end

local commandSHotkey
commandSHotkey = hs.hotkey.bind({ "cmd" }, "s", function()
  local app = hs.application.frontmostApplication()
  if app and app:bundleID() == BRAVE_BUNDLE_ID then
    toggleBraveVerticalTabs()
    return
  end

  commandSHotkey:disable()
  -- Keep the timer global so Hammerspoon does not collect it before it fires.
  _G.braveToArcReenableTimer = hs.timer.doAfter(0.05, function()
    commandSHotkey:enable()
  end)
  hs.eventtap.keyStroke({ "cmd" }, "s", 0)
end)

local braveApp = hs.application.get(BRAVE_BUNDLE_ID)
if braveApp then
  for _, window in ipairs(braveApp:allWindows()) do
    rememberWindowState(window)
  end
end

local lastFocusedBraveWindowID
local restoreStartsAt = 0
local restoreUntil = 0
-- Keep the polling timer global for the lifetime of the Hammerspoon config.
_G.braveToArcWindowTimer = hs.timer.doEvery(0.1, function()
  local app = hs.application.frontmostApplication()
  if not app or app:bundleID() ~= BRAVE_BUNDLE_ID then
    lastFocusedBraveWindowID = nil
    return
  end

  local window = app:focusedWindow()
  local windowID = window and window:id()
  if windowID and windowID ~= lastFocusedBraveWindowID then
    lastFocusedBraveWindowID = windowID
    local now = hs.timer.secondsSinceEpoch()
    restoreStartsAt = now + 0.15
    restoreUntil = now + 0.8
  end

  local now = hs.timer.secondsSinceEpoch()
  if windowID and now >= restoreStartsAt and now <= restoreUntil then
    restoreWindowState(window)
  end
end)
_G.braveToArcWindowTimer:fire()

hs.autoLaunch(true)
