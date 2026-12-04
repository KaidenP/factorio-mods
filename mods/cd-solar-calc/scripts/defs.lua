local prefix = "cd_solar_calc_kb_"

local Defs = {
  ---@class DefsButtons
  buttons = {
    open_calc = "",
    close_window = "",
    pin_main_window_button = "",
    add_preset = "",
    rename_preset = "",
    remove_preset = "",
  },
  consts = {
    left_main_flow_width = 250,
    right_main_flow_width = 534
  },
  ---@class DefsGui
  guis = {
    main_gui = "",
    main_gui_left_flow = "",
    main_gui_right_flow = "",
    drag_flow = "",
    root_tag = "",
    main_flow = "",
    surface_menu = "",
    surface_selector = "",
    surface_info_table = "",
    presets_menu = "",
    presets_menu_rename_textfield = "",
    calc_menu = "",
    flex_block = "",
    block_select_as_panels = "",
    block_select_as_accums = "",
    block_name_caption = "",
    block_name_textfield = "",
    block_count_textfield = "",
    block_count_diff_label = "",
    block_lock_button = "",
    blocks_scroll_pane = "",
    block_info_label = "",
    block_delete_button = "",
  },
  settings = {
    show_mod_gui_flow_button = "",
  },
  sprites = {
    mod_gui_button = "",
    pin = "",
    checked_pin = "",
    lock = "",
    unlocked_lock = "",
    solar_panel_balance = "",
    accumulator_balance = "",
    count_from_selection = "",
  },
  shortcuts = {
    switch_main_gui = "",
  },
  styles = {
    fake_list_box = "",
    fake_list_box_item = "",
    fake_list_box_item_active = "",
    checked_pin_button = "",
    surface_info_table = "",
    energy_info_table = "",
    block_frame = "",
    frame_action_button_red = "",
    compact_block_table = "",
    block_cell_flow = "",
    stretch_textfield = "",
    block_cell_diff_label = "",
  },
  inputs = {
    switch_main_gui = "",
  },
  fonts = {
    heading_3 = ""
  },
  tools = {
    count_entities = ""
  }
}

local function create_defs(defs)
  for upkey, _ in pairs(defs) do
    local t = defs[upkey]
    local suffix = string.sub(upkey, 1, -2) .. "_"
    for key, value in pairs(t) do
      if value == "" then
        t[key] = prefix .. suffix .. key
      end
    end
  end
end

create_defs(Defs)
return Defs
