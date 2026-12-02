# DataDumper

A small Factorio mod that adds the **DataDumper** scenario. Start the scenario
and it writes the game's prototype data to JSON files in Factorio's
`script-output` folder (inside the Factorio [user data directory](https://wiki.factorio.com/User_data_directory)).

## What it produces

| File | When | Contents |
| --- | --- | --- |
| `script-output/cd-datadumper/data-raw.json` | At game startup (prototype stage) | The complete, fully-merged `data.raw` — every prototype of every type (items, recipes, technologies, entities, fluids, tiles, equipment, achievements, …) with all of its properties exactly as authored. |
| `script-output/cd-datadumper/dump.json` | When the DataDumper scenario starts (or when you run `/dump-data`) | The runtime view of the prototypes (the values the game actually uses), plus active mods and game metadata. |

`data-raw.json` is the most complete dump and is useful for inspecting prototype
definitions, writing generators, or diffing mods. `dump.json` reflects the final,
computed prototype values and is handy for checking things like item stack sizes,
recipe ingredients/products, and technology costs after all mods have applied.

## How to use

1. Enable the mod and restart Factorio (this also writes `data-raw.json`).
2. In the main menu go to **Single player → New game**, open the **Scenarios**
   tab and pick **DataDumper**.
3. Play/start the scenario. `dump.json` is written immediately.
4. Re-dump at any time from the in-game console with `/dump-data`.

The output folder is `<user-data>/script-output/cd-datadumper/`. On Windows this
is usually `%APPDATA%\Factorio\script-output\cd-datadumper\`.

## Notes

- The mod is intentionally dependency-free and does not change gameplay.
- Dumps can be large (tens of MB with Space Age and many mods enabled).
- If `data-raw.json` fails to serialize (rare, caused by an unusual prototype
  value), the error is logged to `factorio-current.log`.
