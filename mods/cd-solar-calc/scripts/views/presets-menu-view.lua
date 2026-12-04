local CLASS_NAME = "PresetsMenuView"

---@class PresetsMeniView: BaseView
local PresetsMenuView = {
  class_name = CLASS_NAME
}

local defs = {
  add_preset = "",
  rename_preset = "",
  copy_preset = "",
  remove_preset = "",
  pusher = "",
  count_from_selection = "",
  rename_textfield = "",
  confirm_rename = "",
  cancel_rename = "",
  presets_scroll_pane = "",
}
KGui.generate_defs_names(defs, CLASS_NAME)

local function build()
  ---@type GuiBuilder
  return {
    add_param = {
      type = "frame",
      name = Defs.guis.presets_menu,
      style = "inside_deep_frame",
    },
    ---@diagnostic disable-next-line: missing-fields
    style_mods = {
      vertically_stretchable = true,
    },
    children = {
      {
        add_param = {
          type = "flow",
          direction = "vertical",
        },
        ---@diagnostic disable-next-line: missing-fields
        style_mods = {
          vertical_spacing = 0,
          vertically_stretchable = true,
        },
        children = {
          {
            add_param = {
              type = "frame",
              style = "subheader_frame"
            },
            children = {
              {
                add_param = {
                  type = "flow",
                  direction = "horizontal",
                },
                ---@diagnostic disable-next-line: missing-fields
                style_mods = {
                  horizontally_stretchable = true
                },
                children = {
                  {
                    add_param = {
                      type = "sprite-button",
                      name = defs.add_preset,
                      tooltip = { "cd-solar-calc-kb.add-preset" },
                      sprite = "utility/add",
                      style = "flib_tool_button_light_green",
                    }
                  },
                  {
                    add_param = {
                      type = "sprite-button",
                      name = defs.rename_preset,
                      tooltip = { "cd-solar-calc-kb.rename-preset" },
                      sprite = "utility/rename_icon",
                      style = "tool_button",
                    }
                  },
                  {
                    add_param = {
                      type = "sprite-button",
                      name = defs.copy_preset,
                      tooltip = { "cd-solar-calc-kb.clone-preset" },
                      sprite = "utility/clone",
                      style = "tool_button",
                    }
                  },
                  {
                    add_param = {
                      type = "sprite-button",
                      name = defs.remove_preset,
                      tooltip = { "cd-solar-calc-kb.remove-preset" },
                      style = "tool_button_red",
                      sprite = "utility/trash",
                    }
                  },
                  {
                    add_param = {
                      type = "empty-widget",
                      name = defs.pusher,
                      style = "flib_horizontal_pusher"
                    }
                  },
                  {
                    add_param = {
                      type = "sprite-button",
                      name = defs.count_from_selection,
                      tooltip = { "cd-solar-calc-kb.count-from-selection-tooltip" },
                      style = "tool_button",
                      sprite = Defs.sprites.count_from_selection
                    }
                  },
                  {
                    add_param = {
                      type = "textfield",
                      name = defs.rename_textfield,
                      style = Defs.styles.stretch_textfield,
                    },
                    ---@diagnostic disable-next-line: missing-fields
                    elem_mods = {
                      visible = false
                    }
                  },
                  {
                    add_param = {
                      type = "sprite-button",
                      name = defs.confirm_rename,
                      style = "flib_tool_button_light_green",
                      sprite = "utility/enter",
                      tooltip = { "cd-solar-calc-kb.confirm-rename" },
                    },
                    ---@diagnostic disable-next-line: missing-fields
                    elem_mods = {
                      visible = false
                    }
                  },
                  {
                    add_param = {
                      type = "sprite-button",
                      name = defs.cancel_rename,
                      style = "tool_button_red",
                      sprite = "utility/close_black",
                      tooltip = { "cd-solar-calc-kb.cancel-rename" },
                    },
                    ---@diagnostic disable-next-line: missing-fields
                    elem_mods = {
                      visible = false
                    }
                  }
                }
              }
            },
          },
          {
            add_param = {
              type = "scroll-pane",
              name = defs.presets_scroll_pane,
              style = Defs.styles.fake_list_box,
              horizontal_scroll_policy = "never",
              vertical_scroll_policy = "auto" -- -and-reserve-space
            }
          }
        }
      }
    }
  }
