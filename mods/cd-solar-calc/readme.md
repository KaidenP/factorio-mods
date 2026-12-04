# Solar Calculator (cd-solar-calc)

A solar power calculator for Factorio 2.1. It answers the two questions every
solar-powered factory asks:

1. **"How much power do my panels actually produce?"** — tell it what you have
   (or plan to build) and it shows the real average output after accounting for
   the day/night cycle and accumulator storage.
2. **"How many panels and accumulators do I need?"** — give it a target average
   and it computes the exact counts, including the correct panel-to-accumulator
   ratio for the surface you are on.

This is a fork of [Solar Calculator by Kaktusbot](https://mods.factorio.com/mod/solar-calc)
(version 0.5.72), updated for **Factorio 2.1**.

> **Why the fork?** The original is maintained for Factorio 2.0. This fork keeps
> the same functionality but targets the 2.1 game version and ships under the
> `cd-solar-calc` name so it can coexist with other `cd-*` mods in this
> repository.

---

## What it does differently from naive math

The in-game "max output" number on a solar panel is its **peak** output at full
sunlight. Real solar power is lower, because:

- Dawn and dusk ramp the output up and down.
- Night produces nothing.
- The ratio of day to night differs per surface/planet.

Solar Calculator works in **average power** (the number that actually matters
for keeping your factory running) and derives the peak power and accumulator
capacity needed to back it. For each surface it computes:

- **average-to-peak ratio** — what fraction of peak power you get on average, and
- **capacity-to-peak ratio** — how much accumulator capacity you need per unit
  of peak power to smooth the day/night cycle.

Both are derived from the surface's dawn/dusk/night/day durations and its solar
power multiplier, so the results are correct on Nauvis, on every Space Age
planet, and on modded surfaces alike.

---

## Features

- **Average-power calculator** — shows peak power, real average power, and
  accumulator capacity for the selected setup, live as you edit it.
- **Reverse calculator** — enter a desired average (W, kW, MW, GW…) and the mod
  adjusts panel and accumulator counts to meet it.
- **Balancing** — one click makes accumulators optimal for your panels, or makes
  panels optimal for your accumulators.
- **Full Space Age support** — works per planet/surface, respects each
  location's solar multiplier and day/night cycle, and handles surfaces with
  frozen daytime (where accumulators are pointless).
- **Quality support** — panels and accumulators of any quality are understood,
  using the game's own quality multiplier values.
- **Modded entities** — any prototype of type `solar-panel` or `accumulator`
  can be selected, not just the vanilla ones.
- **Presets** — save named scenarios, each pinned to a location, so you can
  compare "Nauvis starter", "Vulcanus mid-game", and "space platform" setups
  side by side.
- **Selection tool** — drag over a power pole / panels / accumulators to read
  the actual panel and accumulator counts (per quality) of that electric
  network into the current block.
- **Pinnable, movable window** — keep it open and drag it around; pin it so it
  stays put while you play.

---

## How to use

### Opening the calculator

- Click the **Solar Calculator button** in the top-left button bar, or
- assign a key to the **"Open/Close solar calculator window"** control in the
  game's Controls settings (the mod adds a custom input + a shortcut bar button).

You can show/hide the top-left button from **Mod settings → Per player**.

### Reading the window

The window is split into two columns:

- **Left column**
  - **Location** — a drop-down of every planet and surface in the game, plus a
    read-out of the solar day length and solar power multiplier for the
    selected one.
  - **Presets** — create, rename, clone, and delete named setups. The
    magnifying-glass button starts the selection tool.
- **Right column**
  - **Current power** — the live results: *Peak*, *Average*, and *Capacity*.
    When accumulators are under- or over-provisioned, the average/capacity
    figures show a red/green percentage so you can see how far off the ideal
    ratio you are.
  - **Desired** — a number field with a unit selector. Type a value and press
    Enter (or the ✓ button) to adjust counts to hit that average.
  - **Balance** — the two arrow buttons next to it: one balances panels to the
    current accumulators, the other balances accumulators to the current panels.
  - **Flex block** — the editable list of panel/accumulator rows.

### Setting up a block

Each block is a list of rows; every row is one entity type + quality + count:

1. Click the **choose-elem button** on a row and pick a solar panel or
   accumulator (including its quality).
2. Type a count into the text field.
3. The block automatically grows a new row when the last one is filled, so you
   can mix several panel/accumulator types in one calculation.

Use the **radio button** on a row to mark it as the row that the *Desired* and
*Balance* tools modify when they need to add/remove entities.

### Using the selection tool

1. Open a preset.
2. Click the **count-from-selection** button (magnifying glass) in the presets
   header.
3. Drag a selection over part of an electric network (any poles, panels, or
   accumulators on it work).
4. The current block is filled with the real counts of every solar panel and
   accumulator in that network, split by quality.

If the selection touches more than one electric network (or none), the mod
reports an error instead of guessing.

---

## The model (what the numbers mean)

For a surface with dawn, day, dusk, and night, the calculator derives:

- `average-to-peak ratio = (sunrise + sunset + 2 × day) / (2 × ticks-per-day)`
- `capacity-to-peak ratio` from that average and the night length.

Then:

- **Peak power** = sum of every panel's peak output (scaled by quality and the
  surface's solar multiplier).
- **Ideal average** = peak × average-to-peak ratio.
- **Ideal capacity** = peak × capacity-to-peak ratio.
- **Real average** = the ideal average, reduced when the installed accumulator
  capacity cannot buffer the full night (the mod solves the quadratic for the
  actual sustained average in that case).

On surfaces with **frozen daytime**, the average equals the peak and the
capacity requirement is zero, so the balancing controls are disabled — exactly
as they should be for, say, a space platform or an always-day modded surface.

All quality and surface values are read from the game's own prototypes
(`quality.*.accumulator_capacity_multiplier`, surface solar multipliers, and
day/night cycle properties), so the results stay correct with modded or
future-balanced content.

---

## Dependencies

- **base >= 2.1.0** (Factorio 2.1)
- **[flib](https://mods.factorio.com/mod/flib) >= 0.15.0** — the Factorio
  Library, used for the mod's GUI styling and its `mod-gui` button helper.

Both are required and must be installed for the mod to load.

---

## Compatibility

- **Factorio 2.1** (Space Age and non-DLC saves).
- Space Exploration (2.0) is supported for its planets, as in the original.
- Any mod that adds `solar-panel` or `accumulator` prototypes is automatically
  supported.
- Surfaces with frozen/always daytime, and surfaces without a planet, are
  handled explicitly.

---

## Attribution & license

This mod is a fork of
[Solar Calculator](https://mods.factorio.com/mod/solar-calc) by **Kaktusbot**,
released under the **MIT License**. The fork preserves the original code and
graphics and is itself distributed under the MIT License.

- Original mod: <https://mods.factorio.com/mod/solar-calc>
- Original author: Kaktusbot
- Fork: `cd-solar-calc` in <https://github.com/KaidenP/factorio-mods>

See `LICENSE.txt` for the full license text.
