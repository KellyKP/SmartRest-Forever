<!-- Paste into the CurseForge description (Markdown). The banners load from GitHub, so push docs/ first. -->

A food, drink and potion addon for **World of Warcraft: Forever** that always reaches for the right item.

SmartRest keeps four macros, **Food**, **Drink**, **Health Pot** and **Mana Pot**, pointed at the best item in your bags. Drag them onto your bars once and forget about them: as you level, loot and eat, each button keeps using the best thing you're carrying, tells you when you're out, and leaves alone anything you're saving.

![Four smart macros](https://raw.githubusercontent.com/KellyKP/SmartRest-Forever/main/docs/cf/banner_macros.png)

- **Four macros that keep up with you.** Food, Drink, Health Pot and Mana Pot are made for each character. Put them on your action bars or crossbar once, and SmartRest keeps them pointed at the right item.
- **The best item wins.** Each button uses the item that restores the most, out of everything you can use at your level.
  - **Food** is food that heals you while you sit. Buff food (Well Fed and the like) counts too, as long as it heals.
  - **Drink** restores mana while you sit. Something that restores both counts as Drink.
  - **Health Pot** and **Mana Pot** use your strongest healing or mana potion.
- **It won't eat your materials.** Crafting reagents, like raw fish and cooking mats, are never used as Food or Drink, and quest items are left alone too.
- **Safe in combat.** Macros only change out of combat. Anything you loot during a fight goes into them as soon as it ends.

![Heads-up warnings](https://raw.githubusercontent.com/KellyKP/SmartRest-Forever/main/docs/cf/banner_warnings.png)

- **Out means out.** Press a button with nothing left and a message pops up on screen: "Out of food!", "Out of drinks!", "Out of health potions!" or "Out of mana potions!". It works mid-fight too.
- **A second look first.** Before saying you're out, the button checks your bags again. If you still have something it can use, it switches to it on the spot and tells you to press again.
- **No eating in combat.** Press Food or Drink in a fight and it tells you "Can't eat in combat!" or "Can't drink in combat!".
- **Empty buttons are easy to spot.** When you're out of something, its button shows a red X instead of a question mark, and goes back to the item as soon as you have one.
- Don't want the messages? Turn off **On-screen warnings** in the settings.

![Protected items](https://raw.githubusercontent.com/KellyKP/SmartRest-Forever/main/docs/cf/banner_protect.png)

- **Never consume.** Mark anything SmartRest should never use, like a stack you're saving for a raid.
- **Reserve.** Keep a number back: SmartRest only uses the item while you have more than that.
- **Allow** is the default for everything else.
- Set them on the settings page, where every consumable in your bags has a button that cycles through the three, or with commands. Rules are saved by item and shared by all your characters.

![Install](https://raw.githubusercontent.com/KellyKP/SmartRest-Forever/main/docs/cf/banner_install.png)

1. Fully exit WoW.
2. Delete any old `SmartRest` folder.
3. Unzip the release into `World of Warcraft/_forever_/Interface/AddOns/`.

You should end up with `AddOns/SmartRest/SmartRest.toc`.

Then log in, type `/macro`, and drag **Food**, **Drink**, **Health Pot** and **Mana Pot** onto your bars.

![Commands](https://raw.githubusercontent.com/KellyKP/SmartRest-Forever/main/docs/cf/banner_commands.png)

| Command | What it does |
| --- | --- |
| `/smartrest` | Open the settings (`/sr` works too; `/smartrest help` lists commands) |
| `/smartrest scan` | Update the macros now |
| `/smartrest why` | Show what each macro picked, and why other items were skipped |
| `/smartrest never <item>` | Never use this item |
| `/smartrest reserve <item> <amount>` | Keep this many; only use the extras |
| `/smartrest allow <item>` | Clear an item's rule |
| `/smartrest protected` | List your rules |

`<item>` is an item ID or a shift-clicked item link.

SmartRest's settings are also in Options > AddOns > SmartRest: a switch for each macro, Avoid quest items, On-screen warnings, Scan now, what each macro is pointed at right now, and the protected-items list.

![Good to know](https://raw.githubusercontent.com/KellyKP/SmartRest-Forever/main/docs/cf/banner_goodtoknow.png)

- **The macros are per character.** If your character macros are full, SmartRest tells you it couldn't make one.
- **Wondering why it picked something?** `/smartrest why` lists every food, drink and potion in your bags, what each restores, and why any were skipped (level, quest item, crafting reagent or protected).
- **The /macro window is respected.** While it's open, SmartRest waits to change the macros, so it never undoes an edit you're making.
- **English only for now.** SmartRest reads item tooltips, so it needs the English game client.
- **Protecting items on a controller** is done on the settings page or with commands; the game's bag menu doesn't let addons add entries without breaking controller focus.

![Reporting a bug](https://raw.githubusercontent.com/KellyKP/SmartRest-Forever/main/docs/cf/banner_bug.png)

Open an issue at [github.com/KellyKP/SmartRest-Forever/issues](https://github.com/KellyKP/SmartRest-Forever/issues). Say what you were doing, paste what `/smartrest why` prints if it's about a macro's pick, and paste any error text (turn on Lua errors with `/console scriptErrors 1`).

![Credits](https://raw.githubusercontent.com/KellyKP/SmartRest-Forever/main/docs/cf/banner_credits.png)

- Made by **KellyKP**.
- World of Warcraft belongs to Blizzard Entertainment. SmartRest is a fan-made addon and isn't affiliated with or endorsed by Blizzard.

![License](https://raw.githubusercontent.com/KellyKP/SmartRest-Forever/main/docs/cf/banner_license.png)

MIT. See [LICENSE](https://github.com/KellyKP/SmartRest-Forever/blob/main/LICENSE).
