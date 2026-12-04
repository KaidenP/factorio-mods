local CLASS_NAME = "EnergyInfoView"

---@class EnergyInfoView: BaseView
local EnergyInfoView = {
  class_name = CLASS_NAME
}

local defs = {
  info_table = "",
  raw_power_label = "",
  avg_power_label = "",
  capacity_label = "",
  desired_textfield = "",
  desired_suffix = "",
  adjust_to_entered_btn = "",
  balance_panels_btn = "",
  balance_accums_btn = ""
}
KGui.generate_defs_names(defs, CLASS_NAME)


---@return GuiBuilder
local function build()
  ---@type GuiBuilder
  return {
    add_param = {
      type = "frame",
      style = "inside_shallow_frame",
      direction = "vertical",
    },
    ---@diagnostic disable-next-line: missing-fields
    style_mods = {
      vertically_squashable = false
    },
    children = {
      {
        add_param = {
          type = "frame",
          style = "subheader_frame",
        },
        ---@diagnostic disable-next-line: missing-fields
        style_mods = {
          horizontally_stretchable = true
        },
        children = {
          {
            add_param = {
              type = "flow",
              direction = "horizontal",
            },
            children = {
              {
                add_param = {
                  type = "label",
                  style = "subheader_caption_label",
                  caption = { "cd-solar-calc-kb.energy-info-menu-header" }
                },
              }
            }
          }
        }
      },
      {
        add_param = {
          type = "table",
          name = defs.info_table,
          column_count = 3,
          draw_horizontal_lines = false,
          draw_vertical_lines = false,
          style = Defs.styles.energy_info_table,
        },
        children = {
          {
            add_param = {
              type = "label",
              style = "caption_label",
              caption = { "cd-solar-calc-kb.peak" }
            },
            ---@diagnostic disable-next-line: missing-fields
            style_mods = {
              font = "default-bold"
            },
          },
          {
            add_param = {
              type = "label",
              style = "caption_label",
              caption = { "cd-solar-calc-kb.average" }
            },
            ---@diagnostic disable-next-line: missing-fields
            style_mods = {
              font = "heading-2"
            },
          },
          {
            add_param = {
              type = "label",
              style = "caption_label",
              caption = { "cd-solar-calc-kb.capacity" }
            },
            ---@diagnostic disable-next-line: missing-fields
            style_mods = {
              font = "default-bold"
            },
          },
          {
            add_param = {
              type = "label",
              name = defs.raw_power_label,
            },
            ---@diagnostic disable-next-line: missing-fields
            style_mods = {
              font = "default-semibold"
            }
          },
          {
            add_param = {
              type = "label",
              name = defs.avg_power_label,
            },
            ---@diagnostic disable-next-line: missing-fields
            style_mods = {
              font = "default-bold"
            }
          },
          {
            add_param = {
              type = "label",
              name = defs.capacity_label,
            },
            ---@diagnostic disable-next-line: missing-fields
            style_mods = {
              font = "default-semibold"
            }
          }
        }
      },
      {
        add_param = {
          type = "line"
        }
      },
      {
        add_param = {
          type = "flow",
          direction = "horizontal",
        },
        ---@diagnostic disable-next-line: missing-fields
        style_mods = {
          top_margin = 4,
          bottom_margin = 4,
          left_padding = 8,
          right_padding = 8,
          --horizontal_spacing = 0,
          vertical_align = "center"
        },
        children = {
          {
            add_param = {
              type = "label",
              style = "bold_label",
              caption = { "cd-solar-calc-kb.desired" }
            },
            ---@diagnostic disable-next-line: missing-fields
            style_mods = {
              --left_padding = 8
            },
          },
          {
            add_param = {
              type = "textfield",
              name = defs.desired_textfield,
              numeric = true,
              allow_decimal = true
              --lose_focus_on_confirm = true,
            },
            ---@diagnostic disable-next-line: missing-fields
            style_mods = {
              width = 80
            },
          },
          {
            add_param = {
              type = "drop-down",
              name = defs.desired_suffix,
              items = Utils.get_suffixes_array("W"),
            },
            ---@diagnostic disable-next-line: missing-fields
            style_mods = {
              width = 80
            },
            ---@diagnostic disable-next-line: missing-fields
            elem_mods = {
              selected_index = 2
            }
          },
          {
            add_param = {
              type = "sprite-button",
              name = defs.adjust_to_entered_btn,
              style = "tool_button",
              tooltip = { "cd-solar-calc-kb.adjust_to_entered_button" },
              sprite = "utility/enter",
            },
          },
          {
            add_param = {
              type = "empty-widget",
              style = "flib_horizontal_pusher"
            }
          },
          {
            add_param = {
              type = "label",
              caption = { "cd-solar-calc-kb.or" }
            },
            ---@diagnostic disable-next-line: missing-fields
            style_mods = {
              --horizontally_stretchable = true
            },
          },
          {
            add_param = {
              type = "empty-widget",
              style = "flib_horizontal_pusher"
            }
          },
          {
            add_param = {
              type = "label",
              style = "bold_label",
              caption = { "cd-solar-calc-kb.balance" }
            },
            ---@diagnostic disable-next-line: missing-fields
            style_mods = {
              --left_padding = 8
            },
          },
          {
            add_param = {
              type = "sprite-button",
              name = defs.balance_panels_btn,
              tooltip = { "cd-solar-calc-kb.balance-panels-button" },
              style = "tool_button",
              sprite = Defs.sprites.solar_panel_balance,
            },
          },
          {
            add_param = {
              type = "sprite-button",
              name = defs.balance_accums_btn,
              tooltip = { "cd-solar-calc-kb.balance-accums-button" },
              style = "tool_button",
              sprite = Defs.sprites.accumulator_balance,
            },
          }
        }
      }
    },
    -- {
    --   type = "flow",
    --   style_mods = {
    --     top_margin = 4,
    --     bottom_margin = 4,
    --     vertical_align = "center"
    --   },
    --   direction = "horizontal",
    -- }
  }
