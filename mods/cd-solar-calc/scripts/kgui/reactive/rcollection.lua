local fnRegGet = require("scripts.kgui.fn-registry").get
local ReactiveBase = require("scripts.kgui.reactive.reactive-base")

local CLASS_NAME = "RCollection"

---@class (exact) CollectionChangedEvent 
---@field collection RCollection
---@field added? AnyBasic
---@field removed? AnyBasic
---@field at_index? integer

---@alias collection_changed_handler_fn fun(elem: LuaGuiElement, event: CollectionChangedEvent)

---@class ModuleRCollection
local module = {}

---@class (exact) RCollection: ReactiveBase
---@field [integer] AnyBasic
local prototype = {}
local metatable = {
  __index = prototype
}

function prototype:ctr()
  self:base_ctr()
end

---@private
function prototype:update()
  if self.recalc_fn_name then
    ---@type recalc_fn
    local recalc_fn = fnRegGet(self.recalc_fn_name)
    recalc_fn(self.recalc_ctx)
  end
end

---@param self RCollection
---@param item AnyBasic
function prototype:append(item)
  local add_index = #self + 1
  self[add_index] = item
  self:notify_subscribers(false, { collection = self, added = item, at_index = add_index })
end

---@param index integer
function prototype:remove_at(index)
  local item = table.remove(self, index)
  self:notify_subscribers(false, { collection = self, removed = item, at_index = index })
end

---@return RCollection
function module.new()
  local rcol = setmetatable({}, metatable)
  rcol:ctr()
  return rcol
end

ReactiveBase.mixin_into(prototype, CLASS_NAME)
script.register_metatable(MT_PREFIX .. CLASS_NAME, metatable)
return module
