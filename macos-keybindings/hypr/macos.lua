-- macOS shortcuts, global part: release Command (SUPER) chords to apps and move
-- the Omarchy actions that used them. Load after require("hypr.bindings").
-- Remove that require line and run `hyprctl reload` to disable.
-- SUPER+Q (close), SUPER+SPACE (menu) and SUPER+0 are left alone.
-- SUPER+A/C/V/X go straight to apps listed in native_apps; see the end of the file.

-- Physical Alt (beside Space) becomes Command/SUPER; the Win key becomes Option/ALT.
-- This replaces kb_options from input.lua, so keep compose:caps in step with it.
hl.config({ input = { kb_options = "compose:caps,altwin:swap_alt_win" } })

local function move(from, to, description, action)
  hl.unbind(from)
  o.bind(to, description, action)
end

-- Windows and workspaces
move("SUPER + W", "SUPER + CTRL + SHIFT + W", "Close window", hl.dsp.window.close())
move("SUPER + T", "SUPER + CTRL + SHIFT + T", "Toggle window floating/tiling", hl.dsp.window.float({ action = "toggle" }))
move("SUPER + F", "SUPER + CTRL + SHIFT + F", "Full screen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
move("SUPER + O", "SUPER + CTRL + SHIFT + O", "Pop window out (float & pin)", "omarchy-hyprland-window-pop")
move("SUPER + L", "SUPER + CTRL + SHIFT + L", "Cycle workspace layout", "omarchy-hyprland-workspace-layout-toggle")
move("SUPER + S", "SUPER + CTRL + SHIFT + S", "Toggle scratchpad", hl.dsp.workspace.toggle_special("scratchpad"))
move("SUPER + comma", "SUPER + CTRL + SHIFT + comma", "Dismiss, invoke, or focus last notification", { ipc = "notifications.act" })

for _, d in ipairs({
  { "LEFT", "l", "Focus on left window", "Swap window to the left" },
  { "RIGHT", "r", "Focus on right window", "Swap window to the right" },
  { "UP", "u", "Focus on above window", "Swap window up" },
  { "DOWN", "d", "Focus on below window", "Swap window down" },
}) do
  local key, direction, focus, swap = d[1], d[2], d[3], d[4]
  move("SUPER + " .. key, "SUPER + CTRL + ALT + " .. key, focus, hl.dsp.focus({ direction = direction }))
  move("SUPER + SHIFT + " .. key, "SUPER + CTRL + ALT + SHIFT + " .. key, swap, hl.dsp.window.swap({ direction = direction }))
end

-- Command+1-9 selects tabs in apps. Option+number and Option+Left/Right switch
-- workspaces, so word movement in text is Ctrl+Left/Right. SUPER+0 also still
-- opens workspace 10.
for workspace = 1, 9 do
  local key = "code:" .. (workspace + 9)
  move("SUPER + " .. key, "ALT + " .. key, "Switch to workspace " .. workspace, o.workspaces.focus(workspace))
end
o.bind("ALT + code:19", "Switch to workspace 10", o.workspaces.focus(10))
for workspace = 1, 10 do
  o.bind("ALT + SHIFT + code:" .. (workspace + 9), "Move window to workspace " .. workspace, o.workspaces.move_window(workspace))
end
o.bind("ALT + LEFT", "Previous workspace", hl.dsp.focus({ workspace = "m-1" }))
o.bind("ALT + RIGHT", "Next workspace", hl.dsp.focus({ workspace = "m+1" }))

-- Applications
o.bind("ALT + C", "Clipboard manager", { panel = "omarchy.clipboard" })
move("SUPER + SHIFT + T", "SUPER + SHIFT + ALT + T", "Activity", { tui = "btop" })
move("SUPER + SHIFT + N", "SUPER + SHIFT + ALT + N", "Editor", { omarchy = "editor" })
move("SUPER + SHIFT + S", "SUPER + SHIFT + ALT + S", "Google Maps", { webapp = "https://maps.google.com/", focus = true })

-- Command+Tab cycles windows (not grouped by app), same as Omarchy's ALT+TAB.
move("SUPER + TAB", "SUPER + CTRL + ALT + TAB", "Next workspace", hl.dsp.focus({ workspace = "m+1" }))
move("SUPER + SHIFT + TAB", "SUPER + CTRL + ALT + SHIFT + TAB", "Previous workspace", hl.dsp.focus({ workspace = "m-1" }))
o.bind("SUPER + SHIFT + TAB", "Reveal active window on top", hl.dsp.window.alter_zorder({ mode = "bottom" }))
o.bind("SUPER + TAB", "Focus on next window", hl.dsp.window.cycle_next())
o.bind("SUPER + SHIFT + TAB", "Focus on previous window", hl.dsp.window.cycle_next({ next = false }))
o.bind("SUPER + TAB", "Reveal active window on top", hl.dsp.window.bring_to_top())

-- SUPER+A/C/V/X: apps with their own Command shortcuts get the real keys. All
-- other apps, and Omarchy's panels, keep Omarchy's translation to Ctrl shortcuts.
local native_apps = {
  ["com.mitchellh.ghostty"] = true,
  ["org.omarchy.terminal"] = true, -- Omarchy's own terminal windows, also Ghostty
  ["firefox"] = true,
}

local function send(mods, key)
  hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
  hl.timer(function()
    hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
  end, { timeout = 50, type = "oneshot" })
end

local function copy()
  local window = hl.get_active_window()
  send(window and o.has_tag(window, "terminal") and "CTRL SHIFT" or "CTRL", "C")
end

-- Binds that are only on for some windows. `when` gets the focused window's
-- class, or nil while a panel or menu holds the keyboard.
local conditional = {}
o.macos_conditional_binds = conditional -- inspect with hyprctl eval

local function bind_when(when, keys, description, action, options)
  local opts = options or {}
  opts.description = description
  table.insert(conditional, { when = when, bind = hl.bind(keys, action, opts) })
end

local function translated(class)
  return not native_apps[class or ""]
end

for _, bind in ipairs({
  { "SUPER + A", "Select all", function() send("CTRL", "A") end },
  { "SUPER + C", "Universal copy", copy },
  { "SUPER + V", "Universal paste", o.universal_paste },
  { "SUPER + X", "Universal cut", function() send("CTRL", "X") end },
}) do
  hl.unbind(bind[1])
  bind_when(translated, bind[1], bind[2], bind[3])
end

-- Chrome and Chromium hardcode Ctrl and cannot be reconfigured, so Command and
-- Option chords are translated while one of them, or a web app, is focused.
local function chromium(class)
  class = (class or ""):lower()
  return class:find("^google%-chrome") ~= nil or class:find("^chromium") ~= nil or class:find("^chrome%-") ~= nil
end

local function chrome_bind(keys, mods, key, description, options)
  bind_when(chromium, keys, description, function() send(mods, key) end, options)
end

for letter in ("BDEFHLNOPRSTUWYZ"):gmatch(".") do
  chrome_bind("SUPER + " .. letter, "CTRL", letter, "Browser: Ctrl+" .. letter)
end
for letter in ("NRTZ"):gmatch(".") do
  chrome_bind("SUPER + SHIFT + " .. letter, "CTRL SHIFT", letter, "Browser: Ctrl+Shift+" .. letter)
end
for tab = 1, 9 do
  chrome_bind("SUPER + code:" .. (tab + 9), "CTRL", tostring(tab), "Browser: tab " .. tab)
end
chrome_bind("SUPER + bracketleft", "ALT", "Left", "Browser: back")
chrome_bind("SUPER + bracketright", "ALT", "Right", "Browser: forward")
chrome_bind("SUPER + SHIFT + code:34", "CTRL SHIFT", "Tab", "Browser: previous tab")
chrome_bind("SUPER + SHIFT + code:35", "CTRL", "Tab", "Browser: next tab")

for _, m in ipairs({
  { "SUPER", "LEFT", "", "Home", "start of line" },
  { "SUPER", "RIGHT", "", "End", "end of line" },
  { "SUPER", "UP", "CTRL", "Home", "start of text" },
  { "SUPER", "DOWN", "CTRL", "End", "end of text" },
}) do
  chrome_bind(m[1] .. " + " .. m[2], m[3], m[4], "Browser: " .. m[5])
  chrome_bind(m[1] .. " + SHIFT + " .. m[2], (m[3] .. " SHIFT"):gsub("^ ", ""), m[4], "Browser: select to " .. m[5])
end
-- Option+Left/Right alone switch workspaces, so only the selecting forms are here.
chrome_bind("ALT + SHIFT + LEFT", "CTRL SHIFT", "Left", "Browser: select previous word", { repeating = true })
chrome_bind("ALT + SHIFT + RIGHT", "CTRL SHIFT", "Right", "Browser: select next word", { repeating = true })
chrome_bind("ALT + BACKSPACE", "CTRL", "BackSpace", "Browser: delete previous word", { repeating = true })

-- Command+click opens links in a new tab. Every browser on Linux hardcodes Ctrl
-- for this. Dragging still moves the window: a click is a press and release that
-- stays within drag_threshold pixels.
hl.config({ binds = { drag_threshold = 10 } })
local function click(mods)
  local function nudge() -- GTK apps act on a click only once another pointer event follows
    local at = hl.get_cursor_pos()
    if not at then return end
    hl.dispatch(hl.dsp.cursor.move({ x = at.x + 1, y = at.y }))
    hl.dispatch(hl.dsp.cursor.move({ x = at.x, y = at.y }))
  end
  hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = "mouse:272", state = "down" }))
  nudge()
  hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = "mouse:272", state = "up" }))
  nudge()
end

local function browser(class)
  return class == "firefox" or chromium(class)
end
bind_when(browser, "SUPER + mouse:272", "Browser: open link in new tab", function() click("CTRL") end, { click = true })
bind_when(browser, "SUPER + SHIFT + mouse:272", "Browser: open link in new tab and switch", function() click("CTRL SHIFT") end, { click = true })

local function sync_binds()
  local window = hl.get_active_window()
  local class = window and window.class or nil
  for _, layer in ipairs(hl.get_layers() or {}) do
    if layer.mapped and layer.keyboard_interactivity == 1 then
      class = nil -- a panel or menu holds the keyboard
    end
  end
  for _, entry in ipairs(conditional) do
    entry.bind:set_enabled(entry.when(class))
  end
end

for _, event in ipairs({ "window.active", "layer.opened", "layer.closed", "config.reloaded" }) do
  hl.on(event, sync_binds)
end