end


---@param parent LuaGuiElement
---@return LuaGuiElement
function PresetsMenuView.build(parent)
  return KGui.build(parent, build())
end

---@param elem LuaGuiElement
---@param root RootModel
function PresetsMenuView.on_context_changed(elem, root)
  local elems = KGui.get_elems(elem)

  KGui.make_bindings(elems[defs.add_preset], {
    model = root,
    { gui_event_handler = { defines.events.on_gui_click, PresetsMenuView.kgui_on_add_preset_btn } }
  })

  KGui.make_bindings(elems[defs.remove_preset], {
    model = root,
    { gui_event_handler = { defines.events.on_gui_click, PresetsMenuView.kgui_on_rm_preset_btn } },
    { bind_to = root.can_remove_preset_rbool, prop_changed_handler = "enabled" }
  })

  KGui.make_bindings(elems[defs.rename_preset], {
    model = root,
    { gui_event_handler = { defines.events.on_gui_click, PresetsMenuView.kgui_rename_preset_start } }
  })

  KGui.make_bindings(elems[defs.copy_preset], {
    model = root,
    { gui_event_handler = { defines.events.on_gui_click, PresetsMenuView.kgui_copy_preset } }
  })

  KGui.make_bindings(elems[defs.count_from_selection], {
    { gui_event_handler = { defines.events.on_gui_click, PresetsMenuView.kgui_on_count_from_selection_btn } }
  })

  KGui.make_bindings(elems[defs.rename_textfield], {
    model = root,
    { gui_event_handler = { defines.events.on_gui_confirmed, PresetsMenuView.kgui_confirm_rename } }
  })

  KGui.make_bindings(elems[defs.confirm_rename], {
    model = root,
    { gui_event_handler = { defines.events.on_gui_click, PresetsMenuView.kgui_confirm_rename } }
  })

  KGui.make_bindings(elems[defs.cancel_rename], {
    model = root,
    { gui_event_handler = { defines.events.on_gui_click, PresetsMenuView.kgui_cancel_rename } }
  })

  KGui.make_bindings(elems[defs.presets_scroll_pane], {
    { bind_to = root.presets_r, prop_changed_handler = PresetsMenuView.kgui_presets_changed },
    { bind_to = root.selected_preset_r, prop_changed_handler = PresetsMenuView.kgui_selected_preset_changed }
  })
end

---@param event EventData.on_gui_click
---@param root RootModel
function PresetsMenuView.kgui_on_add_preset_btn(event, root)
  if event.button == defines.mouse_button_type.left then
    local player = game.get_player(event.player_index) --[[@as LuaPlayer]]
    root:add_preset(SurfaceRegistry.get_params_for_surface(player.surface.name))
  end
end

---@param event EventData.on_gui_click
---@param root RootModel
function PresetsMenuView.kgui_on_rm_preset_btn(event, root)
  if event.button == defines.mouse_button_type.left then
    root:remove_preset(root.selected_preset_r.value --[[@as PresetModel]])
  end
end

---@param elems table<string, LuaGuiElement>
---@param renaming boolean
local function set_visibility_in_header(elems, renaming)
  local not_renaming = not renaming
  elems[defs.add_preset].visible = not_renaming
  elems[defs.rename_preset].visible = not_renaming
  elems[defs.copy_preset].visible = not_renaming
  elems[defs.remove_preset].visible = not_renaming
  elems[defs.count_from_selection].visible = not_renaming
  elems[defs.pusher].visible = not_renaming

  elems[defs.rename_textfield].visible = renaming
  elems[defs.confirm_rename].visible = renaming
  elems[defs.cancel_rename].visible = renaming
end

---@param event EventData.on_gui_click
function PresetsMenuView.kgui_on_count_from_selection_btn(event)
  local player = game.get_player(event.player_index)
  if player then
    if player.clear_cursor() then
      player.cursor_stack.set_stack({ name = Defs.tools.count_entities })
    end
  end
end

