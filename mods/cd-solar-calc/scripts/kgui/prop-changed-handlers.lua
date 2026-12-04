local CLASS_NAME = "KGuiPropChangedHandlers"

---@class KGuiPropChangedHandlers: BaseView
local KGuiPropChangedHandlers = {
  class_name = CLASS_NAME
}


local i = 0
local arr = {
  "elem_value", "state", "text", "enabled", "caption", "visible"
}
local function compile_fn()
  if i == 0 then
    i = 1
    return "return function(obj)\n"
  end
  if i > #arr then
    i = -1
    return "\nend\n\n"
  end
  if i == -1 then
    return nil
  end
  local chunk = "function obj.kgui_to_" .. arr[i] .. "_handler(elem, new_value)\n"
      .. "  elem." .. arr[i] .. " = new_value\nend\n"
  i = i + 1
  return chunk
end

local f, n = load(compile_fn)
assert(f)
f()(KGuiPropChangedHandlers)

---@diagnostic disable: undefined-field
local handlers = {
  ["button"] = {
    caption = KGuiPropChangedHandlers.kgui_to_caption_handler
  },
  ["choose-elem-button"] = {
    elem_value = KGuiPropChangedHandlers.kgui_to_elem_value_handler
  },
  ["radiobutton"] = {
    state = KGuiPropChangedHandlers.kgui_to_state_handler
  },
  ["textfield"] = {
    text = KGuiPropChangedHandlers.kgui_to_text_handler
  },
  ["sprite-button"] = {
    enabled = KGuiPropChangedHandlers.kgui_to_enabled_handler
  },
  ["label"] = {
    caption = KGuiPropChangedHandlers.kgui_to_caption_handler,
    visible = KGuiPropChangedHandlers.kgui_to_visible_handler
  },
}
---@diagnostic enable: undefined-field

function KGuiPropChangedHandlers.kgui_to_text_numeric_handler(elem, new_value)
  elem.text = tostring(new_value)
end

---@param gui_type string
---@param field_name string
---@return fun(elem: LuaGuiElement, new_value: AnyBasic)
function KGuiPropChangedHandlers.get_auto_handler(gui_type, field_name)
  local handlers_for_gui = handlers[gui_type]
  if handlers_for_gui then
    local handler = handlers_for_gui[field_name]
    if handler then
      return handler
    end
  end
  error("No auto handler found!")
end

return KGuiPropChangedHandlers
