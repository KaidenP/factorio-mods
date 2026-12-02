-- control.lua — control stage (runtime) for the "DataDumper" scenario.
--
-- When the scenario starts it writes a JSON dump of the game's runtime
-- prototype data (plus a little game metadata) to Factorio's "script-output"
-- folder:
--
--   script-output/cd-datadumper/dump.json
--
-- The dump is generated once on init and can be regenerated at any time from
-- the in-game console with `/dump-data`.

local MOD_NAME = "cd-datadumper"
local OUTPUT_PATH = MOD_NAME .. "/dump.json"

-- Prototype graphs can nest; cap recursion so a pathological value can't hang
-- the serialiser.
local MAX_DEPTH = 8

-- ---------------------------------------------------------------------------
-- Normalisation
--
-- Factorio's runtime prototype objects (LuaItemPrototype, LuaRecipePrototype,
-- ...) are userdata, not plain Lua tables, so they can't be handed directly to
-- helpers.table_to_json. `normalize` walks a value and produces a plain table
-- containing only JSON-friendly values (strings, numbers, booleans and nested
-- tables). Object references (LuaPrototype, LuaItemGroup, ...) are reduced to
-- their `name` (or `object_name`/tostring fallback).
-- ---------------------------------------------------------------------------

local function object_repr(v)
  if v == nil then
    return nil
  end

  local ok, name = pcall(function() return v.name end)
  if ok and name ~= nil then
    return name
  end

  local ok2, object_name = pcall(function() return v.object_name end)
  if ok2 and object_name ~= nil then
    return object_name
  end

  local ok3, s = pcall(tostring, v)
  if ok3 then
    return s
  end

  return nil
end

local function normalize(v, depth)
  depth = depth or 0
  if v == nil or depth > MAX_DEPTH then
    return nil
  end

  local tv = type(v)
  if tv == "string" or tv == "number" or tv == "boolean" then
    return v
  end

  if tv == "table" then
    local out = {}
    local ok = pcall(function()
      for k, val in pairs(v) do
        local nk = normalize(k, depth + 1)
        if nk == nil then
          nk = tostring(k)
        end
        if type(nk) == "string" or type(nk) == "number" then
          out[nk] = normalize(val, depth + 1)
        end
      end
    end)

    if ok then
      return out
    end

    -- Not iterable as a plain table (e.g. a struct exposed as userdata).
    return object_repr(v)
  end

  -- userdata / function / anything else.
  return object_repr(v)
end

-- ---------------------------------------------------------------------------
-- Prototype extraction
--
-- Every prototype gets the shared base fields. Type-specific fields (from the
-- Lua*Prototype runtime API) are layered on top so the most useful values are
-- included. The complete raw definitions are already available in
-- data-raw.json, written at the data stage.
-- ---------------------------------------------------------------------------

local BASE_FIELDS = {
  "type", "name", "order",
  "localised_name", "localised_description", "factoriopedia_description",
  "group", "subgroup", "hidden", "hidden_in_factoriopedia",
}

