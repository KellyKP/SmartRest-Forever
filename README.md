<p align="center"><img src="docs/logo.png" width="160" alt="SmartRest icon"></p>

# SmartRest

A small addon for **WoW: Forever** (interface 16001) that keeps four character macros, **Food**, **Drink**, **Health Pot** and **Mana Pot**, pointed at the best item in your bags. Put them on your action bars or crossbar once and SmartRest handles the rest.

## Features

- **Always the best item.** Each macro uses the item with the largest restore amount that you can use at your level.
  - **Food**: food that restores health while you sit.
  - **Drink**: drinks that restore mana while you sit (items that restore both count as Drink).
  - **Health Pot / Mana Pot**: the strongest healing or mana potion you carry.
- **Buff food counts too.** Food that also gives Well Fed (or a drink with a buff) is used like any other, as long as it heals or restores mana.
- **On-screen warnings.**
  - Pressing Food or Drink in combat: *"Can't eat in combat!"* / *"Can't drink in combat!"*
  - Pressing any macro with nothing usable in your bags: *"Out of food!"*, *"Out of drinks!"*, *"Out of health potions!"*, *"Out of mana potions!"*. This also works when you use your last potion mid-fight.
- **Protected items.** Mark any item as **Never consume**, or **Reserve** a quantity so SmartRest only uses it while you own more than that.
- **Combat-safe.** Macros are only rewritten out of combat. Bag changes during a fight are applied when combat ends.
- Quest items are avoided by default.

## Usage

1. Log in. SmartRest creates the four character macros.
2. Open `/macro` and drag **Food**, **Drink**, **Health Pot** and **Mana Pot** onto your bars.
3. Done. Open the settings at **Options > AddOns > SmartRest** or with `/smartrest`.

### Commands

| Command | What it does |
| --- | --- |
| `/smartrest` or `/sr` | Open the settings page |
| `/smartrest scan` | Update the macros now |
| `/smartrest why` | Show what each macro picked, and why other items were skipped |
| `/smartrest never <item>` | Never use this item |
| `/smartrest reserve <item> <amount>` | Keep this many; only use extras |
| `/smartrest allow <item>` | Remove a protection rule |
| `/smartrest protected` | List protection rules |

`<item>` is an item ID or a shift-clicked item link.

## Known limits

- English item tooltips only.
- Protection rules are set on the settings page or with commands, not from the controller bag menu.

## Installing

Install from CurseForge, or download the zip from [Releases](../../releases) and extract the `SmartRest` folder into `World of Warcraft\_forever_\Interface\AddOns`.

## Releasing

1. Update `## Version:` in `SmartRest.toc` and add an entry to `CHANGELOG.md`.
2. Zip the addon so the zip holds a `SmartRest` folder with the `.toc`, the `.lua` files, `LICENSE`, `CHANGELOG.md` and `Media` (leave out everything `.pkgmeta` ignores).
3. Upload the zip to CurseForge and attach it to a GitHub release.

## License

[MIT](LICENSE)
