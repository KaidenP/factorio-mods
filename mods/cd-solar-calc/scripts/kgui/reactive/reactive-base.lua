local fnRegGet
local fnRegGetName
do
  local FnReg = require("scripts.kgui.fn-registry")
  fnRegGet = FnReg.get
  fnRegGetName = FnReg.get_name
end

---@alias Set<T> { [T]: true }
---@alias Array<T> { [integer]: T }

---@class ModuleReactiveBase
local module = {}

---@alias recalc_fn fun(recalc_ctx: Any): AnyBasic?
---@alias r_event_handler_for_gui_fn fun(elem: LuaGuiElement, ctx: AnyBasic?)

---@class (exact) ReactiveBase
---@field private subscribed_to Set<ReactiveBase>
---@field private subscribers Set<ReactiveBase>
---@field protected recalc_ctx? Any
---@field protected recalc_fn_name? string
---@field private elem? LuaGuiElement
---@field private r_event_handler_for_gui_name? string
---@field private update fun(self: ReactiveBase) abstract
---@field _class_ "RProperty" | "RCollection" | "RProxy" abstract
local prototype = {}

---@protected
function prototype:base_ctr()
  self.subscribed_to = {}
  self.subscribers = {}
end

---@generic T
---@param set Set<T>
---@return Array<T>?, integer?
local function shallow_copy_set(set)
  local entry = next(set)
  if entry then
    local array = { entry }
    local size = 1
    entry = next(set, entry)
    while entry do
      size = size + 1
      array[size] = entry
      entry = next(set, entry)
    end
    return array, size
  end
end

---@private
---@param extra_data_for_gui? AnyBasic
function prototype:notify_gui(extra_data_for_gui)
  if self.elem then
    assert(self.r_event_handler_for_gui_name, "elem and r_event_handler_for_gui_fn must both be set!")
    ---@type r_event_handler_for_gui_fn
    local r_event_handler = fnRegGet(self.r_event_handler_for_gui_name)
    if self._class_ == "RProperty" then
      ---@cast self RProperty
      r_event_handler(self.elem, self.value)
    elseif self._class_ == "RCollection" then
      ---@cast self RCollection
      if not extra_data_for_gui then
        ---@type CollectionChangedEvent
        extra_data_for_gui = { collection = self }
      end
      r_event_handler(self.elem, extra_data_for_gui)
    else
      ---@cast self RProxy
      error("Can't bind RProxy to gui")
    end
  end
end

---@protected
---@param skip_gui_update? boolean
---@param extra_data_for_gui? AnyBasic
function prototype:notify_subscribers(skip_gui_update, extra_data_for_gui)
  local subscribers = shallow_copy_set(self.subscribers)
  if subscribers then
    for i = 1, #subscribers do
      subscribers[i]:update()
    end
  end

  if not skip_gui_update then
    self:notify_gui(extra_data_for_gui)
  end
end

---@public
---@param elem LuaGuiElement
---@param r_event_handler_for_gui_fn r_event_handler_for_gui_fn
function prototype:bind_gui_elem(elem, r_event_handler_for_gui_fn)
  if self.elem then
    error("Tried to rebind element!!!")
  end

  self.elem = elem
  self.r_event_handler_for_gui_name = fnRegGetName(r_event_handler_for_gui_fn)
  self:notify_gui()
end

---@public
function prototype:unbind_gui_elem()
  self.elem = nil
  self.r_event_handler_for_gui_name = nil
end

---@public
---@param recalc_fn recalc_fn
---@param recalc_ctx any
---@param subscribe_to Array<ReactiveBase>? if nil then it don't clears subscriptions
function prototype:set_ctx_and_recalc(recalc_fn, recalc_ctx, subscribe_to)
  self.recalc_fn_name = fnRegGetName(recalc_fn)
  self.recalc_ctx = recalc_ctx

  if subscribe_to then
    self:clear_subscriptions()
    for i = 1, #subscribe_to do
      self:subscribe_to(subscribe_to[i])
    end
  end

  self:update()
end

---@public
---@param other ReactiveBase
function prototype:subscribe_to(other)
  if self.subscribed_to[other] then
    error("Already subscribed!")
  end

  self.subscribed_to[other] = true
  other.subscribers[self] = true
end

---@public
---@param other ReactiveBase
function prototype:unsubscribe_from(other)
  if not self.subscribed_to[other] then
    error("Not subscribed to remove!")
  end

  self.subscribed_to[other] = nil
  other.subscribers[self] = nil
end

---@public
function prototype:clear_subscriptions()
  for subscription, _ in pairs(self.subscribed_to) do
    self:unsubscribe_from(subscription)
  end
end

---@param other_prototype ReactiveBase
---@param class_name "RProperty" | "RCollection" | "RProxy"
function module.mixin_into(other_prototype, class_name)
  other_prototype._class_ = class_name
  for key, value in pairs(prototype) do
    if type(value) == "function" then
      if not other_prototype[key] then
        other_prototype[key] = value
      else
        error("Such function already exists in metatable!")
      end
    end
  end
end

return module
