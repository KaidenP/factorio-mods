---@class GuiElemBindings
---@field model? AnyBasic
---@field reactives? table<integer, ReactiveBase>
---@field reg_elems? table<string, LuaGuiElement>

---@class ModuleGuiElemBindings
local GuiElemBindings = {}

---@param player_index integer
---@param elem_index integer
---@return GuiElemBindings
---@overload fun(elem: LuaGuiElement): GuiElemBindings
function GuiElemBindings.get(player_index, elem_index)
  if type(player_index) ~= "number" then
    local elem = player_index --[[@as LuaGuiElement]]
    player_index = elem.player_index
    elem_index = elem.index
  end

  local player_table = storage.players[player_index]
  if not player_table.gui_bindings[elem_index] then
    player_table.gui_bindings[elem_index] = {}
  end
  return player_table.gui_bindings[elem_index]
end

---@param elem LuaGuiElement
function GuiElemBindings.clear_for(elem)
  local player_index = elem.player_index
  local elem_index = elem.index

  local table = storage.players[player_index].gui_bindings
  local bindings = table[elem_index] --[[@as GuiElemBindings]]

  -- TODO maybe check for bindings should not be here
  if bindings and bindings.reactives then
    for _, reactive in pairs(bindings.reactives) do
      reactive:unbind_gui_elem()
    end
  end
  if table[elem_index] then
    table[elem_index] = nil
  end
end

return GuiElemBindings
