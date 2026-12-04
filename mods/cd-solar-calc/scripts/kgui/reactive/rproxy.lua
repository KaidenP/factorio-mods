local fnRegGet = require("scripts.kgui.fn-registry").get
local ReactiveBase = require("scripts.kgui.reactive.reactive-base")

local CLASS_NAME = "RProxy"

---@class ModuleRProxy
local module = {}

---@class (exact) RProxy: ReactiveBase
local prototype = {}
local metatable = {
  __index = prototype
}

function prototype:ctr()
  self:base_ctr()
end

function prototype:update()
  if self.recalc_fn_name then
    ---@type recalc_fn
    local recalc_fn = fnRegGet(self.recalc_fn_name)
    recalc_fn(self.recalc_ctx)
  end
end

function module.new()
  local rproxy = setmetatable({}, metatable)
  rproxy:ctr()
  return rproxy
end

ReactiveBase.mixin_into(prototype, "RProxy")
script.register_metatable(MT_PREFIX .. CLASS_NAME, metatable)
return module