local EXTRA_FIELDS = {
  item = {
    "place_result", "place_as_equipment_result", "place_as_tile_result",
    "stackable", "stack_size", "fuel_categories", "burnt_result",
    "fuel_value", "fuel_acceleration_multiplier", "fuel_top_speed_multiplier",
    "fuel_emissions_multiplier", "flags", "rocket_launch_products",
    "send_to_orbit_mode", "can_be_mod_opened", "spoil_result", "plant_result",
    "weight", "fuel_glow_color", "default_import_location",
    "factoriopedia_alternative", "used_by_labs", "ammo_category",
    "magazine_size", "reload_time", "equipment_grid", "resistances",
    "collision_box", "capsule_action", "attack_parameters", "module_effects",
    "category", "tier", "speed", "infinite", "trigger", "surface",
    "create_electric_network", "tiles", "initial_items",
  },

  recipe = {
    "enabled", "categories", "ingredients", "products", "main_product",
    "hidden_from_flow_stats", "hidden_from_player_crafting",
    "always_show_made_in", "energy", "request_paste_multiplier",
    "overload_multiplier", "maximum_productivity", "allow_as_intermediate",
    "allow_intermediates", "emissions_multiplier", "allow_decomposition",
    "unlock_results", "hide_from_signal_gui", "hide_from_flow_stats",
    "hide_from_player_crafting", "allowed_effects", "allowed_module_categories",
    "crafting_machine_tints", "surface_conditions", "can_set_quality",
  },

  technology = {
    "enabled", "essential", "visible_when_disabled",
    "ignore_tech_cost_multiplier", "upgrade", "prerequisites", "successors",
    "research_unit_ingredients", "effects", "research_unit_count",
    "research_unit_energy", "level", "max_level",
    "research_unit_count_formula", "research_trigger", "allows_productivity",
  },

  entity = {
    "infinite_resource", "minimum_resource_amount", "normal_resource_amount",
    "infinite_depletion_resource_amount", "resource_category",
    "mineable_properties", "items_to_place_this", "collision_box",
    "secondary_collision_box", "selection_box", "drawing_box_vertical_extension",
    "collision_mask", "trigger_target_mask", "attack_target_mask",
    "ignore_target_mask", "healing_per_tick", "emissions_per_second", "corpses",
    "selectable_in_game", "selection_priority", "weight", "resistances",
    "fast_replaceable_group", "next_upgrade", "loot", "repair_speed_modifier",
    "turret_range", "autoplace_specification", "belt_speed", "mining_speed",
    "mining_drill_radius", "flags", "remains_when_mined", "allow_copy_paste",
    "map_color", "friendly_map_color", "enemy_map_color",
    "module_inventory_size", "inventory_type", "ingredient_count",
    "max_item_product_count", "crafting_categories", "energy_usage",
    "effectivity", "consumption", "friction_force", "braking_force",
    "air_resistance", "tank_driving", "rotation_speed", "turret_rotation_speed",
    "guns", "speed", "max_payload_size", "energy_per_move", "energy_per_tick",
    "burner_prototype", "electric_energy_source_prototype",
    "heat_energy_source_prototype", "fluid_energy_source_prototype",
    "heat_buffer_prototype", "maximum_temperature", "target_temperature",
    "fluid_capacity", "allowed_effects", "allowed_module_categories",
    "rocket_parts_required", "construction_radius", "logistic_radius",
    "energy_per_hit_point", "neighbour_bonus", "lab_inputs", "radar_range",
    "vision_distance", "max_health", "time_to_live", "spawning_time_modifier",
  },

  fluid = {
    "default_temperature", "max_temperature", "heat_capacity", "base_color",
    "flow_color", "visualization_color", "gas_temperature",
    "emissions_multiplier", "fuel_value", "spent_fluid",
  },

  tile = {
    "collision_mask", "layer", "walking_speed_modifier",
    "vehicle_friction_modifier", "map_color", "decorative_removal_probability",
    "automatic_neighbors", "allowed_neighbors", "needs_correction",
    "mineable_properties", "fluid", "items_to_place_this",
    "can_be_part_of_blueprint", "is_foundation", "allows_being_covered",
    "check_collision_with_entities", "max_health", "weight",
    "default_cover_tile", "scorch_mark_color",
  },

  equipment = {
    "shape", "take_result", "energy_production", "energy_per_shield",
    "logistic_parameters", "energy_source", "equipment_categories",
    "burner_prototype", "electric_energy_source_prototype", "background_color",
    "attack_parameters", "automatic", "gui_mode", "darkness_to_turn_on",
  },

  achievement = {
    "allowed_without_fight", "amount", "limited_to_one_game", "within",
    "to_build", "surface", "count", "dont_build", "dont_research",
    "research_with", "minimum_energy_produced", "armor", "damage_type",
    "to_kill", "personally", "in_vehicle", "type_to_kill", "not_to_kill",
    "module", "item_product", "fluid_product", "technology", "research_all",
    "science_pack", "ammo_type", "minimum_distance",
  },

  virtual_signal = {
    "special", "factoriopedia_alternative",
  },
}

