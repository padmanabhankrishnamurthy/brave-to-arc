local obj = {}
obj.__index = obj

obj.name = "BraveToArc"
obj.version = "0.2.0"
obj.author = "Padmanabhan Krishnamurthy"
obj.homepage = "https://github.com/padmanabhankrishnamurthy/brave-to-arc"
obj.license = "MIT"

obj.braveBundleIDs = { "com.brave.Browser" }
obj.showCopyAlert = true
obj.defaultHotkeys = {
  toggleVerticalTabs = { { "cmd" }, "s" },
  copyCurrentURL = { { "cmd", "shift" }, "c" },
  reopenRecentlyClosedTab = { { "cmd" }, "z" },
}

obj.logger = hs.logger.new("BraveToArc", "info")
obj._expandedByWindowID = {}
obj._reenableTimers = {}
obj._hotkeyMapping = obj.defaultHotkeys
obj._running = false

local TOGGLE_LABELS = {
  ["Minimize Tabs"] = true,
  ["Expand Tabs"] = true,
  ["Show Tabs"] = true,
}

local function copyTable(value)
  local result = {}
  for key, item in pairs(value) do
    if type(item) == "table" then
      result[key] = copyTable(item)
    else
      result[key] = item
    end
  end
  return result
end

function obj:_isBraveBundleID(bundleID)
  for _, candidate in ipairs(self.braveBundleIDs) do
    if bundleID == candidate then
      return true
    end
  end
  return false
end

function obj:_frontmostBrave()
  local app = hs.application.frontmostApplication()
  if app and self:_isBraveBundleID(app:bundleID()) then
    return app
  end
  return nil
end

function obj:_toggleButtonLabel(element)
  for _, attribute in ipairs({ "AXTitle", "AXDescription", "AXHelp" }) do
    local value = element:attributeValue(attribute)
    if type(value) == "string" and TOGGLE_LABELS[value] then
      return value
    end
  end
  return nil
end

function obj:_findToggleButton(element, remainingDepth)
  if not element or remainingDepth < 0 then
    return nil
  end

  if element:attributeValue("AXRole") == "AXButton" and self:_toggleButtonLabel(element) then
    return element
  end

  for _, child in ipairs(element:attributeValue("AXChildren") or {}) do
    local match = self:_findToggleButton(child, remainingDepth - 1)
    if match then
      return match
    end
  end
  return nil
end

function obj:_toggleBraveVerticalTabs(app)
  local focusedWindow = app:focusedWindow()
  local windowElement = focusedWindow and hs.axuielement.windowElement(focusedWindow)
  local button = self:_findToggleButton(windowElement, 10)

  if not button then
    self.logger.ef("Could not find Brave's vertical-tabs toggle in the focused window")
    return
  end

  local label = self:_toggleButtonLabel(button)
  local result, err = button:performAction("AXPress")
  if not result then
    self.logger.ef("Could not press Brave's %s button: %s", label or "toggle", err or "unknown error")
  elseif focusedWindow then
    self._expandedByWindowID[focusedWindow:id()] = label ~= "Minimize Tabs"
  end
end

function obj:_copyCurrentURL(app)
  local script = string.format([[
tell application id "%s"
  if (count of windows) is 0 then return ""
  return URL of active tab of front window
end tell
]], app:bundleID())

  local ok, value = hs.osascript.applescript(script)
  if not ok or type(value) ~= "string" or value == "" then
    self.logger.ef("Could not read the active Brave tab URL: %s", tostring(value))
    hs.alert.show("Could not copy the current URL", nil, nil, 1.2)
    return
  end

  local url = value:gsub("^chrome://", "brave://", 1)
  if not hs.pasteboard.setContents(url) then
    self.logger.e("Could not write the active Brave tab URL to the clipboard")
    hs.alert.show("Could not copy the current URL", nil, nil, 1.2)
    return
  end

  if self.showCopyAlert then
    hs.alert.show("URL copied", nil, nil, 1.2)
  end
end

function obj:_reopenRecentlyClosedTab()
  hs.eventtap.keyStroke({ "cmd", "shift" }, "t", 0)
end

function obj:_rememberWindowState(window)
  if not window then
    return
  end

  local button = self:_findToggleButton(hs.axuielement.windowElement(window), 10)
  local label = button and self:_toggleButtonLabel(button)
  if label then
    self._expandedByWindowID[window:id()] = label == "Minimize Tabs"
  end
