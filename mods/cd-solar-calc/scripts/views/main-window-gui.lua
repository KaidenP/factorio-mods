local CLASS_NAME = "MainWindowGui"

---@class MainWindowGui: BaseView
local MainWindowGui = {
  class_name = CLASS_NAME
}

---@param player_gui LuaGui
---@param binding_root RootModel
---@return LuaGuiElement
function MainWindowGui.build(player_gui, binding_root)
  local window = KGui.build(player_gui.screen, {
    add_param = {
      type = "frame",
      name = Defs.guis.main_gui,
      visible = false,
      direction = "vertical",
    },
    ---@diagnostic disable-next-line: missing-fields
    style_mods = {
      horizontal_align = "center",
      maximal_height = 600,
    },
    children = {
      {
        add_param = {
          type = "flow",
          name = Defs.guis.drag_flow,
          style = "flib_titlebar_flow",
        },
        children = {
          {
            add_param = {
              type = "label",
              caption = "Solar Calculator",
              style = "frame_title",
              ignored_by_interaction = true
            }
          },
          {
            add_param = {
              type = "empty-widget",
              style = "flib_titlebar_drag_handle",
              ignored_by_interaction = true,
            }
          },
          {
            add_param = {
              type = "sprite-button",
              name = Defs.buttons.pin_main_window_button,
              tooltip = { "cd-solar-calc-kb.pin-button" },
              sprite = Defs.sprites.pin,
              style = "frame_action_button",
            }
          },
          {
            add_param = {
              type = "sprite-button",
              name = Defs.buttons.close_window,
              tooltip = { "cd-solar-calc-kb.close-window-button" },
              sprite = "utility/close",
              style = "frame_action_button",
            }
          }
        }
      },
      {
        add_param = {
          type = "flow",
          name = Defs.guis.main_flow,
        },
        ---@diagnostic disable-next-line: missing-fields
        style_mods = {
          horizontal_spacing = 12
        },
        children = {
          {
            add_param = {
              type = "flow",
              name = Defs.guis.main_gui_left_flow,
              direction = "vertical",
            },
            ---@diagnostic disable-next-line: missing-fields
            style_mods = {
              vertical_spacing = 12,
              width = Defs.consts.left_main_flow_width
            }
          },
          {
            add_param = {
              type = "flow",
              name = Defs.guis.main_gui_right_flow,
              direction = "vertical",
            },
            ---@diagnostic disable-next-line: missing-fields
            style_mods = {
              vertical_spacing = 12,
              width = Defs.consts.right_main_flow_width
            }
          }
        }
      }
    }
  })
  local elems = KGui.get_elems(window)
  elems[Defs.guis.drag_flow].drag_target = window

  local surface_menu_elem = SurfaceMenuView.build(elems[Defs.guis.main_gui_left_flow])
  SurfaceMenuView.on_context_changed(surface_menu_elem, binding_root)

  local presets_menu_elem = PresetsMenuView.build(elems[Defs.guis.main_gui_left_flow])
  PresetsMenuView.on_context_changed(presets_menu_elem, binding_root)

  local energy_info_elem = EnergyInfoView.build(elems[Defs.guis.main_gui_right_flow])
  EnergyInfoView.on_context_changed(energy_info_elem, binding_root)

  local calc_menu_view = CalcMenuView.build(elems[Defs.guis.main_gui_right_flow])
  CalcMenuView.on_context_changed(calc_menu_view, binding_root)

  window.force_auto_center()

  KGui.make_bindings(elems[Defs.buttons.pin_main_window_button], {
    model = binding_root,
    { 
      bind_to = binding_root.is_pinned_rbool,
      prop_changed_handler = MainWindowGui.kgui_pinned_changed,
      gui_event_handler = { defines.events.on_gui_click, MainWindowGui.kgui_on_pin_button_click }
    }
  })
  KGui.make_bindings(elems[Defs.buttons.close_window], {
    model = binding_root,
    { gui_event_handler = { defines.events.on_gui_click, MainWindowGui.kgui_on_close_button_click } }
  })

  return window
end


---@param pin_btn LuaGuiElement
---@param new_pinned_value boolean
function MainWindowGui.kgui_pinned_changed(pin_btn, new_pinned_value)
  if new_pinned_value then
    -- pin
    pin_btn.style = Defs.styles.checked_pin_button
    pin_btn.sprite = Defs.sprites.checked_pin
    pin_btn.gui.player.opened = nil
  else
    -- unpin
    pin_btn.style = "frame_action_button"
    pin_btn.sprite = Defs.sprites.pin
    pin_btn.gui.player.opened = pin_btn.gui.screen[Defs.guis.main_gui]
  end
end


---@param event EventData.on_gui_click
---@param root RootModel
function MainWindowGui.kgui_on_pin_button_click(event, root)
  root.is_pinned_rbool:set(not root.is_pinned_rbool.value)
end


---@param event EventData.on_gui_click
---@param root RootModel
function MainWindowGui.kgui_on_close_button_click(event, root)
  local window = MainWindowGui.get_window_for(event.element.gui.player)
  window.visible = false
  if window.gui.player.opened == window then
    window.gui.player.opened = nil
  end
end


---@param player LuaPlayer
---@return LuaGuiElement
function MainWindowGui.ensure_gui_created_for_player(player)
  local window = MainWindowGui.get_window_for(player)
  if not window then
    window = MainWindowGui.build(player.gui, Root.get_for_player(player.index))
  end
  return window
end


---@param player LuaPlayer
function MainWindowGui.switch_gui(player)
  local window = MainWindowGui.ensure_gui_created_for_player(player)
  window.visible = not window.visible
  if not Root.get_for_player(player.index).is_pinned_rbool.value then
    player.opened = window.visible and window or nil
  end
  if window.visible then
    window.bring_to_front()
  end
end

---@param player LuaPlayer
---@return LuaGuiElement
function MainWindowGui.get_window_for(player)
  return player.gui.screen[Defs.guis.main_gui]
end

KGui.register_from(MainWindowGui)
return MainWindowGui
