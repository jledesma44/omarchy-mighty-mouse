local NAMESPACE = "jledesma44-mighty-mouse"
local EVENT = "mighty-mouse-key"
local SYMBOLS = {
  { "1", "1", "!" }, { "2", "2", "@" }, { "3", "3", "#" }, { "4", "4", "$" }, { "5", "5", "%" },
  { "6", "6", "^" }, { "7", "7", "&" }, { "8", "8", "*" }, { "9", "9", "(" }, { "0", "0", ")" },
  { "MINUS", "-", "_" }, { "EQUAL", "=", "+" }, { "COMMA", ",", "<" }, { "PERIOD", ".", ">" },
  { "SLASH", "/", "?" }, { "SEMICOLON", ";", ":" }, { "APOSTROPHE", "'", '"' }, { "GRAVE", "`", "~" },
  { "BRACKETLEFT", "[", "{" }, { "BRACKETRIGHT", "]", "}" }, { "BACKSLASH", "\\", "|" },
}

mighty_mouse_keys = mighty_mouse_keys or { binds = {}, turn = 0 }
local state = mighty_mouse_keys

local function drop()
  for _, bind in ipairs(state.binds) do bind:remove() end
  state.binds = {}
end

local function overlay_open()
  for _, layer in ipairs(hl.get_layers()) do
    if layer.namespace == NAMESPACE then return true end
  end
  return false
end

-- Never keep the keys once the overlay is gone, even if the shell crashed.
local function check_later(delay)
  hl.timer(function()
    if #state.binds > 0 and not overlay_open() then drop() end
  end, { timeout = delay, type = "oneshot" })
end

