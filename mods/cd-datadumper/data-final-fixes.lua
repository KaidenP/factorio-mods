-- data-final-fixes.lua — prototype (data) stage, final-fixes round.
--
-- Runs after every mod has defined and modified prototypes, so `data.raw`
-- contains the complete, fully-merged prototype set. We serialize it to JSON
-- and write it to the Factorio "script-output" folder.
--
-- Output: script-output/cd-datadumper/data-raw.json
--
-- This runs whenever the mod is enabled and the game loads prototypes (i.e.
-- at every startup), independent of the DataDumper scenario. It is the most
-- complete dump the mod produces: every prototype type, every property, in its
-- raw authored form.

local MOD_NAME = "cd-datadumper"
local OUTPUT_PATH = MOD_NAME .. "/data-raw.json"

local function write_data_raw()
  local ok, json = pcall(helpers.table_to_json, data.raw)
  if not ok then
    log(MOD_NAME .. ": could not serialize data.raw: " .. tostring(json))
    return
  end

  local wrote, err = pcall(helpers.write_file, OUTPUT_PATH, json, false)
  if not wrote then
    log(MOD_NAME .. ": could not write " .. OUTPUT_PATH .. ": " .. tostring(err))
    return
  end

  log(MOD_NAME .. ": wrote script-output/" .. OUTPUT_PATH .. " (" .. #json .. " bytes)")
end

write_data_raw()
