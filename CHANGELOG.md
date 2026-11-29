# Changelog

## 1.0.0

First release.

### New

- Four character macros, kept up to date for you: **Food**, **Drink**, **Health Pot** and **Mana Pot**. Each one is just `/use item:<id>` for the best matching item in your bags, with `#showtooltip` so the button shows the item. Drag them onto your action bars or crossbar once; SmartRest keeps them pointed at the right item.
- Food is food that restores health while you sit. Drink restores mana while you sit. Items that restore both go to Drink. Health Pot and Mana Pot are potions that restore health or mana.
- Food and Drink are for plain resting: food or drink that also gives a buff (Well Fed and similar) is skipped, so your buff food stays in your bags. You can turn this off.
- On-screen warnings: pressing Food or Drink in combat tells you that you can't eat or drink in combat, and pressing any of the four macros with nothing usable in your bags tells you that you're out (for example, "Out of health potions!"). This works in combat too, even when the potion runs out mid-fight. You can turn the warnings off.
- The item with the largest restoration amount wins. Items above your level are ignored. Quest items are avoided by default.
- Macros only change out of combat. If your bags change in combat, the update waits until combat ends.
- Protected items: for any item, choose **Allow** (normal), **Never consume**, or **Reserve** a quantity (SmartRest uses it only while you own more than that). Rules are saved by item ID.
- One settings page under Options > AddOns > SmartRest: a switch for each macro, Avoid quest items, Skip buff food and drink, On-screen warnings, Scan now, what each macro currently points at, and the protected-items list.
- Commands: `/smartrest`, `/smartrest scan`, `/smartrest never|allow|reserve <item id or link> [amount]`, `/smartrest protected`.

### Known limits

- English item tooltips only.
- Protecting items is done on the settings page or with commands, not from the controller bag menu (the game's menu does not allow addons to add entries without breaking controller focus).
