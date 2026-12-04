local Utils = {}

local MAX_PREFIX = 4
Utils.prefixes = {
  [0] = "",
  [1] = "si-prefix-symbol-kilo",
  [2] = "si-prefix-symbol-mega",
  [3] = "si-prefix-symbol-giga",
  [4] = "si-prefix-symbol-tera",
  --- let's be real
  -- [5] = "si-prefix-symbol-peta",
  -- [6] = "si-prefix-symbol-exa",
  -- [7] = "si-prefix-symbol-zetta",
  -- [8] = "si-prefix-symbol-yotta"
}

Utils.units = {
  ["W"] = "si-unit-symbol-watt",
  ["J"] = "si-unit-symbol-joule"
}

-- http://lua-users.org/wiki/SimpleRound
---@param num number
---@param numDecimalPlaces number
---@return number
function Utils.round(num, numDecimalPlaces)
  local mult = 10 ^ (numDecimalPlaces or 0)
  return math.floor(num * mult + 0.5) / mult
end

---@param unit "W" | "J"
---@return LocalisedString[]
function Utils.get_suffixes_array(unit)
  local array = {}
  for i, prefix in ipairs(Utils.prefixes) do
    array[i] = { "", { prefix }, { Utils.units[unit] } }
  end
  return array
end


---@param num number
---@param next1000exp? number use next SI prefix
---@return number, number
function Utils.format_number_to_num_mul_base1000exp(num, next1000exp)
  local divisor
  next1000exp = next1000exp or 0
  local max_exp = MAX_PREFIX - next1000exp
  for i = 0, max_exp do
    divisor = 1000 ^ i
    local divided = num / divisor
    if divided < 1000 or i == max_exp then
      return Utils.round(divided, 2), i + next1000exp
    end
  end
  error("UNREACHABLE")
end

---@param num number
---@param unit "W" | "J"
---@param prefix_index number
---@return LocalisedString
function Utils.format_number_with_prefix(num, unit, prefix_index)
  return {
    "",
    num,
    { Utils.prefixes[prefix_index] },
    { Utils.units[unit] }
  }
end

---@param num number
---@param unit "W" | "J"
---@param next1000exp? number use next SI prefix
---@return LocalisedString
function Utils.prefix_number(num, unit, next1000exp)
  num, next1000exp = Utils.format_number_to_num_mul_base1000exp(num, next1000exp)
  return Utils.format_number_with_prefix(num, unit, next1000exp)
  -- local exp
  -- local prefix_size
  -- for i = 0, 8 do
  --   exp = 3 * i
  --   prefix_size = 10^exp
  --   local prefixed_num = num / prefix_size
  --   if prefixed_num < 1000 or i == 8 then
  --     return {
  --       "",
  --       formatting.round(prefixed_num, 2),
  --       {formatting.prefixes[prefix_size]},
  --       {formatting.units[unit]}
  --     }
  --   end
  -- end
end

function Utils.get_percent_diff(a, b)
  local percent = Utils.round((a / b) * 100 - 100, 2)
  local percent_str = (percent > 0 and "+" .. tostring(percent) or tostring(percent)) .. "%"
  return percent_str
end

-- a*x*x + b*x = c
function Utils.solve_quadratic(a, b, c)
  local sqrtD = math.sqrt(b * b + 4 * a * c)
  local a2 = a * 2
  local x1 = (sqrtD - b) / a2
  local x2 = (-sqrtD - b) / a2
  return math.max(x1, x2)
end

function Utils.create_line(p_x, p_y, v_x, v_y)
  local a = v_y / v_x
  local b = p_y - p_x * a
  return a, b
end

function Utils.solve_two_lines_cross_point(a1, b1, a2, b2)
  local x = (b2 - b1) / (a1 - a2)
  local y = a1 * x + b1
  return x, y
end

-- a1*x1+a2*x2=a3
-- b1*x1+b2*x2=b3
function Utils.solve_linear_system(matrix)
  local a1 = matrix.a1
  -- Panel block not having panels is nonsense, so this is unnecessary
  -- if a1 == 0 then
  --   matrix.b1, a1, matrix.a2, matrix.b2, matrix.a3, matrix.b3 = 0, matrix.b1, matrix.b2, matrix.a2, matrix.b3, matrix.a3
  -- end
  local a2 = matrix.a2
  local a3 = matrix.a3
  local c = matrix.b1 / a1
  local x2 = (matrix.b3 - c * a3) / (matrix.b2 - c * a2)
  return (a3 - x2 * a2) / a1, x2
end

-----------------------------------------------------
-- a1*x1+a2*x2=a3
-- b1*x1+b2*x2=b3
local function solve(matrix)
  local a1 = matrix.a1
  if a1 == 0 then
    a1 = matrix.b1
    matrix.b1 = 0
    matrix.a2, matrix.b2 = matrix.b2, matrix.a2
    matrix.a3, matrix.b3 = matrix.b3, matrix.a3
  end
  local a2 = matrix.a2
  local a3 = matrix.a3
  local c = matrix.b1 / a1
  local x2 = (matrix.b3 - c * a3) / (matrix.b2 - c * a2)
  return (a3 - x2 * a2) / a1, x2
end

-- local m = {
--   a1 = 50, a2 = 1000, a3 = 600, -- MW
--   b1 = 0, b2 = 10, b3 = 42 -- GJ
-- }
-- print((m.a1 / m.b1) * 0.07)
-- print((m.a2 / m.b2) * 0.07)
-- print((m.a3 / m.b3) * 0.07)
-- print(solve(m))
-----------------------------------------------------

---@param ticks number
---@return number
function Utils.ticks_to_seconds(ticks)
  return Utils.round(ticks / 60, 2)
end

---@param ticks number
---@return string
function Utils.ticks_to_minutes_seconds(ticks)
  local total_seconds = ticks / 60
  local minutes = math.floor(total_seconds / 60)
  local seconds = Utils.round(total_seconds - minutes * 60, 0)

  return minutes .. ":" .. string.format("%02d", seconds)--- seconds ---.. "." .. string.sub(string.format("%.2f", ms), 3)
end

-- ---@param entities BlueprintEntity[]
-- function Utils.read_blueprint_entities_into_deserializable(entities)
--   local panels_count = {}
--   local accums_count = {}
--   for _, entity in ipairs(entities) do
--     entity = game.entity_prototypes[entity.name]
--     if entity.type == "solar-panel" then
--       local sub = panels_count[entity.name]
--       if not sub then
--         panels_count[entity.name] = { elem = entity, count = 1 }
--       else
--         sub.count = sub.count + 1
--       end
--     elseif entity.type == "accumulator" then
--       local sub = accums_count[entity.name]
--       if not sub then
--         accums_count[entity.name] = { elem = entity, count = 1 }
--       else
--         sub.count = sub.count + 1
--       end
--     end
--   end
--   return {
--     is_flex = false,
--     is_panels_checked = false,
--     is_accums_checked = false,
--     count = 1,
--     accums = accums_count,
--     panels = panels_count
--   }
-- end


---@param str string
---@param val string
---@return boolean
function Utils.startswith(str, val)
  return string.sub(str, 1, string.len(val)) == val
end

return Utils
