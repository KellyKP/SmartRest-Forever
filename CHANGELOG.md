# Changelog

## 1.0.0

First public release.

### New
- **Four macros, kept up to date for you:** Food, Drink, Health Pot and Mana Pot. Drag them onto your action bars or crossbar once, and SmartRest keeps each one pointed at the best item in your bags.
- **The best item wins:** the one that restores the most, out of everything you can use at your level.
  - Food heals you while you sit, and buff food (Well Fed and the like) counts as long as it heals.
  - Drink restores mana while you sit; something that restores both counts as Drink.
  - Health Pot and Mana Pot use your strongest potion.
- **Your materials are safe:** crafting reagents (raw fish like Mud Snappers, cooking mats) are never used as Food or Drink, and quest items are avoided by default.
- **On-screen warnings:** "Out of food!", "Out of drinks!", "Out of health potions!" or "Out of mana potions!" when you press a button with nothing left, even mid-fight, and "Can't eat in combat!" or "Can't drink in combat!" when you try. They can be turned off.
- **A second look before "Out of":** if a button's item ran out but you have another one, it switches on the spot and tells you to press again. In combat, it says what it'll switch to when the fight ends.
- **A red X on empty buttons,** so an empty one can't be mistaken for one that still has an item.
- **Protected items:** mark anything Never consume, or Reserve a number to keep back. Set rules on the settings page or with commands; they're saved by item and shared by all your characters.
- **Safe in combat:** macros only change out of combat, and anything looted during a fight goes into them as soon as it ends. They also keep up with items whose details load slowly after login, and wait for the /macro window to close.
- **One settings page** under Options > AddOns > SmartRest.
- **Commands:** `/smartrest`, `/smartrest scan`, `/smartrest why`, `/smartrest never|allow|reserve <item> [amount]` and `/smartrest protected`.

### Known limits
- English game client only, since SmartRest reads item tooltips.
- Protecting items is done on the settings page or with commands, not from the controller bag menu.
