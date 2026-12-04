---@class KGuiEventHandlers: BaseView
local KGuiEventHandlers = {
  class_name = "KGuiEventHandlers"
}


---@param event EventData.on_gui_elem_changed
---@return true, string
function KGuiEventHandlers.kgui_elem_changed(event)
  ---@diagnostic disable-next-line: return-type-mismatch
  return true, event.element.elem_value
end


---@param event EventData.on_gui_text_changed
---@return true, string
function KGuiEventHandlers.kgui_text_changed(event)
  return true, event.text
end


local handlers = {
  ["choose-elem-button"] = {
    elem_value = { defines.events.on_gui_elem_changed, KGuiEventHandlers.kgui_elem_changed }
  },
  ["textfield"] = {
    text = { defines.events.on_gui_text_changed, KGuiEventHandlers.kgui_text_changed }
  }
}


---@param gui_type string
---@param field_name string
---@return { [1]: defines.events, [2]: fun(event: EventData): AnyBasic }
function KGuiEventHandlers.get_auto_handler(gui_type, field_name)
  local handler = handlers[gui_type]
  if handler then
    handler = handler[field_name]
    if handler then
      return handler
    end
  end
  error("No auto handler found!")
end

return KGuiEventHandlers
