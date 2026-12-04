local FnReg = require("scripts.kgui.fn-registry")

local CLASS_NAME = "RootModel"

---@class ModuleRootModel
local module = {}

---@class (exact) RootModel
---@field is_pinned_rbool RProperty
---@field power_info_r RProperty
---@field can_adjust_rbool RProperty
---@field can_balance_panels_rbool RProperty
---@field can_balance_accums_rbool RProperty
---@field presets_r RCollection
---@field can_remove_preset_rbool RProperty
---@field selected_preset_r RProperty
---@field selected_preset_for_calc_menu_r RProperty very dirty hack
---@field selected_preset_for_surface_menu_r RProperty very dirty hack again
---@field surface_list_rslist RProperty
---@field private _selected_pwr_block_proxy RProxy
---@field private _selected_cap_block_proxy RProxy
local prototype = {}
local metatable = {
  __index = prototype
}

---@private
---@param name string
---@return boolean
function prototype:check_preset_name_exists(name)
  for _, preset in ipairs(self.presets_r) do
    ---@cast preset PresetModel
    if preset.name_rstr.value == name then
      return true
    end
  end
  return false
end

---@param surface_params SurfaceParams
---@return PresetModel
function prototype:add_preset(surface_params)
  local new_preset_name = "new_preset"
  local i = 1
  while self:check_preset_name_exists(new_preset_name) do
    new_preset_name = "new_preset_" .. tostring(i)
    i = i + 1
  end
  local preset = Preset.new(
    self,
    surface_params,
    new_preset_name)
  self.presets_r:append(preset)
  return preset
end

---@param preset PresetModel
function prototype:copy_preset(preset)
  local copy = Preset.new(
    self,
    preset.surface_rsurfp.value --[[@as SurfaceParams]],
    preset.name_rstr.value .. "(copy)",
    preset)
  self.presets_r:append(copy)
end

---@param rm_preset PresetModel
function prototype:remove_preset(rm_preset)
  local presets = self.presets_r --[[@as Array<PresetModel>]]
  if #presets == 1 then
    return
  end

  for index, preset in ipairs(presets) do
    if preset == rm_preset then
      if rm_preset == self.selected_preset_r.value then
        self.selected_preset_r:set(index > 1 and presets[index - 1] or presets[index + 1])
      end
      self.presets_r:remove_at(index)
      break
    end
  end
end

local function distance_squared_scaled(x, y)
  local dx = x / 256
  local dy = y / 256
  return dx * dx + dy * dy
end

local math_huge = math.huge
---@param x number
---@return boolean
local function is_normal_number(x)
  return x == x and x ~= math_huge and x ~= -math_huge
end

