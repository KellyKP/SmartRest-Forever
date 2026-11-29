<p align="center"><img src="docs/logo.png" width="160" alt="SmartRest icon"></p>

# SmartRest

A small addon for **WoW: Forever** (interface 16001) that keeps four character macros, **Food**, **Drink**, **Health Pot** and **Mana Pot**, pointed at the best item in your bags. Put them on your action bars or crossbar once and SmartRest handles the rest.

## Features

- **Always the best item.** Each macro uses the item with the largest restore amount that you can use at your level.
  - **Food**: food that restores health while you sit.
  - **Drink**: drinks that restore mana while you sit (items that restore both count as Drink).
  - **Health Pot / Mana Pot**: the strongest healing or mana potion you carry.
- **Buff food stays in your bags.** Food and Drink skip anything that also gives a buff (Well Fed and similar). You can turn this off.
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

## Releasing (for maintainers)

Releases are built by the [BigWigs packager](https://github.com/BigWigsMods/packager) GitHub Action in `.github/workflows/release.yml`.

1. One time: add `## X-Curse-Project-ID: <your project id>` to `SmartRest.toc`, and add a repository secret named `CF_API_KEY` with a CurseForge API token (CurseForge > Account > API Tokens).
2. Update `## Version:` in the `.toc` and add an entry to `CHANGELOG.md`.
3. Tag and push: `git tag v1.0.1 && git push --tags`.

The action builds `SmartRest-<tag>.zip`, uploads it to CurseForge, and creates a GitHub release.

## License

[MIT](LICENSE)
