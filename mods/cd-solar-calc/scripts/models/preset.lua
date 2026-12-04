local FnReg = require("scripts.kgui.fn-registry")

local CLASS_NAME = "PresetModel"

---@class ModulePresetModel
local module = {}

---@class (exact) PresetModel
---@field root RootModel
---@field name_rstr RProperty
---@field raw_power_rnum RProperty
---@field capacity_rnum RProperty
---@field surface_rsurfp RProperty
---@field surface_for_info_table_rsurfp RProperty
---@field blocks_r RCollection
---@field selected_pwr_block_r RProperty
---@field selected_cap_block_r RProperty
local prototype = {}
local metatable = {
  __index = prototype
}


---@param block? Block
---@return Block
function prototype:add_block(block)
  block = block or Block.new()
  self.raw_power_rnum:subscribe_to(block.raw_power_rnum)
  self.capacity_rnum:subscribe_to(block.capacity_rnum)
  self.blocks_r:append(block)
  return block
end

---@param index integer
function prototype:remove_block_at(index)
  local block = self.blocks_r[index] --[[@as Block]]
  self.raw_power_rnum:unsubscribe_from(block.raw_power_rnum)
  self.capacity_rnum:unsubscribe_from(block.capacity_rnum)
  self.blocks_r:remove_at(index)
end

---@param is_accum boolean? true means we don't count only accums, false means we don't count only panels, nil means we don't count both
---@return number power, number capacity
function prototype:get_pwr_and_cap_except_selected(is_accum)
  local blocks = self.blocks_r --[[@as Array<Block>]]
  local pwr_sum, cap_sum = 0, 0
  for i = 1, #blocks do
    local block = blocks[i]
    local is_selected_as_pwr = block == self.selected_pwr_block_r.value
    local is_selected_as_cap = block == self.selected_cap_block_r.value
    local do_count_panels_anyway = is_accum == true
    local do_count_accums_anyway = is_accum == false

    if (not is_selected_as_pwr) or do_count_panels_anyway then
      pwr_sum = pwr_sum + block.raw_power_rnum.value
    elseif block.is_flex then
      pwr_sum = pwr_sum + block:get_pwr_except_selected_cell()
    end

    if (not is_selected_as_cap) or do_count_accums_anyway then
      cap_sum = cap_sum + block.capacity_rnum.value
    elseif block.is_flex then
      cap_sum = cap_sum + block:get_cap_except_selected_cell()
    end
  end
  return pwr_sum, cap_sum
end

---@param ctx { [1]: boolean, [2]: PresetModel }
---@return number
local function recalc_energy(ctx)
  local sum = 0
  local blocks = ctx[2].blocks_r
  local indexer = ctx[1] and "capacity_rnum" or "raw_power_rnum"
  for i = 1, #blocks do
    local block = blocks[i] --[[@as Block]]
    sum = sum + blocks[i][indexer].value --[[@as number]]
  end
  return sum
end
FnReg.register(CLASS_NAME, "recalc_energy", recalc_energy)

---@param root RootModel
---@param surface_params SurfaceParams
---@param name? string
---@param copy_from? PresetModel
---@return PresetModel
function module.new(root, surface_params, name, copy_from)
  ---@type PresetModel
  local obj = {
    name_rstr = RProperty.new(name or surface_params.name),
    root = root,
    raw_power_rnum = RProperty.new(0),
    capacity_rnum = RProperty.new(0),
    surface_rsurfp = RProperty.new(surface_params),
    surface_for_info_table_rsurfp = RProperty.new(),
    blocks_r = RCollection.new(),
    selected_pwr_block_r = RProperty.new(),
    selected_cap_block_r = RProperty.new()
  }
  local preset = setmetatable(obj, metatable)

  preset.surface_for_info_table_rsurfp:relay(preset.surface_rsurfp)

  preset.raw_power_rnum:set_ctx_and_recalc(recalc_energy, { false, preset }, { preset.blocks_r })
  preset.capacity_rnum:set_ctx_and_recalc(recalc_energy, { true, preset }, { preset.blocks_r })

  if copy_from then
    for _, copy_from_block in ipairs(copy_from.blocks_r --[[@as Array<Block>]]) do
      local new_block = preset:add_block(Block.new(copy_from_block))
      if copy_from_block == copy_from.selected_pwr_block_r.value then
        preset.selected_pwr_block_r:set(new_block)
      end

      if copy_from_block == copy_from.selected_cap_block_r.value then
        preset.selected_cap_block_r:set(new_block)
      end
    end
  end

  if not copy_from then
    preset:add_block()

    -- BEGIN TODO this is hack!
    preset.selected_pwr_block_r:set(preset.blocks_r[1])
    preset.selected_cap_block_r:set(preset.blocks_r[1])
    -- END
  end

  return preset
end

script.register_metatable(MT_PREFIX .. CLASS_NAME, metatable)
return module