-- Prototype collections exposed by the runtime `prototypes` global object.
-- Collection names are the same as the attribute names on LuaPrototypes.
local COLLECTIONS = {
  "item", "recipe", "technology", "entity", "fluid", "tile", "equipment",
  "achievement", "damage", "decorative", "particle", "virtual_signal",
  "item_group", "item_subgroup", "equipment_category", "equipment_grid",
  "recipe_category", "module_category", "fuel_category", "resource_category",
  "ammo_category", "autoplace_control", "custom_input", "mod_setting",
  "shortcut", "quality", "surface", "space_location", "space_connection",
  "custom_event", "active_trigger", "asteroid_chunk", "collision_layer",
  "airborne_pollutant", "burner_usage", "surface_property", "trivial_smoke",
}

local function extract_prototype(proto)
  local ok_type, proto_type = pcall(function() return proto.type end)
  if not ok_type then
    proto_type = nil
  end

  local fields = {}
  for _, f in ipairs(BASE_FIELDS) do
    fields[#fields + 1] = f
  end

  local extra = proto_type and EXTRA_FIELDS[proto_type]
  if extra then
    for _, f in ipairs(extra) do
      fields[#fields + 1] = f
    end
  end

  local out = {}
  for _, f in ipairs(fields) do
    local ok, v = pcall(function() return proto[f] end)
    if ok and v ~= nil then
      local nv = normalize(v, 0)
      if nv ~= nil then
        out[f] = nv
      end
    end
  end

  return out
end

-- ---------------------------------------------------------------------------
-- Dump
-- ---------------------------------------------------------------------------

local function dump()
  local result = {
    meta = {
      mod = MOD_NAME,
      game_version = helpers.game_version,
      stage = helpers.stage,
      tick = game.tick,
      ticks_played = game.ticks_played,
    },
    active_mods = normalize(script.active_mods, 0),
    prototypes = {},
  }

  for _, collection in ipairs(COLLECTIONS) do
    local ok_collection, coll = pcall(function() return prototypes[collection] end)
    if not ok_collection or coll == nil then
      result.prototypes[collection] = { error = "collection not available" }
    else
      local entries = {}
      local ok_iter = pcall(function()
        for name, proto in pairs(coll) do
          local ok_entry, entry = pcall(extract_prototype, proto)
          if ok_entry and entry ~= nil then
            entries[name] = entry
          end
        end
      end)

      if ok_iter then
        result.prototypes[collection] = entries
      else
        result.prototypes[collection] = { error = "failed to iterate collection" }
      end
    end
  end

  local ok_json, json = pcall(helpers.table_to_json, result)
  if not ok_json then
    log(MOD_NAME .. ": could not serialize dump: " .. tostring(json))
    return false
  end

  local ok_write, err = pcall(helpers.write_file, OUTPUT_PATH, json, false)
  if not ok_write then
    log(MOD_NAME .. ": could not write " .. OUTPUT_PATH .. ": " .. tostring(err))
    return false
  end

  log(MOD_NAME .. ": wrote script-output/" .. OUTPUT_PATH .. " (" .. #json .. " bytes)")
  return true
end

-- ---------------------------------------------------------------------------
-- Wiring
-- ---------------------------------------------------------------------------

script.on_init(function()
  dump()
end)

commands.add_command(
  "dump-data",
  "DataDumper: re-write prototype data to script-output/cd-datadumper/dump.json",
  function(command)
    local ok = dump()
    local message
    if ok then
      message = "DataDumper: wrote script-output/cd-datadumper/dump.json"
    else
      message = "DataDumper: dump failed — see factorio-current.log for details."
    end

    if command.player_index ~= nil then
      local player = game.get_player(command.player_index)
      if player ~= nil then
        player.print(message)
      else
        game.print(message)
      end
    else
      game.print(message)
    end
  end
)
