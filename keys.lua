local NAMESPACE = "jledesma44-mighty-mouse"
local EVENT = "mighty-mouse-key"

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
  local action = name and hl.dsp.event(EVENT .. " " .. name) or hl.dsp.no_op()
  state.binds[#state.binds + 1] = hl.bind(keys, action, opts)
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
  with_modifiers("SPACE", "confirm")
  with_modifiers("RETURN", "confirm")
  with_modifiers("KP_Enter", "confirm")
  add("ESCAPE", "left escape")
  add("BACKSPACE", "left backspace", { repeating = true })
  add("TAB", "left tab")
  add("SHIFT + TAB", "left tab")
  add("SLASH", "left slash")
  add("mouse:272", "left escape")
  for digit = 0, 9 do add(tostring(digit)) end
  for _, key in ipairs({ "MINUS", "EQUAL", "COMMA", "PERIOD", "SEMICOLON", "APOSTROPHE" }) do add(key) end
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
