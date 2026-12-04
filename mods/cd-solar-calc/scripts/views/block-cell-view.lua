local CLASS_NAME = "BlockCellView"

---@class BlockCellView: BaseView
local BlockCellView = {
  class_name = CLASS_NAME
}


local defs = {
  choose_elem_button = "",
  textfield = "",
  diff_label = "",
  radiobutton = ""
}
KGui.generate_defs_names(defs, CLASS_NAME)


---@param is_accum boolean
---@param at_index? integer
---@return GuiBuilder
local function build(is_accum, at_index)
  local is_flex = true
  ---@type GuiBuilder
  local builder = {
    add_param = {
      type = "flow",
      style = Defs.styles.block_cell_flow,
      direction = "horizontal",
      index = at_index
    },
    children = {
      {
        add_param = {
          type = "choose-elem-button",
          name = defs.choose_elem_button,
          elem_type = "entity-with-quality"
        }
      },
      {
        add_param = {
          type = "textfield",
          name = defs.textfield,
          style = Defs.styles.stretch_textfield,
          numeric = true,
        }
      },
      {
        add_param = {
          type = "label",
          name = defs.diff_label,
          style = Defs.styles.block_cell_diff_label,
          visible = false
        }
      }
    }
  }
  if is_flex then
    ---@type GuiBuilder
    local rb = {
      add_param = {
        type = "radiobutton",
        name = defs.radiobutton,
        index = 1,
        state = false,
      }
    }
    builder.children[#builder.children + 1] = rb
  end
  return builder
end


---@param elem LuaGuiElement
---@param cell BlockCell
function BlockCellView.on_context_changed(elem, cell)
  local elems = KGui.get_elems(elem)

  KGui.make_bindings(elem, { model = cell })

  local rb = elems[defs.radiobutton]
  if rb then
    KGui.make_bindings(rb, {
      model = cell,
      {
        --bind_to = cell.is_checked_rbool,
        --prop_changed_handler = "state",
        gui_event_handler = { defines.events.on_gui_checked_state_changed, BlockCellView.kgui_on_state_changed }
      }
    })
  end

  KGui.make_bindings(elems[defs.choose_elem_button], {
    model = cell,
    { bind_to = cell.entity_rewq, prop_changed_handler = "elem_value", gui_event_handler = "elem_value" },
    {
      bind_to = cell.filters_r,
      prop_changed_handler = BlockCellView.kgui_filters_changed
    }
  })

  KGui.make_bindings(elems[defs.textfield], {
    model = cell,
    {
      bind_to = cell.count_rint,
      prop_changed_handler = KGui.prop_changed_handlers.kgui_to_text_numeric_handler,
      gui_event_handler = { defines.events.on_gui_text_changed, BlockCellView.kgui_on_text_changed },
    }
  })

  -- KGui.make_bindings(elems[defs.diff_label], {
  --   { bind_to = cell.diff_rint, prop_changed_handler = BlockCellView.kgui_prop_diff_changed },
  -- })
end

---@param parent LuaGuiElement
---@param is_accum boolean
---@param at_index? integer
---@return LuaGuiElement
function BlockCellView.build(parent, is_accum, at_index)
  return KGui.build(parent, build(is_accum, at_index))
end

---@param elem LuaGuiElement
---@param state boolean
function BlockCellView.check(elem, state)
  elem[defs.radiobutton].state = state
end

---@param elem LuaGuiElement
---@param filters Array<string>
function BlockCellView.kgui_filters_changed(elem, filters)
  local is_accum = GuiElemBindings.get(elem).model.is_accum
  if filters then
    elem.elem_filters = {
      { filter = "type", type = is_accum and "accumulator" or "solar-panel" },
      --{ filter = "name", name = filters, mode = "and", invert = true }
    }
  else
    elem.elem_filters = {
      { filter = "type", type = is_accum and "accumulator" or "solar-panel" }
    }
  end
end

---@param elem LuaGuiElement
---@param new_value number?
function BlockCellView.kgui_prop_diff_changed(elem, new_value)
  if new_value then
    elem.visible = true
    local color_sign = new_value > 0 and GREEN .. "](+" or RED .. "]("
    elem.caption = "[color=" .. color_sign .. new_value .. ")[/color]"
  else
    elem.visible = false
    elem.caption = nil
  end
end

---@param textfield LuaGuiElement
---@param cell BlockCell
function BlockCellView.kgui_on_text_changed(textfield, cell)
  cell.count_rint:set(tonumber(textfield.text) or 0, true)
  --cell.diff_rint:set(nil)
end

---@param event EventData.on_gui_checked_state_changed
---@param cell BlockCell
function BlockCellView.kgui_on_state_changed(event, cell)
  if event.element.state then
    cell.block:check_cell(cell)
  else
    -- Quick and dirty workaround for an event when you click on a checked radiobutton and it's state becomes uncheked(false)
    event.element.state = true
    --error("Assert failed!")
  end
end

KGui.register_from(BlockCellView)
return BlockCellView
