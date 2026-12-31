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

local function grab(turn)
  if turn < state.turn then return end
  state.turn = turn
  drop()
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
  if not state.watching then
    state.watching = true
    hl.on("layer.closed", function() check_later(400) end)
  end
  check_later(1500)
end

local function release(turn)
  if turn < state.turn then return end
  state.turn = turn
  drop()
end

return { grab = grab, release = release }