local _TEMP_epsilon = 1 / (2 ^ 24)
---@param new_avg number
function prototype:adjust_to(new_avg)
  local preset = self.selected_preset_r.value --[[@as PresetModel]]
  local power, capacity = preset:get_pwr_and_cap_except_selected()
  local surface_params = preset.surface_rsurfp.value --[[@as SurfaceParams]]
  local info = SolarMath.get_info(power, capacity, surface_params)
  local desired_power_kw = new_avg
  local required_peak_kw = (desired_power_kw / surface_params.avg_to_peak_ratio)
  local required_cap_kj = SolarMath.get_ideal_cap(required_peak_kw, surface_params)
  local panels_block = preset.selected_pwr_block_r.value --[[@as Block]]
  local panels_uv = panels_block:get_scaled_unit_vector(surface_params.real_solar_power, false)
  local accums_block = preset.selected_cap_block_r.value --[[@as Block]]
  local accums_uv = accums_block:get_scaled_unit_vector(surface_params.real_solar_power, true)

  local x = panels_uv[1]
  local y = panels_uv[2]
  local z = accums_uv[1]
  local w = accums_uv[2]

  if y == 0 and z == 0 then
    local needed = required_peak_kw - info.peak_power
    if needed < 0 then
      needed = 0
    end
    panels_block:set_count(math.ceil(math.floor(needed) / x), false)
    -- If frozen daytime, simply don't touch accums at all
    if not surface_params.is_frozen_daytime then
      self:balance(true)
    end
    return
  end

  if not panels_block.is_flex and panels_block == accums_block then
    local block_info = SolarMath.get_info(x, y, surface_params)
    local count = math.ceil(math.floor(desired_power_kw - info.real_avg) / block_info.real_avg)
    panels_block:set_count(count, false)
    return
  end

  local matrix = {
    a1 = x,
    a2 = z,
    a3 = required_peak_kw - info.peak_power,
    b1 = y,
    b2 = w,
    b3 = required_cap_kj - info.capacity
  }

  local panels, accums = Utils.solve_linear_system(matrix)
  local cap_to_peak = surface_params.cap_to_peak_ratio

  local left_panels = math.floor(panels)
  local right_panels = math.ceil(panels)

  local left_a = (required_peak_kw - (x * left_panels)) / z
  local right_a = right_panels * ((cap_to_peak * x - y) / (w - cap_to_peak * z))

  local is_left_ok = is_normal_number(left_a)
  local is_right_ok = is_normal_number(right_a)

  local result_p, result_a
  if is_left_ok and is_right_ok then
    left_a = math.ceil(left_a)
    right_a = math.ceil(right_a)
    -- To decide which way to go let's count in vanilla panels and accums equivalent
    local wx, wy, wz, ww = x / 60, y / 5000, z / 60, w / 5000
    local x1, y1 = left_panels * wx + left_a * wz, left_panels * wy + left_a * ww
    local x2, y2 = right_panels * wx + right_a * wz, right_panels * wy + right_a * ww
    local ld = distance_squared_scaled(x1, y1)
    local rd = distance_squared_scaled(x2, y2)
    if ld < rd then
      result_p, result_a = left_panels, left_a
    else
      result_p, result_a = right_panels, right_a
    end
  elseif is_left_ok then
    result_p, result_a = left_panels, math.ceil(left_a)
  elseif is_right_ok then
    result_p, result_a = right_panels, math.ceil(right_a)
  else
    --game.print("DEBUG!!!!!!!!")
    return
  end

  panels_block:set_count(result_p, false)
  accums_block:set_count(result_a, true)
end

---@param is_accum boolean
function prototype:balance(is_accum)
  local preset = self.selected_preset_r.value --[[@as PresetModel]]
  local surface_params = preset.surface_rsurfp.value --[[@as SurfaceParams]]
  local block = is_accum and preset.selected_cap_block_r.value or preset.selected_pwr_block_r.value --[[@as Block]]
  local scaled_uv = block:get_scaled_unit_vector(surface_params.real_solar_power, is_accum)

  local power, capacity = preset:get_pwr_and_cap_except_selected(is_accum)
  local pwr_info = SolarMath.get_info(power, capacity, surface_params)
  local set_count
  if is_accum then
    local ideal_cap = SolarMath.get_ideal_cap(pwr_info.peak_power, surface_params)
    local need_to_add = ideal_cap - pwr_info.capacity
    local block_excess_cap = scaled_uv[2] - SolarMath.get_ideal_cap(scaled_uv[1], surface_params)
    set_count = math.ceil(math.floor(need_to_add) / block_excess_cap)
  else
    local ideal_peak = SolarMath.get_ideal_peak(pwr_info.capacity, surface_params)
    local need_to_add = ideal_peak - pwr_info.peak_power
    local block_excess_pwr = scaled_uv[1] - SolarMath.get_ideal_peak(scaled_uv[2], surface_params)
    set_count = math.floor(math.ceil(need_to_add) / block_excess_pwr)
  end

  if set_count < 0 then
    set_count = 0
  end

  block:set_count(set_count, is_accum)
end

