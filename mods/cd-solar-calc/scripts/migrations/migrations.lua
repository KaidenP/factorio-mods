local Migrations = {}

---@class (exact) ModVer
---@field major number
---@field minor number
---@field patch number

---@param str string
---@return ModVer
local function get_version(str)
  local major, minor, patch = string.match(str, "(%d+)%.(%d+)%.(%d+)")
  local err_msg = "Error while parsing version"
  return {
    major = tonumber(major) or error(err_msg),
    minor = tonumber(minor) or error(err_msg),
    patch = tonumber(patch) or error(err_msg)
  }
end

local function check_for_removed_players()
  for i, player in ipairs(storage.players) do
    if not game.get_player(i) then
      Init.remove_player(i)
    end
  end
end

---@param table table|nil
local function clear_table(table)
  if table then
    for k, _ in pairs(table) do
      table[k] = nil
    end
  end
end

local function full_reset()
  clear_table(storage)
  for name, player in pairs(game.players) do
    -- Legacy window from pre-0.5 builds of the original solar-calc mod.
    -- Guard against nil in case this fork's saves never had it.
    local legacy_window = player.gui.screen["kaktusbot-sc-main-gui"]
    if legacy_window then
      legacy_window.destroy()
    end
    if player.gui.top["mod_gui_top_frame"] or player.gui.top["mod_gui_button_flow"] then
      local mod_gui_flow = mod_gui.get_button_flow(player)
      if mod_gui_flow["kaktusbot-sc-open-calc-button"] then
        mod_gui_flow["kaktusbot-sc-open-calc-button"].destroy()
      end
    end
  end

  Init.init_all()
end

local function reset_gui()
  for name, player in pairs(game.players) do
    local window = MainWindowGui.get_window_for(player)
    if window then
      KGui.destroy_elem(window)
    end
  end
end

---@param event ConfigurationChangedData
function Migrations.migrate(event)
  local should_reset_gui = false
  if event.old_version then
    local old_game_ver = get_version(event.old_version)
    local new_game_ver = get_version(event.new_version)
    if new_game_ver.major == 2 and old_game_ver.major < 2 then
      for _, player in pairs(game.players) do
        -- mod_gui style changed from quickbar_window_frame to slot_window_frame in 1.1 -> 2.0
        if player.gui.top["mod_gui_top_frame"] then
          player.gui.top["mod_gui_top_frame"].style = "slot_window_frame"
        end
      end
    end
    -- The defines.events.on_X numeric codes could change between factorio versions, so recreate the gui
    should_reset_gui = true
  end

  local my_mod_changes = event.mod_changes[script.mod_name]
  if my_mod_changes and my_mod_changes.new_version then
    if my_mod_changes.old_version then
      local old_mod_ver = get_version(my_mod_changes.old_version)
      if old_mod_ver.major == 0 and old_mod_ver.minor < 5 then
        full_reset()
        should_reset_gui = false
      end
      if old_mod_ver.major == 0 and old_mod_ver.minor == 5 and old_mod_ver.patch <= 52 then
        should_reset_gui = true
      end
    end
  end

  if should_reset_gui then
    reset_gui()
  end

  -- In case we lost on_player_removed event, see https://mods.factorio.com/mod/solar-calc/discussion/6726916d9e73c948135fdfe8
  check_for_removed_players()

  SurfaceRegistry.reinit()
end

return Migrations
