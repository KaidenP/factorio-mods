---@class UnitVector
---@field [1] number power
---@field [2] number capacity

---@class SolarMath
local SolarMath = {}


---@param capacity_kj number
---@param surface_params SurfaceParams
---@return number
function SolarMath.get_ideal_peak(capacity_kj, surface_params)
  return capacity_kj / surface_params.cap_to_peak_ratio
end

---@param scaled_power_kw number
---@param surface_params SurfaceParams
---@return number
function SolarMath.get_ideal_cap(scaled_power_kw, surface_params)
  return scaled_power_kw * surface_params.cap_to_peak_ratio
end

---@param power_kw number
---@param capacity_kj number
---@param surface_params SurfaceParams
---@return PowerInfo
function SolarMath.get_info(power_kw, capacity_kj, surface_params)
  local ideal_avg, ideal_cap, real_avg, is_accum_limited
  if power_kw ~= 0 then
    power_kw = power_kw * surface_params.real_solar_power
    ideal_avg = power_kw * surface_params.avg_to_peak_ratio
    ideal_cap = SolarMath.get_ideal_cap(power_kw, surface_params)

    if capacity_kj >= ideal_cap then
      is_accum_limited = false
      real_avg = ideal_avg
    else
      is_accum_limited = true
      real_avg = Utils.solve_quadratic(
        (surface_params.sunset_len + surface_params.sunrise_len) / (power_kw * 2) / 60,
        surface_params.night_len / 60,
        capacity_kj)
    end
  else
    ideal_avg = 0
    ideal_cap = 0
    real_avg = 0
    is_accum_limited = false
  end

  ---@class PowerInfo
  local info = {
    real_avg = real_avg,
    ideal_avg = ideal_avg,
    ideal_cap = ideal_cap,
    peak_power = power_kw,
    capacity = capacity_kj,
    is_accum_limited = is_accum_limited
  }
  return info
end

return SolarMath
