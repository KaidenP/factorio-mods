local defs = require("scripts.defs")

data:extend({
  {
    type = "bool-setting",
    name = defs.settings.show_mod_gui_flow_button,
    setting_type = "runtime-per-user",
    default_value = true,
    localised_name = { "cd-solar-calc-kb.show-mod-gui-flow-button" }
  }
})
