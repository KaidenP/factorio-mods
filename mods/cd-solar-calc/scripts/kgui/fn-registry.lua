---@class FnRegistry
local FnRegistry = {}

---@type table<string, function>
local functions = {}

---@type table<function, string>
local functions_reverse = {}

---@param class_name string
---@param fn_name string
---@param fn function
function FnRegistry.register(class_name, fn_name, fn)
  local name = class_name .. "_" .. fn_name
  if functions[name] then
    error("Function with this name already registered!")
  end

  functions[name] = fn
  functions_reverse[fn] = name
end

---@param fn function
---@return string
function FnRegistry.get_name(fn)
  return functions_reverse[fn] or error("Function is not registered!")
end

---@param name string
---@return function
function FnRegistry.get(name)
  return functions[name] or error("No function with this name!")
end

return FnRegistry