end


---@param elem LuaGuiElement
---@param root RootModel
function EnergyInfoView.on_context_changed(elem, root)
  local elems = KGui.get_elems(elem)

  KGui.make_bindings(elems[defs.info_table], {
    { bind_to = root.power_info_r, prop_changed_handler = EnergyInfoView.kgui_update_energy_info_menu }
  })

  KGui.make_bindings(elems[defs.desired_textfield], {
    model = root,
    { gui_event_handler = { defines.events.on_gui_confirmed, EnergyInfoView.kgui_adjust } }
  })
  KGui.make_bindings(elems[defs.adjust_to_entered_btn], {
    model = root,
    { bind_to = root.can_adjust_rbool, prop_changed_handler = "enabled" },
    { gui_event_handler = { defines.events.on_gui_click, EnergyInfoView.kgui_adjust } }
  })

  KGui.make_bindings(elems[defs.balance_panels_btn], {
    model = root,
    { bind_to = root.can_balance_panels_rbool, prop_changed_handler = "enabled" },
    { gui_event_handler = { defines.events.on_gui_click, EnergyInfoView.kgui_on_balance_panels_btn } }
  })
  KGui.make_bindings(elems[defs.balance_accums_btn], {
    model = root,
    { bind_to = root.can_balance_accums_rbool, prop_changed_handler = "enabled" },
    { gui_event_handler = { defines.events.on_gui_click, EnergyInfoView.kgui_on_balance_accums_btn } }
  })
end


---@param event EventData.on_gui_confirmed | EventData.on_gui_click
---@param root RootModel
function EnergyInfoView.kgui_adjust(event, root)
  if event.name == defines.events.on_gui_confirmed or event.button == defines.mouse_button_type.left then
    local elems = KGui.get_elems(event.element)
    local entered_text = elems[defs.desired_textfield].text
    local multiplier = 1000 ^ (elems[defs.desired_suffix].selected_index - 1)
    root:adjust_to((tonumber(entered_text) or 0) * multiplier)
  end
end

---@param event EventData.on_gui_click
---@param root RootModel
function EnergyInfoView.kgui_on_balance_panels_btn(event, root)
  if event.button == defines.mouse_button_type.left then
    root:balance(false)
  end
end


---@param event EventData.on_gui_click
---@param root RootModel
function EnergyInfoView.kgui_on_balance_accums_btn(event, root)
  if event.button == defines.mouse_button_type.left then
    root:balance(true)
  end
end


---@param table LuaGuiElement
---@param info PowerInfo
function EnergyInfoView.kgui_update_energy_info_menu(table, info)
  local raw_power_label = table[defs.raw_power_label]
  raw_power_label.caption = Utils.prefix_number(info.peak_power, "W", 1)
  raw_power_label.tooltip = Utils.format_number_with_prefix(info.peak_power, "W", 1)

  local avg_caption = Utils.prefix_number(info.real_avg, "W", 1)
  if info.ideal_avg ~= 0 then
    local avg_percent_diff = Utils.get_percent_diff(info.real_avg, info.ideal_avg)
    if avg_percent_diff ~= "0%" and info.is_accum_limited then
      avg_caption[#avg_caption + 1] = "([color=red]" .. avg_percent_diff .. "[/color])"
    end
  end
  local avg_power_label = table[defs.avg_power_label]
  avg_power_label.caption = avg_caption
  avg_power_label.tooltip = Utils.format_number_with_prefix(info.real_avg, "W", 1)

  local accum_caption = Utils.prefix_number(info.capacity, "J", 1)
  if info.ideal_cap ~= 0 then
    local accum_percent_diff = Utils.get_percent_diff(info.capacity, info.ideal_cap)
    if accum_percent_diff ~= "0%" then
      local color = info.is_accum_limited and "red" or "green"
      accum_caption[#accum_caption + 1] = "([color=" .. color .. "]" .. accum_percent_diff .. "[/color])"
    end
  end
  local capacity_label = table[defs.capacity_label]
  capacity_label.caption = accum_caption
  capacity_label.tooltip = Utils.format_number_with_prefix(info.capacity, "J", 1)
end

---@param parent LuaGuiElement
---@return LuaGuiElement
function EnergyInfoView.build(parent)
  return KGui.build(parent, build())
end

KGui.register_from(EnergyInfoView)
return EnergyInfoView
