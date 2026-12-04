local fnRegGet
local fnRegRegister
do
  local FnReg = require("scripts.kgui.fn-registry")
  fnRegGet = FnReg.get
  fnRegRegister = FnReg.register
end
local ReactiveBase = require("scripts.kgui.reactive.reactive-base")

local CLASS_NAME = "RProperty"

---@class ModuleRProperty
local module = {}

---@class (exact) RProperty: ReactiveBase
---@field value AnyBasic?
local prototype = {}
local metatable = {
  __index = prototype
}

---@package
---@param default AnyBasic?
function prototype:ctr(default)
  self.value = default
  self:base_ctr()
end

---@private
function prototype:update()
  if self.recalc_fn_name then
    ---@type recalc_fn
    local recalc_fn = fnRegGet(self.recalc_fn_name)
    self:set(recalc_fn(self.recalc_ctx))
  end
end

---@param new_value AnyBasic?
---@param skip_gui_update? boolean
---@param force_if_same? boolean this is used when I need to force update of a table which changed, but the reference to the table remains the same
function prototype:set(new_value, skip_gui_update, force_if_same)
  if not force_if_same and self.value == new_value then
    return
  end

  self.value = new_value
  self:notify_subscribers(skip_gui_update)
end

---@param prop RProperty
---@return any
local function relay(prop)
  return prop.value
end
fnRegRegister(CLASS_NAME, "relay", relay)

---@param prop RProperty
function prototype:relay(prop)
  self:set_ctx_and_recalc(relay, prop, { prop })
end

---@param default AnyBasic?
---@return RProperty
function module.new(default)
  local rprop = setmetatable({}, metatable)
  rprop:ctr(default)
  return rprop
end

ReactiveBase.mixin_into(prototype, CLASS_NAME)
script.register_metatable(MT_PREFIX .. CLASS_NAME, metatable)
return module
