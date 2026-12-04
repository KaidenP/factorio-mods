local CLASS_NAME = "SurfaceMenuView"

---@class SurfaceMenuView: BaseView
local SurfaceMenuView = {
  class_name = CLASS_NAME
}

local defs = {
  day_length_label = "",
  multiplier_label = "",
}
KGui.generate_defs_names(defs, CLASS_NAME)

local function build()
  ---@type GuiBuilder
  return
  {
    add_param = {
      type = "frame",
      name = Defs.guis.surface_menu,
      style = "inside_shallow_frame",
      direction = "vertical",
    },
    ---@diagnostic disable-next-line: missing-fields
    style_mods = {
      horizontally_stretchable = true,
      vertically_squashable = false
    },
    children = {
      {
        add_param = {
          type = "frame",
          style = "subheader_frame",
          direction = "horizontal"
        },
        ---@diagnostic disable-next-line: missing-fields
        style_mods = {
          horizontally_stretchable = true
        },
        children = {
          {
            add_param = {
              type = "label",
              style = "subheader_caption_label",
              caption = { "cd-solar-calc-kb.surface" }
            }
          },
          {
            add_param = {
              type = "drop-down",
              name = Defs.guis.surface_selector
            },
            ---@diagnostic disable-next-line: missing-fields
            style_mods = {
              horizontally_stretchable = true
            },
            actions = {
              --on_click = { class = SURFACE_MENU, method = "update_surface_list", elem = Defs.guis.surface_menu },
              --on_selection_state_changed = { class = SURFACE_MENU, method = "on_surface_changed", elem = Defs.guis.surface_menu }
            }
          }
        }
      },
      {
        add_param = {
          type = "table",
          name = Defs.guis.surface_info_table,
          column_count = 2,
          style = Defs.styles.surface_info_table,
        },
        children = {
          {
            add_param = {
              type = "label",
              caption = { "cd-solar-calc-kb.day" },
            },
            ---@diagnostic disable-next-line: missing-fields
            style_mods = {
              font = Defs.fonts.heading_3,
              bottom_padding = 2,
              --horizontally_stretchable = true
            }
          },
          {
            add_param = {
              type = "label",
              name = defs.day_length_label,
            },
            ---@diagnostic disable-next-line: missing-fields
            style_mods = {
              font = "default-large-bold",
              bottom_padding = 2,
              horizontally_stretchable = true
            }
          },

          {
            add_param = {
              type = "label",
              caption = { "cd-solar-calc-kb.solar-power-multiplier" },
              tooltip = { "cd-solar-calc-kb.solar-power-multiplier-tooltip" }
            },
            ---@diagnostic disable-next-line: missing-fields
            style_mods = {
              font = Defs.fonts.heading_3,
              bottom_padding = 2,
              --horizontally_stretchable = true
            }
          },
          {
            add_param = {
              type = "label",
              name = defs.multiplier_label,
            },
            ---@diagnostic disable-next-line: missing-fields
            style_mods = {
              font = "default-large-bold",
              bottom_padding = 2,
              horizontally_stretchable = true
            }
          }
        }
      }
    }
  }
end


---@param parent LuaGuiElement
---@return LuaGuiElement
function SurfaceMenuView.build(parent)
  return KGui.build(parent, build())
end


---@param elem LuaGuiElement
---@param selected_preset PresetModel
function SurfaceMenuView.kgui_selected_preset_changed(elem, selected_preset)
  local elems = KGui.get_elems(elem)
  local surface_selector = elems[Defs.guis.surface_selector]
  local surface_info_table = elems[Defs.guis.surface_info_table]

  selected_preset.root.surface_list_rslist:unbind_gui_elem() -- TODO SUPER DIRTY HACK
  KGui.make_bindings(surface_selector, {
    model = selected_preset,
    { bind_to = selected_preset.root.surface_list_rslist, prop_changed_handler = SurfaceMenuView.kgui_update_dropdown_entries },
    {
      bind_to = selected_preset.surface_rsurfp,
      prop_changed_handler = SurfaceMenuView.kgui_update_selected_dropdown_item,
      gui_event_handler = { defines.events.on_gui_selection_state_changed, SurfaceMenuView.kgui_on_dropdown_selection_changed }
    }
  })

  KGui.make_bindings(surface_info_table, {
    { bind_to = selected_preset.surface_for_info_table_rsurfp, prop_changed_handler = SurfaceMenuView.kgui_update_surface_menu }
  })
