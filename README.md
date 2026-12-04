# Larger Cargo Rockets

[![Mod Portal version](https://img.shields.io/factorio-mod-portal/v/larger-cargo-rockets)](https://mods.factorio.com/mod/larger-cargo-rockets)
[![Factorio version](https://img.shields.io/factorio-mod-portal/factorio-version/larger-cargo-rockets)](https://mods.factorio.com/mod/larger-cargo-rockets)
[![Downloads](https://img.shields.io/factorio-mod-portal/dt/larger-cargo-rockets)](https://mods.factorio.com/mod/larger-cargo-rockets)
[![License: MIT + Factorio assets exception](https://img.shields.io/badge/license-MIT%20%2B%20Factorio%20assets-blue.svg)](LICENSE)

A Factorio 2.1 mod that adds a second, high-capacity rocket silo which builds bigger cargo rockets. They lift more per launch but cost more rocket parts to build, and they use the classic rocket artwork from Factorio 1.x.

Built around the rocket capacity changes in Factorio 2.1 ([Friday Facts #441](https://factorio.com/blog/post/fff-441)).

## Features

* **Cargo Rocket Silo:** a separate silo with its own item, recipe, entity and technology. The vanilla Rocket Silo is left untouched, so you can run both side by side.
* **Bigger payloads:** cargo rockets carry more than a standard rocket, in exchange for a higher rocket part cost per launch.
* **Configurable:** lift capacity and launch cost can both be tuned in the mod settings, so you can pick your own rocket size.
* **Quality scaling:** the Cargo Rocket Silo scales with quality in the same way as the vanilla silo.
* **Rocket part productivity:** productivity research applies to cargo rockets too.
* **Classic look:** an optional Factorio 1.x rocket sprite, using the full classic silo sprite set with matching flames and launch offsets.

## Settings

All settings are under **Settings > Mod settings > Startup**, so changing them requires a game restart.

| Setting | What it does |
|---|---|
| Cargo rocket capacity | How much a single cargo rocket can lift |
| Cargo rocket launch cost | How many rocket parts are needed to build one cargo rocket |
| Classic cargo rocket sprite | Use the Factorio 1.x rocket graphics for cargo rockets |

## Requirements

* **Factorio 2.1**

## Installation

**In game (recommended)**

1. Open **Mods** from the main menu.
2. Search for **Larger Cargo Rockets** and click **Install**.

**From the Mod Portal**

Download the latest release from the [Mod Portal page](https://mods.factorio.com/mod/larger-cargo-rockets) and drop the `.zip` into your mods folder:

| OS | Mods folder |
|---|---|
| Windows | `%appdata%\Factorio\mods` |
| macOS | `~/Library/Application Support/factorio/mods` |
| Linux | `~/.factorio/mods` |

**From source**

Clone this repository into your mods folder. The folder name must match the mod name and version in `info.json` (for example `larger-cargo-rockets_1.2.6`), or be zipped with that name.

## Usage

1. Research the **Cargo Rocket Silo** technology. It always requires space science packs.
2. Craft and place a **Cargo Rocket Silo**.
3. Supply it like a normal rocket silo. It builds cargo rockets from rocket parts, and each launch carries the larger payload set in the mod settings.

## Changelog

### 1.2.6 (2026-07-07)

* Fixed rocket part productivity so it also applies to cargo rockets.

### 1.2.5 (2026-07-03)

* Removed unused helper functions and startup setting references.
* Fixed the classic cargo rocket sprite startup setting not being read correctly.

### 1.2.4 (2026-07-03)

* Cargo rocket visuals now use the full classic rocket silo sprite set.
* Fixed a mix of old and new visuals by replacing the flame animations and launch offsets.
* The vanilla Rocket Silo is unchanged.

### 1.2.3 (2026-07-03)

* Replaced the placeholder cargo rocket sprite with Factorio 1.x rocket graphics.

### 1.2.0 (2026-07-03)

* Added a private cargo rocket entity and a hidden cargo rocket part recipe for the Cargo Rocket Silo.
* Added an option for a classic 1.1 style rocket sprite.
* Cargo rocket research now always requires space science packs.

### 1.1.0 (2026-07-03)

* Added a separate Cargo Rocket Silo item, recipe, entity and technology.
* Cargo rocket capacity and launch cost are now configurable.
* The vanilla Rocket Silo is unchanged.

### 1.0.0 (2026-07-03)

* Initial release.

## Credits

* Mod by **ShaneS15_**
* Classic rocket graphics are Factorio 1.x assets by Wube Software.

## Feedback

Bug reports and suggestions are welcome, either as a GitHub issue or on the [Mod Portal discussion page](https://mods.factorio.com/mod/larger-cargo-rockets/discussion).

## License

Code is released under the MIT License. Graphics taken from Factorio remain the property of Wube Software and are covered by the Factorio assets exception, so they may only be used within Factorio mods. See [LICENSE](LICENSE) for details.
