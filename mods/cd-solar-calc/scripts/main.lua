GREEN = "#00ff00"
RED = "#ff0000"
MT_PREFIX = "__mt_"

local CLASS_NAME = "Main"


require("global-requires")


script.on_init(function()
  Init.init_all()
end)

script.on_configuration_changed(Migrations.migrate)

script.on_event(defines.events.on_player_created, function(event)
  local player = game.get_player(event.player_index)
  if player then
    Init.init_for_player(player)
  else
    error("Player not exist!")
  end
end)

script.on_event(defines.events.on_player_removed, function(event)
  Init.remove_player(event.player_index)
end)

script.on_event({
  defines.events.on_gui_click,
  defines.events.on_gui_confirmed,
  defines.events.on_gui_elem_changed,
  defines.events.on_gui_text_changed,
  defines.events.on_gui_checked_state_changed,
  defines.events.on_gui_selection_state_changed
}, function(event)
  local element = event.element --[[@as LuaGuiElement]]
  local tags = element.tags[script.mod_name]
  if tags then
    KGui.handle_event(event, tags)
  end
end)

script.on_event(defines.events.on_gui_closed, function(event)
  if event.gui_type == defines.gui_type.custom
      and event.element
      and event.element.name == Defs.guis.main_gui then
    local player = game.get_player(event.player_index)
    if not Root.get_for_player(event.player_index).is_pinned_rbool.value then
      ---@cast player -?
      MainWindowGui.get_window_for(player).visible = false
    end
  end
end)

script.on_event(
  defines.events.on_lua_shortcut,
  function(event)
    if event.prototype_name == Defs.shortcuts.switch_main_gui then
      local player = game.get_player(event.player_index)
      if player then
        MainWindowGui.switch_gui(player)
      end
    end
  end
)

script.on_event(
  prototypes.custom_input[Defs.inputs.switch_main_gui],
  function(event)
    if event.input_name == Defs.inputs.switch_main_gui then
      local player = game.get_player(event.player_index)
      if player then
        MainWindowGui.switch_gui(player)
      end
    end
  end
)

script.on_event(defines.events.on_runtime_mod_setting_changed, function(changes)
  if changes.setting_type == "runtime-per-user" and changes.player_index and changes.setting == Defs.settings.show_mod_gui_flow_button then
    local player = game.get_player(changes.player_index)
    if player then
      Init.update_mod_gui_flow_button(player)
    end
  end
end)

script.on_event({ defines.events.on_player_selected_area, defines.events.on_player_alt_selected_area },
  ---@param event EventData.on_player_selected_area
  function(event)
    if event.item == Defs.tools.count_entities then
      local root = Root.get_for_player(event.player_index)
      root:take_count_from_selection(event)
    end
  end)

script.on_event(defines.events.on_surface_created, function(event)
  -- we can't get nil in surface_created event, probably
  local surface = game.get_surface(event.surface_index) --[[@as LuaSurface]]
  SurfaceRegistry.add_new(surface)
end)

script.on_event(defines.events.on_surface_renamed, function(event)
  SurfaceRegistry.rename_surface(event)
  for _, player_table in pairs(storage.players) do
    local root = player_table.root --[[@as RootModel]]
    for _, preset in ipairs(root.presets_r) do
      ---@cast preset PresetModel
      local surface_params = preset.surface_rsurfp.value --[[@as SurfaceParams]]
      if surface_params.name == event.old_name then
        surface_params.name = event.new_name
      end
    end
  end
end)

script.on_event(defines.events.on_surface_deleted, function(event)
  SurfaceRegistry.surface_deleted(event.surface_index)
end)

-- script.on_nth_tick(120, function (event)
--   game.print(event.tick .. ":m " .. table_size(FromGuiBindings.get_for_player(1).models))
--   game.print(event.tick .. ":p " .. table_size(FromGuiBindings.get_for_player(1).properties))
-- end)
