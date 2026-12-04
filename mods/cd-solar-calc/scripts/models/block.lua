local FnReg = require("scripts.kgui.fn-registry")

local CLASS_NAME = "Block"

---@class ModuleBlock
local module = {}

---@class (exact) Block
---@field is_flex boolean
---@field raw_power_rnum RProperty
---@field capacity_rnum RProperty
---@field panels_rcells RCollection
---@field accums_rcells RCollection
---@field selected_panel_cell_r? RProperty makes sense only on flex block
---@field selected_accum_cell_r? RProperty makes sense only on flex block
---@field raw_pwr_unit_rnum RProperty
---@field cap_unit_rnum RProperty
---@field panel_filters_r RProperty
---@field accum_filters_r RProperty
local prototype = {}
local metatable = {
  __index = prototype
}

---@param block Block
---@param is_accum boolean
---@return RCollection, RProperty
local function get_col_and_prop(block, is_accum)
  if is_accum then
    return block.accums_rcells, block.capacity_rnum
  else
    return block.panels_rcells, block.raw_power_rnum
  end
end


---@param scale number
---@param is_accum boolean
---@return UnitVector
function prototype:get_scaled_unit_vector(scale, is_accum)
  if self.is_flex then
    return is_accum and { 0, self.cap_unit_rnum.value --[[@as number]] } or { scale * self.raw_pwr_unit_rnum.value, 0 }
  end
  return { scale * self.raw_pwr_unit_rnum.value, self.cap_unit_rnum.value --[[@as number]] }
end

---@param is_accum boolean
---@param cell? BlockCell
---@return BlockCell
function prototype:add_cell(is_accum, cell)
  cell = cell or BlockCell.new(self, is_accum)
  local col, prop = get_col_and_prop(self, is_accum)
  prop:subscribe_to(cell.total_raw_energy_rnum)
  col:subscribe_to(cell.entity_rewq)
  col:append(cell)
  return cell
end

---@param index integer
---@param is_accum boolean
function prototype:remove_cell_at(index, is_accum)
  local col, prop = get_col_and_prop(self, is_accum)
  local cell = col[index] --[[@as BlockCell]]
  if self.is_flex then
    local selected_r = is_accum and self.selected_accum_cell_r or self.selected_panel_cell_r
    -- Flex block will have this fields set
    ---@cast selected_r -?
    if selected_r.value == cell then
      local recheck_index = index - 1
      if recheck_index == 0 then
        recheck_index = 2
      end
      self:check_cell(col[recheck_index] --[[@as BlockCell]])
    end
  end

  prop:unsubscribe_from(cell.total_raw_energy_rnum)
  col:unsubscribe_from(cell.entity_rewq)
  col:remove_at(index)

  -- This is hack, read in BlockCell new() function
  cell.filters_r:clear_subscriptions()
end

function prototype:clear()
  for i = #self.panels_rcells - 1, 1, -1 do
    self:remove_cell_at(i, false)
  end
  for i = #self.accums_rcells - 1, 1, -1 do
    self:remove_cell_at(i, true)
  end
end

---@param cell BlockCell
function prototype:check_cell(cell)
  if cell.is_accum then
    self.selected_accum_cell_r:set(cell)
  else
    self.selected_panel_cell_r:set(cell)
  end
end

---@param new_count integer
---@param is_accum boolean
function prototype:set_count(new_count, is_accum)
  if self.is_flex then
    local cell = is_accum and self.selected_accum_cell_r.value or self.selected_panel_cell_r.value --[[@as BlockCell]]
    cell:set_count(new_count)
  else
    error("Not implemented yet!")
  end
end

---@return number power
function prototype:get_pwr_except_selected_cell()
  local cells = self.panels_rcells --[[@as Array<BlockCell>]]
  local sum = 0

  for i = 1, #cells do
    local cell = cells[i]
    if cell ~= self.selected_panel_cell_r.value then
      sum = sum + cell.total_raw_energy_rnum.value
    end
  end

  return sum
end

---@return number capacity
function prototype:get_cap_except_selected_cell()
  local cells = self.accums_rcells --[[@as Array<BlockCell>]]
  local sum = 0

  for i = 1, #cells do
    local cell = cells[i]
    if cell ~= self.selected_accum_cell_r.value then
      sum = sum + cell.total_raw_energy_rnum.value
    end
  end

  return sum
end

---@param col RCollection
---@return number
local function recalc_energy(col)
  local sum = 0
  for i = 1, #col do
    local cell = col[i] --[[@as BlockCell]]
    sum = sum + cell.total_raw_energy_rnum.value --[[@as number]]
  end
  return sum
end
FnReg.register(CLASS_NAME, "recalc_energy", recalc_energy)


