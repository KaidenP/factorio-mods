local CLASS_NAME = "Init"
local FnReg = require("scripts.kgui.fn-registry")

local Init = {}

---@param event EventData.on_gui_click
local function mod_gui_button_click_handler(event)
  local player = game.get_player(event.player_index)
  if player then
    MainWindowGui.switch_gui(player)
  else
    error("Player not exists!")
  end
end
FnReg.register(CLASS_NAME, "mod_gui_button_click_handler", mod_gui_button_click_handler)

---@param player LuaPlayer
function Init.update_mod_gui_flow_button(player)
  local player_settings = settings.get_player_settings(player)
  local do_show_button = player_settings[Defs.settings.show_mod_gui_flow_button].value --[[@as boolean]]

  if do_show_button then
    local flow = mod_gui.get_button_flow(player)
    if not flow[Defs.buttons.open_calc] then
      local btn = KGui.build(flow, {
        add_param = {
          type = "sprite-button",
          name = Defs.buttons.open_calc,
          style = "mod_gui_button",
          sprite = Defs.sprites.mod_gui_button,
        }
      })
      KGui.make_bindings(btn, {
        { gui_event_handler = { defines.events.on_gui_click, mod_gui_button_click_handler } }
      })
    end
  else
    if player.gui.top["mod_gui_top_frame"] or player.gui.top["mod_gui_button_flow"] then
      local mod_gui_button_flow = mod_gui.get_button_flow(player)
      local open_calc_button = mod_gui_button_flow[Defs.buttons.open_calc]
      if open_calc_button then
        KGui.destroy_elem(open_calc_button)
        --if #mod_gui_button_flow.children == 0 then
        --  mod_gui_button_flow.parent.destroy()
        --end
      end
    end
  end
end

---@param player LuaPlayer
function Init.init_for_player(player)
  local player_table = {}
  player_table.root = Root.new()
  player_table.gui_bindings = {}
  storage.players[player.index] = player_table
  Init.update_mod_gui_flow_button(player)
end

function Init.remove_player(index)
  -- QUCIK HACK, because surface_list_rslist is global and do not belong to one player
  local root = storage.players[index].root --[[@as RootModel]]
  root.surface_list_rslist:clear_subscriptions()
  -- END HACK

  storage.players[index] = nil
end

function Init.init_all()
  storage.players = {}
  SurfaceRegistry.reinit()
  for _, player in pairs(game.players) do
    Init.init_for_player(player)
  end
end

return Init
