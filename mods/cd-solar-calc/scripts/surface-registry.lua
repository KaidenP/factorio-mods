---@class (exact) SurfaceRegistryEntry
---@field exist boolean
---@field surface_index? uint32
---@field params? SurfaceParams

---@alias SurfaceRegistry table<string, SurfaceRegistryEntry>
local SurfaceRegistry = {}

---@return SurfaceRegistry
function SurfaceRegistry.get_registry()
  return storage.surface_registry_rsreg.value --[[@as SurfaceRegistry]]
end

---@param registry SurfaceRegistry
---@param surface LuaSurface
---@param defer_params_init? boolean
---@return boolean
local function try_add_new_surface_into_registry(registry, surface, defer_params_init)
  if surface.platform then
    return false
  end
  if script.active_mods["aai-signal-transmission"] then
    if surface.name == "aai-signals" then
      return false
    end
  end
  if script.active_mods["space-exploration"] then
    if Utils.startswith(surface.name, "starmap-") or Utils.startswith(surface.name, "spaceship-") then
      return false
    end
  end
  local name, surface_index
  if surface.planet then
    -- use planet prototype's name because in reinit we build registry with prototypes first
    name = surface.planet.prototype.name
  else
    surface_index = surface.index
    name = surface.name
  end
  local params
  if not defer_params_init then
    params = SurfaceParams.get_surface_params(surface)
  end
  registry[name] = { exist = true, surface_index = surface_index, params = params }
  return true
end

function SurfaceRegistry.reinit()
  local registry = {}
  for name, loc in pairs(prototypes.space_location) do
    if loc.type == "planet" then
      registry[loc.name] = { exist = true, params = SurfaceParams.get_surface_params_from_2_0_proto(loc) }
    end
  end
  for _, surface in pairs(game.surfaces) do
    try_add_new_surface_into_registry(registry, surface, false)
  end
  if storage.surface_registry_rsreg then
    storage.surface_registry_rsreg:set(registry)
  else
    storage.surface_registry_rsreg = RProperty.new(registry)
  end
end

---@param surface_name string
---@param registry_entry SurfaceRegistryEntry
---@return SurfaceParams
local function generate_params(surface_name, registry_entry)
  local surface = game.get_surface(surface_name)
  if not surface then
    error("Tried to get parameters for a deleted(non-existent) surface!")
  end
  registry_entry.params = SurfaceParams.get_surface_params(surface)
  return registry_entry.params
end

---@param surface LuaSurface
function SurfaceRegistry.add_new(surface)
  local registry = SurfaceRegistry.get_registry()
  if try_add_new_surface_into_registry(registry, surface, true) then
    storage.surface_registry_rsreg:set(registry, false, true)
  end
end

---@param event EventData.on_surface_renamed
function SurfaceRegistry.rename_surface(event)
  local registry = SurfaceRegistry.get_registry()
  local entry = registry[event.old_name]
  registry[event.old_name] = nil
  entry.params.name = event.new_name
  registry[event.new_name] = entry
  storage.surface_registry_rsreg:set(registry, false, true)
end

---@param surface_index uint32
function SurfaceRegistry.surface_deleted(surface_index)
  local registry = SurfaceRegistry.get_registry()
  for name, entry in pairs(registry) do
    if entry.surface_index == surface_index then
      registry[name] = nil
      storage.surface_registry_rsreg:set(registry, false, true)
      return
    end
  end
end


---@param surface_name string
---@return SurfaceParams
function SurfaceRegistry.get_params_for_surface(surface_name)
  local registry_entry = SurfaceRegistry.get_registry()[surface_name]
  return registry_entry.params or generate_params(surface_name, registry_entry)
end

return SurfaceRegistry
