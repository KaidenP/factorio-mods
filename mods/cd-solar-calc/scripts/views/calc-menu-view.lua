local CLASS_NAME = "CalcMenuView"

---@class CalcMenuView: BaseView
local CalcMenuView = {
  class_name = CLASS_NAME
}


local function build()
  ---@type GuiBuilder
  return {
    add_param = {
      type = "frame",
      name = Defs.guis.calc_menu,
      style = "inside_shallow_frame",
      direction = "vertical"
    },
    ---@diagnostic disable-next-line: missing-fields
    style_mods = {
      horizontally_stretchable = true,
      vertically_stretchable = true
    },
    children = {
      {
        add_param = {
          type = "scroll-pane",
          name = Defs.guis.blocks_scroll_pane,
          style = Defs.styles.fake_list_box,
          vertical_scroll_policy = "always",
          horizontal_scroll_policy = "never"
        }
      }
    }
  }
end

---@param parent LuaGuiElement
---@return LuaGuiElement
function CalcMenuView.build(parent)
  return KGui.build(parent, build())
end

---@param elem LuaGuiElement
---@param root RootModel
function CalcMenuView.on_context_changed(elem, root)
  local elems = KGui.get_elems(elem)

  KGui.make_bindings(elem, {
    { bind_to = root.selected_preset_for_calc_menu_r, prop_changed_handler = CalcMenuView.kgui_selected_preset_changed }
  })
end

---@param elem LuaGuiElement
---@param preset PresetModel
function CalcMenuView.kgui_selected_preset_changed(elem, preset)
  local elems = KGui.get_elems(elem)

  local blocks_scroll_pane = elems[Defs.guis.blocks_scroll_pane]

  KGui.make_bindings(blocks_scroll_pane, {
    { bind_to = preset.blocks_r, prop_changed_handler = CalcMenuView.kgui_blocks_changed }
  })
end

---@param blocks_scroll_pane LuaGuiElement
---@param event CollectionChangedEvent
function CalcMenuView.kgui_blocks_changed(blocks_scroll_pane, event)
  if event.added then
  elseif event.removed then
  else
    local children_count = #blocks_scroll_pane.children
    for i = children_count, 1, -1 do
      if event.collection[i] then
        BlockView.on_context_changed(blocks_scroll_pane.children[i], event.collection[i] --[[@as Block]])
      else
        blocks_scroll_pane.children[i].destroy() -- TODO clean related things in storage. ////But since now there is just one block id doesn't matter
      end
    end
    for i = children_count + 1, #event.collection do
      local block = event.collection[i] --[[@as Block]]
      local block_elem = BlockView.build(blocks_scroll_pane)
      BlockView.on_context_changed(block_elem, block)
    end
  end
end

KGui.register_from(CalcMenuView)
return CalcMenuView