end


---@param elem LuaGuiElement
---@param root RootModel
function SurfaceMenuView.on_context_changed(elem, root)
  KGui.make_bindings(elem, {
    { bind_to = root.selected_preset_for_surface_menu_r, prop_changed_handler = SurfaceMenuView.kgui_selected_preset_changed }
  })
end


---@param dropdown LuaGuiElement
---@param surface_name string?
local function select_item_by_name(dropdown, surface_name)
  dropdown.selected_index = 0
  if surface_name then
    for k, v in pairs(dropdown.items) do
      if surface_name == v then
        dropdown.selected_index = k
        break
      end
    end
  end
end


---@param dropdown LuaGuiElement
---@param surface_list Array<string>
function SurfaceMenuView.kgui_update_dropdown_entries(dropdown, surface_list)
  local surface_name = nil
  if dropdown.selected_index ~= 0 then
    surface_name = dropdown.get_item(dropdown.selected_index) --[[@as string]]
  end
  dropdown.items = surface_list
  select_item_by_name(dropdown, surface_name)
end


---@param dropdown LuaGuiElement
---@param surface_params SurfaceParams
function SurfaceMenuView.kgui_update_selected_dropdown_item(dropdown, surface_params)
  local surface_name = surface_params.name
  select_item_by_name(dropdown, surface_name)
end


---@param event EventData.on_gui_selection_state_changed
---@param preset PresetModel
function SurfaceMenuView.kgui_on_dropdown_selection_changed(event, preset)
  local dropdown = event.element
  local surface_name = dropdown.get_item(dropdown.selected_index) --[[@as string]]
  local new_surface_params = SurfaceRegistry.get_params_for_surface(surface_name)
  preset.surface_rsurfp:set(new_surface_params)
end


---@param table LuaGuiElement
---@param surface_params SurfaceParams
function SurfaceMenuView.kgui_update_surface_menu(table, surface_params)
  local multiplier_label = table[defs.multiplier_label]
  multiplier_label.caption = { "format-percent", Utils.round(surface_params.real_solar_power * 100, 2) }
  multiplier_label.tooltip = { "cd-solar-calc-kb.avg-to-peak-tooltip", Utils.round(surface_params.avg_to_peak_ratio, 2),
    Utils.round(surface_params.cap_to_peak_ratio, 2) }

  local day_label = table[defs.day_length_label]

  if surface_params.is_frozen_daytime then
    day_label.caption = "∞"
    day_label.tooltip = nil
  else
    local ticks_per_day = surface_params.ticks_per_day
    local day_len = surface_params.day_len
    local sunset_len = surface_params.sunset_len
    local night_len = surface_params.night_len
    local sunrise_len = surface_params.sunrise_len
    day_label.caption = Utils.ticks_to_minutes_seconds(ticks_per_day)
    day_label.tooltip = {
      "",
      { "cd-solar-calc-kb.day" },
      " ",
      Utils.ticks_to_minutes_seconds(ticks_per_day),
      " (",
      { "time-symbol-seconds-short", Utils.ticks_to_seconds(ticks_per_day) },
      ")\n",
      {
        "cd-solar-calc-kb.daytime",
        Utils.ticks_to_minutes_seconds(day_len),
        { "time-symbol-seconds-short", Utils.ticks_to_seconds(day_len) }
      },
      "\n",
      {
        "cd-solar-calc-kb.sunset",
        Utils.ticks_to_minutes_seconds(sunset_len),
        { "time-symbol-seconds-short", Utils.ticks_to_seconds(sunset_len) }
      },
      "\n",
      {
        "cd-solar-calc-kb.night",
        Utils.ticks_to_minutes_seconds(night_len),
        { "time-symbol-seconds-short", Utils.ticks_to_seconds(night_len) }
      },
      "\n",
      {
        "cd-solar-calc-kb.sunrise",
        Utils.ticks_to_minutes_seconds(sunrise_len),
        { "time-symbol-seconds-short", Utils.ticks_to_seconds(sunrise_len) }
      },
    }
  end
end

KGui.register_from(SurfaceMenuView)
return SurfaceMenuView