end

function obj:_restoreWindowState(window)
  if not window then
    return
  end

  local button = self:_findToggleButton(hs.axuielement.windowElement(window), 10)
  local label = button and self:_toggleButtonLabel(button)
  if not label then
    return
  end

  local currentExpanded = label == "Minimize Tabs"
  local desiredExpanded = self._expandedByWindowID[window:id()]
  if desiredExpanded == nil then
    self._expandedByWindowID[window:id()] = currentExpanded
  elseif currentExpanded ~= desiredExpanded then
    button:performAction("AXPress")
  end
end

function obj:_forwardShortcut(name, hotkey, modifiers, key)
  hotkey:disable()
  self._reenableTimers[name] = hs.timer.doAfter(0.05, function()
    if self._running then
      hotkey:enable()
    end
    self._reenableTimers[name] = nil
  end)
  hs.eventtap.keyStroke(modifiers, key, 0)
end

function obj:_bindProxyHotkey(name, mapping, braveAction)
  if mapping == false then
    return nil
  end

  local modifiers = mapping[1]
  local key = mapping[2]
  local hotkey
  hotkey = hs.hotkey.bind(modifiers, key, function()
    local app = self:_frontmostBrave()
    if app then
      braveAction(self, app)
    else
      self:_forwardShortcut(name, hotkey, modifiers, key)
    end
  end)
  return hotkey
end

function obj:bindHotkeys(mapping)
  local wasRunning = self._running
  if wasRunning then
    self:stop()
  end

  self._hotkeyMapping = copyTable(self.defaultHotkeys)
  for name, value in pairs(mapping or {}) do
    self._hotkeyMapping[name] = value
  end

  if wasRunning then
    self:start()
  end
  return self
end

function obj:start()
  if self._running then
    return self
  end
  self._running = true

  self._toggleHotkey = self:_bindProxyHotkey(
    "toggleVerticalTabs",
    self._hotkeyMapping.toggleVerticalTabs,
    self._toggleBraveVerticalTabs
  )
  self._copyURLHotkey = self:_bindProxyHotkey(
    "copyCurrentURL",
    self._hotkeyMapping.copyCurrentURL,
    self._copyCurrentURL
  )
  self._reopenTabHotkey = self:_bindProxyHotkey(
    "reopenRecentlyClosedTab",
    self._hotkeyMapping.reopenRecentlyClosedTab,
    self._reopenRecentlyClosedTab
  )

  for _, bundleID in ipairs(self.braveBundleIDs) do
    local brave = hs.application.get(bundleID)
    if brave then
      for _, window in ipairs(brave:allWindows()) do
        self:_rememberWindowState(window)
      end
    end
  end

  self._lastFocusedBraveWindowID = nil
  self._restoreStartsAt = 0
  self._restoreUntil = 0
  self._windowTimer = hs.timer.doEvery(0.1, function()
    local app = self:_frontmostBrave()
    if not app then
      self._lastFocusedBraveWindowID = nil
      return
    end

    local window = app:focusedWindow()
    local windowID = window and window:id()
    if windowID and windowID ~= self._lastFocusedBraveWindowID then
      self._lastFocusedBraveWindowID = windowID
      local now = hs.timer.secondsSinceEpoch()
      self._restoreStartsAt = now + 0.15
      self._restoreUntil = now + 0.8
    end

    local now = hs.timer.secondsSinceEpoch()
    if windowID and now >= self._restoreStartsAt and now <= self._restoreUntil then
      self:_restoreWindowState(window)
    end
  end)
  self._windowTimer:fire()
  return self
end

function obj:stop()
  self._running = false

  if self._toggleHotkey then
    self._toggleHotkey:delete()
  end
  if self._copyURLHotkey then
    self._copyURLHotkey:delete()
  end
  if self._reopenTabHotkey then
    self._reopenTabHotkey:delete()
  end
  self._toggleHotkey = nil
  self._copyURLHotkey = nil
  self._reopenTabHotkey = nil

  if self._windowTimer then
    self._windowTimer:stop()
    self._windowTimer = nil
  end
  for _, timer in pairs(self._reenableTimers) do
    timer:stop()
  end
  self._reenableTimers = {}
  return self
end

return obj