local function add(keys, name, opts)
  state.binds[#state.binds + 1] = hl.bind(keys, hl.dsp.event(EVENT .. " " .. name), opts)
end

local function watch()
  if not state.watching then
    state.watching = true
    hl.on("layer.closed", function() check_later(400) end)
  end
  check_later(1500)
end

local function begin(turn)
  if turn < state.turn then return false end
  state.turn = turn
  drop()
  return true
end

local function grab(turn)
  if not begin(turn) then return end
  local function with_modifiers(key, name)
    add(key, "left " .. name)
    add("SHIFT + " .. key, "right " .. name)
    add("CTRL + " .. key, "middle " .. name)
  end
  for letter in ("abcdefghijklmnopqrstuvwxyz"):gmatch(".") do with_modifiers(letter:upper(), letter) end
  with_modifiers("SPACE", "space")
  with_modifiers("RETURN", "enter")
  with_modifiers("KP_Enter", "enter")
  add("ESCAPE", "left escape")
  add("BACKSPACE", "left backspace", { repeating = true })
  add("TAB", "left tab")
  add("SHIFT + TAB", "left backtab")
  add("DOWN", "left down")
  add("UP", "left up")
  add("mouse:272", "left escape")
  for _, symbol in ipairs(SYMBOLS) do
    add(symbol[1], "left " .. symbol[2])
    add("SHIFT + " .. symbol[1], "right " .. symbol[3])
  end
  watch()
end

local LETTERS = "abcdefghijklmnopqrstuvwxyz"

-- Keeps every other typing key away from the app.
local function swallow(used)
  local function block(key)
    state.binds[#state.binds + 1] = hl.bind(key, hl.dsp.no_op())
    state.binds[#state.binds + 1] = hl.bind("SHIFT + " .. key, hl.dsp.no_op())
  end
  for letter in LETTERS:gmatch(".") do
    if not used:find(letter, 1, true) then block(letter:upper()) end
  end
  for _, symbol in ipairs(SYMBOLS) do block(symbol[1]) end
  for _, key in ipairs({ "SPACE", "RETURN", "KP_Enter", "BACKSPACE", "TAB" }) do block(key) end
end

-- VIM mode on a web page: the overlay moves its own cursor.
local function caret(turn)
  if not begin(turn) then return end
  for key in ("hjkl"):gmatch(".") do
    add(key:upper(), "left " .. key, { repeating = true })
    add("SHIFT + " .. key:upper(), "left " .. key, { repeating = true })
  end
  add("V", "left select")
  add("SHIFT + V", "left select")
  add("V", "left unselect", { release = true, ignore_mods = true })
  add("Y", "left copy")
  add("ESCAPE", "left escape")
  add("mouse:272", "left escape")
  swallow("hjklvy")
  watch()
end

-- VIM mode in a text editor: keys turn into arrows and shortcuts for that window.
local function editor(turn, address)
  if not begin(turn) then return end
  local window = "address:" .. address
  local found = hl.get_window(window)
  local office = found and (found.class:lower():match("^libreoffice") or found.class:lower():match("^soffice"))
  local mode, held, selected, lines = "normal", false, false, 0
  local upward = false
  local typing = {}

  local function press(...)
    for _, keys in ipairs({ ... }) do
      local mods, key = keys:match("^(.*)%+(.-)$")
      -- send_shortcut would leave the key down until the pressed one is released.
      for _, half in ipairs({ "down", "up" }) do
        hl.dispatch(hl.dsp.send_key_state({ mods = mods or "", key = key or keys, state = half, window = window }))
      end
    end
  end

  local function tell(name)
    hl.dispatch(hl.dsp.event(EVENT .. " left " .. name))
  end

  local function set_mode(name)
    if name ~= mode then
      mode = name
      tell(name)
    end
  end

  -- LibreOffice moves one character instead of only dropping the selection.
  local function deselect()
    if selected and office then press("Left", "Right")
    elseif selected then press("Left") end
    selected, held, lines, upward = false, false, 0, false
  end

  local function normal()
    deselect()
    set_mode("normal")
  end

  -- Whole lines stay selected in both directions, so the fixed end moves when the selection turns around.
  local function extend_lines(down)
    if down and upward and lines == 0 then
      press("End", "Home", "Home", "SHIFT+Down", "SHIFT+End")
      upward, lines = false, 1
    elseif not down and not upward and lines == 0 then
      press("End", "SHIFT+Home", "SHIFT+Home", "SHIFT+Up", "SHIFT+Home", "SHIFT+Home")
      upward, lines = true, 1
    elseif upward then
      press(down and "SHIFT+Down" or "SHIFT+Up", "SHIFT+Home", "SHIFT+Home")
      lines = lines + (down and -1 or 1)
    else
      press(down and "SHIFT+Down" or "SHIFT+Up", "SHIFT+End")
      lines = lines + (down and 1 or -1)
    end
  end

  local function move(key, arrow)
    if mode == "line" then
      if key == "j" or key == "k" then extend_lines(key == "j") end
    elseif held then
      selected = true
      press("SHIFT+" .. arrow)
    else
      selected = false
      set_mode("normal")
      press(arrow)
    end
  end

  local function take(shortcut, name)
    if not selected then
      tell("nothing")
      return
    end
    press(shortcut)
    if name == "cut" then selected = false end
    tell(name)
    normal()
  end

  local function on(keys, action, opts)
    local bind = hl.bind(keys, action, opts)
    state.binds[#state.binds + 1] = bind
    typing[#typing + 1] = bind
  end

  -- A key can't switch itself off while it's being handled.
  local function capture(enabled)
    hl.timer(function()
      for _, bind in ipairs(typing) do pcall(function() bind:set_enabled(enabled) end) end
    end, { timeout = 1, type = "oneshot" })
  end

  for key, arrow in pairs({ h = "Left", j = "Down", k = "Up", l = "Right" }) do
    on(key:upper(), function() move(key, arrow) end, { repeating = true })
    on("SHIFT + " .. key:upper(), function() move(key, arrow) end, { repeating = true })
  end
  on("V", function()
    if mode == "line" then deselect() end
    held = true
    set_mode("visual")
  end)
  on("V", function()
    held = false
    if mode == "visual" and not selected then set_mode("normal") end
  end, { release = true, ignore_mods = true })
  on("SHIFT + V", function()
    held, selected, lines, upward = false, true, 0, false
    set_mode("line")
    press("End", "Home", "Home", "SHIFT+End")
  end)
  on("Y", function() take("CTRL+C", "copied") end)
  on("X", function() take("CTRL+X", "cut") end)
  on("D", function() take("CTRL+X", "cut") end)
  on("N", normal)
  on("I", function()
    deselect()
    set_mode("insert")
    capture(false)
  end)
  local first = #state.binds + 1
  swallow("hjklvyxdni")
  for i = first, #state.binds do typing[#typing + 1] = state.binds[i] end

  state.binds[#state.binds + 1] = hl.bind("ESCAPE", function()
    if mode == "insert" then
      set_mode("normal")
      capture(true)
    elseif mode == "normal" then
      tell("escape")
    else
      normal()
    end
  end)
  watch()
end

local function release(turn)
  begin(turn)
end

return { grab = grab, caret = caret, editor = editor, release = release }
