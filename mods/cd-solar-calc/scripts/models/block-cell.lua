local FnReg = require("scripts.kgui.fn-registry")

local CLASS_NAME = "BlockCell"

---@class ModuleBlockCell
local module = {}

---@class (exact) BlockCell
---@field block Block
---@field is_accum boolean
---@field entity_rewq RProperty
---@field entity_raw_energy_rnum RProperty
---@field count_rint RProperty
---@field total_raw_energy_rnum RProperty
---@field filters_r RProperty
local prototype = {}
local metatable = {
  __index = prototype
}

---@param cell BlockCell
---@return number
local function get_energy_for_entity(cell)
  local ewq = cell.entity_rewq.value

  if not ewq then
    return 0
  end

  local entity = prototypes.entity[ ewq.name --[[@as string]] ]

  if cell.is_accum then
    local base_cap = entity.electric_energy_source_prototype.buffer_capacity / 1000
    local multiplier = 1
    if ewq.quality then
      multiplier = prototypes.quality[ewq.quality].accumulator_capacity_multiplier
    end
    return base_cap * multiplier
  else
    return (entity.get_max_energy_production(ewq.quality) * 6) / 100
  end
end
FnReg.register(CLASS_NAME, "get_energy_for_entity", get_energy_for_entity)

---@param cell BlockCell
---@return number
local function recalc_energy(cell)
  return cell.entity_raw_energy_rnum.value * cell.count_rint.value
end
FnReg.register(CLASS_NAME, "recalc_energy", recalc_energy)

---@param block Block
---@return BlockCell
function prototype:copy(block)
  local copy = module.new(block, self.is_accum)
  copy.entity_rewq:set(self.entity_rewq.value)
  copy.count_rint:set(self.count_rint.value)
  return copy
end

---@param block Block
---@param is_accum boolean
---@return BlockCell
function module.new(block, is_accum)
  ---@type BlockCell
  local obj = {
    block = block,
    is_accum = is_accum,
    entity_rewq = RProperty.new(),
    entity_raw_energy_rnum = RProperty.new(0),
    count_rint = RProperty.new(0),
    total_raw_energy_rnum = RProperty.new(0),
    filters_r = RProperty.new()
  }
  local cell = setmetatable(obj, metatable)

  cell.entity_raw_energy_rnum:set_ctx_and_recalc(get_energy_for_entity, cell, { cell.entity_rewq })
  cell.total_raw_energy_rnum:set_ctx_and_recalc(recalc_energy, cell, { cell.count_rint, cell.entity_raw_energy_rnum })

  -- This subscribes to parent which is against the flow, that's why you need to manually unsub in Block remove_cell_at()
  cell.filters_r:relay(is_accum and block.accum_filters_r or block.panel_filters_r)

  return cell
end

---@param new_count integer
function prototype:set_count(new_count)
  local old_count = self.count_rint.value --[[@as integer]]
  local diff = new_count - old_count
  self.count_rint:set(new_count)
  --TODO diffs!!!
  -- if diff ~= 0 then
  --   self.diff_rint:set(diff)
  -- end
end


script.register_metatable(MT_PREFIX .. CLASS_NAME, metatable)
return module
