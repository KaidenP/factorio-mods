local CLASS_NAME = "BlockGui"

---@class BlockView: BaseView
local BlockView = {
  class_name = CLASS_NAME
}

local defs = {
  left_flow = "",
  right_flow = ""
}
KGui.generate_defs_names(defs, CLASS_NAME)


---@param is_flex boolean
---@return GuiBuilder
local function build(is_flex)
  ---@type GuiBuilder
  return {
    add_param = {
      type = "flow",
      direction = "horizontal",
    },
    ---@diagnostic disable-next-line: missing-fields
    style_mods = {
      horizontal_spacing = 8
    },
    children = {
      {
        add_param = {
          type = "frame",
          name = defs.left_flow,
          style = "inside_shallow_frame_with_padding",
          direction = "vertical"
        },
        ---@diagnostic disable-next-line: missing-fields
        style_mods = {
          --width = (Defs.consts.right_main_flow_width - 48) / 2,
          vertically_stretchable = true
        }
      },
      {
        add_param = {
          type = "frame",
          name = defs.right_flow,
          style = "inside_shallow_frame_with_padding",
          direction = "vertical"
        },
        ---@diagnostic disable-next-line: missing-fields
        style_mods = {
          --width = (Defs.consts.right_main_flow_width - 48) / 2,
          vertically_stretchable = true
        }
      }
    }
  }
end

---@param block_elem LuaGuiElement
---@param block Block
function BlockView.on_context_changed(block_elem, block)
  local elems = KGui.get_elems(block_elem)

  KGui.make_bindings(elems[defs.left_flow], {
    { bind_to = block.panels_rcells, prop_changed_handler = BlockView.kgui_on_collection_changed },
    { bind_to = block.selected_panel_cell_r, prop_changed_handler = BlockView.kgui_on_selected_cell_changed },
  })
  KGui.make_bindings(elems[defs.right_flow], {
    { bind_to = block.accums_rcells, prop_changed_handler = BlockView.kgui_on_collection_changed },
    { bind_to = block.selected_accum_cell_r, prop_changed_handler = BlockView.kgui_on_selected_cell_changed },
  })
end

---@param parent LuaGuiElement
---@return LuaGuiElement
function BlockView.build(parent)
  return KGui.build(parent, build(true))
end

---@param block_flow_elem LuaGuiElement
---@param event CollectionChangedEvent
function BlockView.kgui_on_collection_changed(block_flow_elem, event)
  if event.added then
    local cell_elem = BlockCellView.build(block_flow_elem, event.added.is_accum, event.at_index)
    BlockCellView.on_context_changed(cell_elem, event.added --[[@as BlockCell]])
  elseif event.removed then
    KGui.destroy_elem(block_flow_elem.children[event.at_index])
  else
    local children_count = #block_flow_elem.children
    for i = children_count, 1, -1 do
      if event.collection[i] then
        BlockCellView.on_context_changed(block_flow_elem.children[i], event.collection[i] --[[@as BlockCell]])
      else
        KGui.destroy_elem(block_flow_elem.children[i])
      end
    end
    for i = children_count + 1, #event.collection do
      local cell = event.collection[i] --[[@as BlockCell]]
      local cell_elem = BlockCellView.build(block_flow_elem, cell.is_accum)
      BlockCellView.on_context_changed(cell_elem, cell)
    end
  end
end

---@param block_flow_elem LuaGuiElement
---@param cell BlockCell
function BlockView.kgui_on_selected_cell_changed(block_flow_elem, cell)
  for _, block_cell_view in pairs(block_flow_elem.children) do
    local model = GuiElemBindings.get(block_cell_view).model
    BlockCellView.check(block_cell_view, model == cell)
  end
end

KGui.register_from(BlockView)
return BlockView
