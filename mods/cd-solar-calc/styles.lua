local defs = require("scripts.defs")

local gui_style = data.raw["gui-style"].default

gui_style[defs.styles.block_frame] = {
  type = "frame_style",

  --parent = "inner_frame_in_outer_frame",

  -- Direct copy from 1.1 styles.lua
  graphical_set =
  {
    base = { position = { 0, 0 }, corner_size = 8 }
    -- no shadow in inner frame as it is managed by outer frame
    -- this is to avoid shows of frames that are touching to interact
  },


  top_margin = 2,
  horizontally_stretchable = "on",
  vertically_stretchable = "off"
}

gui_style[defs.styles.fake_list_box] = {
  type = "scroll_pane_style",
  parent = "list_box_scroll_pane",
  padding = 0,
  horizontally_stretchable = "on",
  vertically_stretchable = "stretch_and_expand",
  vertical_flow_style = {
    type = "vertical_flow_style",
    vertical_spacing = 0,
  }
}

gui_style[defs.styles.frame_action_button_red] = {
  type = "button_style",
  parent = "button",
  padding = 0,
  default_graphical_set = {
    base = { position = { 136, 17 }, corner_size = 8 },
    shadow = { position = { 440, 24 }, corner_size = 8, draw_type = "outer" }
  },
  hovered_graphical_set = {
    base = { position = { 170, 17 }, corner_size = 8 },
    shadow = { position = { 440, 24 }, corner_size = 8, draw_type = "outer" },
    glow = default_glow(default_glow_color, 0.5)
  },
  clicked_graphical_set = {
    base = { position = { 187, 17 }, corner_size = 8 },
    shadow = { position = { 440, 24 }, corner_size = 8, draw_type = "outer" }
  },
  disabled_graphical_set = {
    base = { position = { 153, 17 }, corner_size = 8 },
    shadow = { position = { 440, 24 }, corner_size = 8, draw_type = "outer" }
  },
  size = 24,
  left_click_sound = { { filename = "__core__/sound/gui-tool-button.ogg", volume = 1 } }
}

gui_style[defs.styles.checked_pin_button] =
{
  type = "button_style",
  parent = "frame_action_button",
  default_graphical_set = {
    base = { position = { 51, 17 }, corner_size = 8 },
    shadow = { position = { 440, 24 }, corner_size = 8, draw_type = "outer" },
  }
}

gui_style[defs.styles.fake_list_box_item] = {
  type = "button_style",
  parent = "list_box_item",
  horizontally_stretchable = "on",
  left_padding = 8,
  padding = 0
}

gui_style[defs.styles.fake_list_box_item_active] =
{
  type = "button_style",
  parent = defs.styles.fake_list_box_item,
  default_graphical_set = { position = { 51, 17 }, corner_size = 8 },
  default_font_color = { 0, 0, 0 }
}

gui_style[defs.styles.surface_info_table] =
{
  type = "table_style",
  padding = 10,
  cell_padding = 0,
  vertical_spacing = 0,
  horizontal_spacing = 0,
  column_alignments =
  {
    { column = 1, alignment = "left" },
    { column = 2, alignment = "right" }
  }
}

local column_width = (defs.consts.right_main_flow_width - 48 - 1) / 4
gui_style[defs.styles.compact_block_table] = {
  type = "table_style",
  padding = 0,
  margin = 0,
  vertical_spacing = 0,
  horizontal_spacing = 0,
  column_alignments = {
    { column = 1, alignment = "left" },
    { column = 2, alignment = "left" }
  },
  column_widths = {
    { column = 1, minimal_width = column_width },
    { column = 2, minimal_width = column_width },
    { column = 3, minimal_width = column_width },
  }
}

column_width = (defs.consts.right_main_flow_width - 24) / 3
gui_style[defs.styles.energy_info_table] = {
  type = "table_style",
  parent = "bordered_table",
  top_margin = 4,
  bottom_margin = 2,
  left_margin = 4,
  right_margin = 4,
  cell_padding = 0,
  vertical_spacing = 0,
  horizontal_spacing = 0,
  column_alignments = {
    { column = 1, alignment = "center" },
    { column = 2, alignment = "center" },
    { column = 3, alignment = "center" }
  },
  column_widths = {
    { column = 1, minimal_width = column_width },
    { column = 2, minimal_width = column_width },
    { column = 3, minimal_width = column_width },
  }
}

gui_style[defs.styles.block_cell_flow] = {
  type = "horizontal_flow_style",
  vertical_align = "center",
  horizontally_stretchable = "on"
}

gui_style[defs.styles.block_cell_diff_label] = {
  type = "label_style",
  maximal_width = 80,
  font = "default-bold"
}

gui_style[defs.styles.stretch_textfield] = {
  type = "textbox_style",
  maximal_width = 0,
  minimal_width = 0,
  natural_width = 0,
  font = "default-semibold",
  horizontally_stretchable = "on"
}