---@param event EventData.on_gui_click
---@param root RootModel
function PresetsMenuView.kgui_rename_preset_start(event, root)
  if event.button == defines.mouse_button_type.left then
    local elems = KGui.get_elems(event.element)
    local selected_preset = root.selected_preset_r.value --[[@as PresetModel]]
    local textfield = elems[defs.rename_textfield]
    textfield.text = selected_preset.name_rstr.value --[[@as string]]
    set_visibility_in_header(elems, true)
    textfield.focus()
    textfield.select_all()
  end
end

---@param event EventData.on_gui_click
---@param root RootModel
function PresetsMenuView.kgui_copy_preset(event, root)
  if event.button == defines.mouse_button_type.left then
    local preset = root.selected_preset_r.value --[[@as PresetModel]]
    root:copy_preset(preset)
  end
end

---@param event EventData.on_gui_click | EventData.on_gui_confirmed
---@param root RootModel
function PresetsMenuView.kgui_confirm_rename(event, root)
  if event.name == defines.events.on_gui_confirmed or event.button == defines.mouse_button_type.left then
    local elems = KGui.get_elems(event.element)
    local selected_preset = root.selected_preset_r.value --[[@as PresetModel]]
    selected_preset.name_rstr:set(elems[defs.rename_textfield].text)
    set_visibility_in_header(elems, false)
  end
end

---@param elems table<string, LuaGuiElement>
local function cancel_rename(elems)
  set_visibility_in_header(elems, false)
end

---@param event EventData.on_gui_click
function PresetsMenuView.kgui_cancel_rename(event)
  if event.button == defines.mouse_button_type.left then
    local elems = KGui.get_elems(event.element)
    cancel_rename(elems)
  end
end

---@param event EventData.on_gui_click
---@param preset PresetModel
function PresetsMenuView.kgui_on_preset_btn(event, preset)
  if event.button == defines.mouse_button_type.left then
    local root = preset.root
    if root.selected_preset_r.value ~= preset then
      cancel_rename(KGui.get_elems(event.element))
    end

    root.selected_preset_r:set(preset)
  end
end

---@type LuaGuiElement.add_param
local scroll_pane_item_builder = {
  type = "button",
  style = Defs.styles.fake_list_box_item,
  caption = nil,
  index = nil
}

---@param scroll_pane_elem LuaGuiElement
---@param event CollectionChangedEvent
function PresetsMenuView.kgui_presets_changed(scroll_pane_elem, event)
  if event.added then
    local added = event.added --[[@as PresetModel]]
    scroll_pane_item_builder.index = event.at_index
    local item = scroll_pane_elem.add(scroll_pane_item_builder)
    KGui.make_bindings(item, {
      model = added,
      { gui_event_handler = { defines.events.on_gui_click, PresetsMenuView.kgui_on_preset_btn } },
      { bind_to = added.name_rstr, prop_changed_handler = "caption" }
    })
  elseif event.removed then
    KGui.destroy_elem(scroll_pane_elem.children[event.at_index])
  else
    scroll_pane_elem.clear() -- TODO clean related things in storage
    scroll_pane_item_builder.index = nil
    for i = 1, #event.collection do
      local preset = event.collection[i] --[[@as PresetModel]]
      local item = scroll_pane_elem.add(scroll_pane_item_builder)
      KGui.make_bindings(item, {
        model = preset,
        { gui_event_handler = { defines.events.on_gui_click, PresetsMenuView.kgui_on_preset_btn } },
        { bind_to = preset.name_rstr, prop_changed_handler = "caption" }
      })
    end
  end
end

---@param scroll_pane_elem LuaGuiElement
---@param preset PresetModel
function PresetsMenuView.kgui_selected_preset_changed(scroll_pane_elem, preset)
  for _, scroll_pane_item in pairs(scroll_pane_elem.children) do
    local model = GuiElemBindings.get(scroll_pane_item).model
    if model == preset then
      scroll_pane_item.style = Defs.styles.fake_list_box_item_active
    else
      scroll_pane_item.style = Defs.styles.fake_list_box_item
    end
  end
end

KGui.register_from(PresetsMenuView)
return PresetsMenuView
