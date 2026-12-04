require("styles")

local defs = require("scripts.defs")
data:extend({
  {
    type = "sprite",
    name = defs.sprites.mod_gui_button,
    filename = "__cd-solar-calc__/graphics/button.png",
    priority = "extra-high-no-scale",
    flags = { "gui-icon" },
    width = 64,
    height = 64,
    scale = 1
  },
  {
    type = "sprite",
    name = defs.sprites.pin,
    filename = "__cd-solar-calc__/graphics/pin.png",
    flags = { "gui-icon" },
    width = 32,
    height = 32,
    scale = 1
  },
  {
    type = "sprite",
    name = defs.sprites.checked_pin,
    filename = "__cd-solar-calc__/graphics/pin.png",
    flags = { "gui-icon" },
    x = 32,
    width = 32,
    height = 32,
    scale = 1
  },
  {
    type = "sprite",
    name = defs.sprites.lock,
    filename = "__cd-solar-calc__/graphics/lock.png",
    flags = { "gui-icon" },
    width = 32,
    height = 32,
    scale = 1
  },
  {
    type = "sprite",
    name = defs.sprites.unlocked_lock,
    filename = "__cd-solar-calc__/graphics/lock.png",
    flags = { "gui-icon" },
    x = 32,
    width = 32,
    height = 32,
    scale = 1
  },
  {
    type = "sprite",
    name = defs.sprites.solar_panel_balance,
    filename = "__base__/graphics/icons/solar-panel.png",
    flags = { "icon" },
    mipmap_count = 4,
    width = 64,
    height = 64,
    scale = 1
  },
  {
    type = "sprite",
    name = defs.sprites.accumulator_balance,
    filename = "__base__/graphics/icons/accumulator.png",
    flags = { "icon" },
    mipmap_count = 4,
    width = 64,
    height = 64,
    scale = 1
  },
  {
    type = "sprite",
    name = defs.sprites.count_from_selection,
    filename = "__cd-solar-calc__/graphics/button.png",
    flags = { "icon" },
    mipmap_count = 4,
    width = 64,
    height = 64,
    scale = 1
  }
})

-- heading-3 from 1.1 fonts.lua
data:extend({
  {
    type = "font",
    name = defs.fonts.heading_3,
    from = "default-semibold",
    size = 14
  }
})

data:extend({
  {
    type = "custom-input",
    name = defs.inputs.switch_main_gui,
    key_sequence = "",
    action = "lua",
    localised_name = { "cd-solar-calc-kb.switch-window" }
  },
})

local type_filters = { "solar-panel", "accumulator" }
data:extend({
  {
    type = "selection-tool",
    name = defs.tools.count_entities,
    stack_size = 1,
    hidden = true,
    flags = { "only-in-cursor", "not-stackable" },
    icon = "__cd-solar-calc__/graphics/button.png",
    select = {
      border_color = { r = 1, g = 1 },
      mode = { "buildable-type" },
      cursor_box_type = "entity",
      entity_type_filters = type_filters,
    },
    alt_select = {
      border_color = { r = 1, g = 1 },
      mode = { "buildable-type" },
      cursor_box_type = "entity",
      entity_type_filters = type_filters,
    }
  }
})

data:extend({
  {
    type = "shortcut",
    name = defs.shortcuts.switch_main_gui,
    action = "lua",
    icon = "__cd-solar-calc__/graphics/button.png",
    small_icon = "__cd-solar-calc__/graphics/button.png",
    localised_name = { "", "Solar Calculator" },
    associated_control_input = defs.inputs.switch_main_gui
  }
})
