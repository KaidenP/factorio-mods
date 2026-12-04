local SurfaceParams = {}


---@param surface_params SurfaceParams
---@return number
local function calc_surface_avg_to_peak_ratio(surface_params)
  return (surface_params.sunrise_len + surface_params.sunset_len + 2 * surface_params.day_len)
      / (2 * surface_params.ticks_per_day)
end


---@param surface_params SurfaceParams
---@return number
local function calc_surface_cap_to_peak_ratio(surface_params)
  local avg_to_peak = surface_params.avg_to_peak_ratio
  return (avg_to_peak * avg_to_peak * ((surface_params.sunrise_len + surface_params.sunset_len) / 2)
    + avg_to_peak * surface_params.night_len) / 60
end


---@param surface LuaSurface
---@return SurfaceParams
function SurfaceParams.get_surface_params(surface)
  ---@class SurfaceParams
  ---@field name string
  ---@field avg_to_peak_ratio number
  ---@field cap_to_peak_ratio number
  ---@field frozen_daytime_multiplier? number
  local surface_params = {
    name = surface.name,
    solar_power_multiplier = surface.solar_power_multiplier * ((surface.get_property("solar-power") or 100) / 100),
    ticks_per_day = surface.ticks_per_day
  }

  local day_start = surface.dawn
  local sunset_start = surface.dusk
  local night_start = surface.evening
  local sunrise_start = surface.morning

  surface_params.sunset_len = surface.ticks_per_day * (night_start - sunset_start)
  surface_params.night_len = surface.ticks_per_day * (sunrise_start - night_start)
  surface_params.sunrise_len = surface.ticks_per_day * (day_start - sunrise_start)
  surface_params.day_len = surface.ticks_per_day
      - surface_params.sunset_len
      - surface_params.night_len
      - surface_params.sunrise_len

  surface_params.is_frozen_daytime = surface.always_day or surface.freeze_daytime
  if surface_params.is_frozen_daytime then
    surface_params.avg_to_peak_ratio = 1
    surface_params.cap_to_peak_ratio = 0
    if surface.always_day then
      surface_params.frozen_daytime_multiplier = 1
    else
      local daytime = surface.daytime
      if daytime < sunset_start then
        surface_params.frozen_daytime_multiplier = 1
      elseif daytime < night_start then
        surface_params.frozen_daytime_multiplier = 1 - ((daytime - sunset_start) / (night_start - sunset_start))
      elseif daytime < sunrise_start then
        surface_params.frozen_daytime_multiplier = 0
      elseif daytime < day_start then
        surface_params.frozen_daytime_multiplier = (daytime - sunrise_start) / (day_start - sunrise_start)
      else
        surface_params.frozen_daytime_multiplier = 1
      end
    end
  else
    surface_params.avg_to_peak_ratio = calc_surface_avg_to_peak_ratio(surface_params)
    surface_params.cap_to_peak_ratio = calc_surface_cap_to_peak_ratio(surface_params)
  end

  surface_params.real_solar_power = surface_params.solar_power_multiplier *
      (surface_params.frozen_daytime_multiplier or 1)

  return surface_params
end

---@param proto LuaSpaceLocationPrototype
---@param prop_name string
---@return any
local function get_surface_property(proto, prop_name)
  return proto.surface_properties[prop_name] or prototypes.surface_property[prop_name].default_value
end

---@param proto LuaSpaceLocationPrototype
---@return SurfaceParams
function SurfaceParams.get_surface_params_from_2_0_proto(proto)

  -- seems to be the same for Space Age DLC planets
  local day_start = 0.75
  local sunset_start = 0.25
  local night_start = 0.45
  local sunrise_start = 0.55

  local surface_params = {
    name = proto.name,
    solar_power_multiplier = get_surface_property(proto, "solar-power") / 100.0,
    ticks_per_day = get_surface_property(proto, "day-night-cycle")
  }
  surface_params.sunset_len = surface_params.ticks_per_day * (night_start - sunset_start)
  surface_params.night_len = surface_params.ticks_per_day * (sunrise_start - night_start)
  surface_params.sunrise_len = surface_params.ticks_per_day * (day_start - sunrise_start)
  surface_params.day_len = surface_params.ticks_per_day
      - surface_params.sunset_len
      - surface_params.night_len
      - surface_params.sunrise_len

  ---@cast surface_params SurfaceParams
  surface_params.avg_to_peak_ratio = calc_surface_avg_to_peak_ratio(surface_params)
  surface_params.cap_to_peak_ratio = calc_surface_cap_to_peak_ratio(surface_params)

  surface_params.real_solar_power = surface_params.solar_power_multiplier *
      (surface_params.frozen_daytime_multiplier or 1)

  return surface_params
end

return SurfaceParams