---@param ctx { [1]: boolean, [2]: Block }
local function collection_updater(ctx)
  local is_accum = ctx[1]
  local block = ctx[2]
  local collection = is_accum and block.accums_rcells or block.panels_rcells
  ---@cast collection Array<BlockCell>

  local filters_r = is_accum and block.accum_filters_r or block.panel_filters_r

  local collection_len = #collection
  if collection_len == 0 then
    local cell = block:add_cell(is_accum)
    block:check_cell(cell)
    local entity_name = is_accum and "accumulator" or "solar-panel"
    if prototypes.entity[entity_name] then
      cell.entity_rewq:set({ name = entity_name })
    else
      filters_r:set(nil)
    end
    return
  end

  if collection[collection_len].entity_rewq.value then
    block:add_cell(is_accum)
  else
    collection_len = collection_len - 1
  end
  local filter_arr = {}
  for i = collection_len, 1, -1 do
    local cell = collection[i]
    local entity_name = cell.entity_rewq.value --[[@as string?]]
    if entity_name == nil then
      block:remove_cell_at(i, is_accum)
    else
      filter_arr[#filter_arr + 1] = entity_name
    end
  end
  filters_r:set(filter_arr)
end
FnReg.register(CLASS_NAME, "collection_updater", collection_updater)


---@param cell BlockCell
---@return number
local function recalc_unit(cell)
  return cell.entity_raw_energy_rnum.value --[[@as number]]
end
FnReg.register(CLASS_NAME, "recalc_unit", recalc_unit)


---@param block Block
local function selected_panel_cell_changed(block)
  local selected_cell = block.selected_panel_cell_r.value --[[@as BlockCell]]
  block.raw_pwr_unit_rnum:set_ctx_and_recalc(recalc_unit, selected_cell,
    { selected_cell.entity_rewq })
end
FnReg.register(CLASS_NAME, "selected_panel_cell_changed", selected_panel_cell_changed)


---@param block Block
local function selected_accum_cell_changed(block)
  local selected_cell = block.selected_accum_cell_r.value --[[@as BlockCell]]
  block.cap_unit_rnum:set_ctx_and_recalc(recalc_unit, selected_cell,
    { selected_cell.entity_rewq })
end
FnReg.register(CLASS_NAME, "selected_accum_cell_changed", selected_accum_cell_changed)

---@param copy_from? Block
---@return Block
function module.new(copy_from)
  ---@type Block
  local obj = {
    is_flex = true,
    panels_rcells = RCollection.new(),
    accums_rcells = RCollection.new(),
    raw_power_rnum = RProperty.new(0),
    capacity_rnum = RProperty.new(0),
    selected_accum_cell_r = RProperty.new(),
    selected_panel_cell_r = RProperty.new(),
    raw_pwr_unit_rnum = RProperty.new(),
    cap_unit_rnum = RProperty.new(),
    panel_filters_r = RProperty.new(),
    accum_filters_r = RProperty.new(),

    selected_panel_cell_proxy = RProxy.new(),
    selected_accum_cell_proxy = RProxy.new()
  }
  local block = setmetatable(obj, metatable)

  block.raw_power_rnum:set_ctx_and_recalc(recalc_energy, block.panels_rcells, { block.panels_rcells })
  block.capacity_rnum:set_ctx_and_recalc(recalc_energy, block.accums_rcells, { block.accums_rcells })

  if copy_from then
    for _, copy_from_cell in ipairs(copy_from.panels_rcells --[[@as Array<BlockCell>]]) do
      local new_cell = block:add_cell(false, copy_from_cell:copy(block))
      if copy_from_cell == copy_from.selected_panel_cell_r.value then
        block.selected_panel_cell_r:set(new_cell)
      end
    end

    for _, copy_from_cell in ipairs(copy_from.accums_rcells --[[@as Array<BlockCell>]]) do
      local new_cell = block:add_cell(true, copy_from_cell:copy(block))
      if copy_from_cell == copy_from.selected_accum_cell_r.value then
        block.selected_accum_cell_r:set(new_cell)
      end
    end
  end

  block.panels_rcells:set_ctx_and_recalc(collection_updater, { false, block }, nil)
  block.accums_rcells:set_ctx_and_recalc(collection_updater, { true, block }, nil)

  block.selected_panel_cell_proxy:set_ctx_and_recalc(selected_panel_cell_changed, block, { block.selected_panel_cell_r })
  block.selected_accum_cell_proxy:set_ctx_and_recalc(selected_accum_cell_changed, block, { block.selected_accum_cell_r })

  return block
end

script.register_metatable(MT_PREFIX .. CLASS_NAME, metatable)
return module