local function count_panels_and_accums_with_electric_network_id(surface, electric_network_id)
  local protos = prototypes.get_entity_filtered(
    { 
      { filter = "type", type = "solar-panel" },
      { filter = "type", type = "accumulator" }
    })
  local filter = { name = {} }
  for _, proto in pairs(protos) do
    filter.name[#filter.name + 1] = proto
  end
  local entities = surface.find_entities_filtered(filter)

  local counts = {}
  for _, entity in ipairs(entities) do
    if entity.electric_network_id == electric_network_id then
      local quality = entity.quality
      local count_entity = counts[entity.name]
      if not count_entity then
        local new_table = {}
        counts[entity.name] = new_table
        count_entity = new_table
      end
      local count = count_entity[quality.name]
      if not count then
        count_entity[quality.name] = 0
        count = 0
      end
      count_entity[quality.name] = count + 1
    end
  end
  return counts
end

---@param event EventData.on_player_selected_area
function prototype:take_count_from_selection(event)
  if #event.entities == 0 then
    return
  end
  local player = game.get_player(event.player_index)
  if not player then
    return
  end

  ---@type uint?
  local electric_network_id
  for _, entity in ipairs(event.entities) do
    if entity.electric_network_id then
      if not electric_network_id then
        electric_network_id = entity.electric_network_id
      elseif electric_network_id ~= entity.electric_network_id then
        player.print({ "cd-solar-calc-kb.error-multiple-networks-selected" })
        return
      end
    end
  end
  if not electric_network_id then
    game.print({ "cd-solar-calc-kb.error-no-network-selected" })
    return
  end

  local counts = count_panels_and_accums_with_electric_network_id(event.surface, electric_network_id)

  local preset = self.selected_preset_r.value --[[@as PresetModel]]
  local block = preset.blocks_r[1] --[[@as Block]] -- TODO, hack! Fix when introducing creating blocks
  if not block.is_flex then
    error("How could you have created not a flex block?!")
  end
  block:clear()
  for name, qtable in pairs(counts) do
    local type = prototypes.entity[name].type
    for quality, count in pairs(qtable) do
      local cell
      if type == "solar-panel" then
        cell = block.panels_rcells[#block.panels_rcells] --[[@as BlockCell]]
      elseif type == "accumulator" then
        cell = block.accums_rcells[#block.accums_rcells] --[[@as BlockCell]]
      else
        error("I filtered all entities, how did it get here?!")
      end
      cell.entity_rewq:set({ name = name, quality = quality })
      cell:set_count(count)
    end
  end
end

---@param player_index integer
---@return RootModel
function module.get_for_player(player_index)
  return storage.players[player_index].root
end

---@param preset PresetModel
---@return PowerInfo
local function recalc_power_info(preset)
  return SolarMath.get_info(
    preset.raw_power_rnum.value --[[@as number]],
    preset.capacity_rnum.value --[[@as number]],
    preset.surface_rsurfp.value --[[@as SurfaceParams]])
end
FnReg.register(CLASS_NAME, "recalc_power_info", recalc_power_info)


---@param preset PresetModel
---@return boolean
local function recalc_can_adjust(preset)
  local pwr_block = preset.selected_pwr_block_r.value --[[@as Block]]
  local cap_block = preset.selected_cap_block_r.value --[[@as Block]]
  local surface_params = preset.surface_rsurfp.value --[[@as SurfaceParams]]
  local is_frozen_daytime = surface_params.is_frozen_daytime
  if pwr_block == cap_block then
    local block = pwr_block
    if block.is_flex then
      -- If daytime is frozen, then we don't care about capacity of the selected block
      return (block.cap_unit_rnum.value > 0 or (is_frozen_daytime == true)) and block.raw_pwr_unit_rnum.value > 0
    else
      error("Not implemented yet!")
    end
  end
  error("Not implemented yet!")
end
FnReg.register(CLASS_NAME, "recalc_can_adjust", recalc_can_adjust)

---@param ctx { [1]: boolean, [2]: PresetModel }
---@return boolean
local function recalc_can_balance(ctx)
  local is_accum = ctx[1]
  local preset = ctx[2]

  -- If we are on a surface with frozen daytime, we don't need any accums there
  -- and that means balancing doesn't make any sense at all
  local surface_params = preset.surface_rsurfp.value --[[@as SurfaceParams]]
  if surface_params.is_frozen_daytime then
    return false
  end

  local pwr_block = preset.selected_pwr_block_r.value --[[@as Block]]
  local cap_block = preset.selected_cap_block_r.value --[[@as Block]]
  if pwr_block == cap_block then
    local block = pwr_block
    if block.is_flex then
      if is_accum then
        return block.cap_unit_rnum.value > 0
      else
        return block.raw_pwr_unit_rnum.value > 0
      end
    else
      error("Not implemented yet!")
    end
  end
  error("Not implemented yet!")
end
FnReg.register(CLASS_NAME, "recalc_can_balance", recalc_can_balance)


---@param ctx { [1]: boolean, [2]: RootModel }
local function selected_block_in_preset_changed(ctx)
  local is_accum = ctx[1]
  local root = ctx[2]
  local preset = root.selected_preset_r.value --[[@as PresetModel]]
  local pwr_block = preset.selected_pwr_block_r.value --[[@as Block]]
  local cap_block = preset.selected_cap_block_r.value --[[@as Block]]
  local block = is_accum and cap_block or pwr_block
  local prop = is_accum and root.can_balance_accums_rbool or root.can_balance_panels_rbool

  local subscribe_to
  if block.is_flex then
    subscribe_to = { is_accum and block.cap_unit_rnum or block.raw_pwr_unit_rnum, preset.surface_rsurfp }
  else
    subscribe_to = { block.raw_pwr_unit_rnum, block.cap_unit_rnum, preset.surface_rsurfp }
  end

  prop:set_ctx_and_recalc(recalc_can_balance, { is_accum, preset }, subscribe_to)

  if pwr_block == cap_block then
    subscribe_to = { block.raw_pwr_unit_rnum, block.cap_unit_rnum, preset.surface_rsurfp }
  else
    subscribe_to = {
      pwr_block.raw_pwr_unit_rnum, pwr_block.cap_unit_rnum,
      cap_block.raw_pwr_unit_rnum, cap_block.cap_unit_rnum,
      preset.surface_rsurfp
    }
  end

  root.can_adjust_rbool:set_ctx_and_recalc(recalc_can_adjust, preset, subscribe_to)
end
FnReg.register(CLASS_NAME, "selected_block_in_preset_changed", selected_block_in_preset_changed)


function prototype:selected_preset_changed()
  local power_info_r = self.power_info_r
  local preset = self.selected_preset_r.value --[[@as PresetModel]]

  power_info_r:set_ctx_and_recalc(recalc_power_info, preset,
    { preset.raw_power_rnum, preset.capacity_rnum, preset.surface_rsurfp })

  self._selected_pwr_block_proxy:set_ctx_and_recalc(selected_block_in_preset_changed, { false, self },
    { preset.selected_pwr_block_r })
  self._selected_cap_block_proxy:set_ctx_and_recalc(selected_block_in_preset_changed, { true, self },
    { preset.selected_cap_block_r })
end
FnReg.register(CLASS_NAME, "selected_preset_changed", prototype.selected_preset_changed)

---@param root RootModel
---@return boolean
local function recalc_can_rm_preset(root)
  return #root.presets_r > 1
end
FnReg.register(CLASS_NAME, "recalc_can_rm_preset", recalc_can_rm_preset)

---@return Array<string>
local function recalc_surfaces_list()
  local list = {}
  local registry = SurfaceRegistry.get_registry()
  for surface_name, entry in pairs(registry) do
    list[#list + 1] = surface_name
  end
  return list
end
FnReg.register(CLASS_NAME, "recalc_surfaces_list", recalc_surfaces_list)

function module.new()
  ---@type RootModel
  local obj = {
    is_pinned_rbool = RProperty.new(false),
    power_info_r = RProperty.new(),
    can_adjust_rbool = RProperty.new(false),
    can_balance_panels_rbool = RProperty.new(false),
    can_balance_accums_rbool = RProperty.new(false),
    presets_r = RCollection.new(),
    can_remove_preset_rbool = RProperty.new(false),
    selected_preset_r = RProperty.new(),
    selected_preset_for_calc_menu_r = RProperty.new(),
    selected_preset_for_surface_menu_r = RProperty.new(),

    _selected_pwr_block_proxy = RProxy.new(),
    _selected_cap_block_proxy = RProxy.new(),

    selected_preset_proxy = RProxy.new(),

    surface_list_rslist = RProperty.new()
  }
  local root = setmetatable(obj, metatable)

  root.surface_list_rslist:set_ctx_and_recalc(recalc_surfaces_list, nil, { storage.surface_registry_rsreg })
  local surface_params = SurfaceRegistry.get_params_for_surface(root.surface_list_rslist.value[1] --[[@as string]])
  
  local preset = root:add_preset(surface_params)
  root.selected_preset_r:set(preset)
  root.selected_preset_for_calc_menu_r:relay(root.selected_preset_r)
  root.selected_preset_for_surface_menu_r:relay(root.selected_preset_r)

  root.can_remove_preset_rbool:set_ctx_and_recalc(recalc_can_rm_preset, root, { root.presets_r })

  root.selected_preset_proxy:set_ctx_and_recalc(prototype.selected_preset_changed, root, { root.selected_preset_r })

  return root
end

script.register_metatable(MT_PREFIX .. CLASS_NAME, metatable)
return module
