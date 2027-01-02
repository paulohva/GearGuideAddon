# Well Geared

*Part of [Zul's Toolkit](https://www.curseforge.com/wow/addons/zuls-toolkit), a set of small quality-of-life addons.*

A gear guide for **WoW: Forever**, for the spec you play (DPS, healing or tank). It reads what you wear,
what is in your bags and bank, your class, level and talents, and shows:

- **Home (`/wellgeared`):** only what you already have. Items in your bags and bank that beat what you wear, with
  the gain and the stat changes; enchants you can put on now, from an armor kit, a ready scroll or all the reagents;
  then what you wear, slot by slot, with the enchant it has.
  Set bonuses count, and items that only pay off together are shown as one swap.
- **Enchants:** for each slot, the best enchant and a low-cost one, with what it does and how to get it: the
  Enchanting skill, where the formula comes from, the reagents and their cost, and the ready scroll's auction price.
  When the best one takes a soulbound reagent, a second one without it shows below.
  The low-cost one is an enchant for sale ready on the auction house when there is any (with Auctionator).
- **Gear:** upgrades. From level 58, the Tier 0 and 0.5 sets first: every Tier 0.5 piece you don't have yet, the part
  of the quest chain that gives it and the Tier 0 piece it takes (green when you have it, red with where it drops);
  each piece can be hidden with the button on its row. Then better items for each slot and where to get them, by
  kind of source: dungeons and PvP, vendor, reputation, quest and profession, the auction house, and raids. A box turns PvP items
  on or off. While levelling it shows items for your level; at 60, the spec's realistic, pre-raid and raid
  lists. Items Auctionator saw on your auction house show their price, and an "On the auction house" section
  lists the best item per slot for sale in the last 7 days (blue or better, usable at your level).
- **Crafted items** (Gear tab): the profession and skill, where the recipe comes from, and the reagents with their
  cost (with Auctionator).
- **Consumables:** one list for your level with flasks, elixirs, food, stones, oils, scrolls and potions, a line per
  kind: what you have and how many, or the **best** and a **low-cost** one when you have none, with your auction
  house price (with Auctionator). A box on top has what to have at least for your level, and at 60 what to take to raids.
- **Options** (the gear at the top right of the window): how many levels above and below yours the Gear tab suggests
  items for, while levelling.
- **Tanks:** a box next to the spec uses the damage stats (Fury, Retribution or cat) and keeps the shield.
- **Score:** your character in one number, and where it comes from: the gear you wear, raids and level 60 dungeons
  (points the first time, every run counted), professions, reputations, Legacy, PvP, time played, gold earned. The account's
  score at the top adds up the characters you have logged into; hover it for each one's.

The spec comes from your talents; choose another one with the button at the top or `/wellgeared spec`.
While levelling, items are weighed by the levelling stat order (weapon damage, Strength, attack power...), with no hit
goal. At 60, hit (and Defense for tanks) is counted against the raid boss cap.

All data is about WoW: Forever only, with the date it was last checked. The stat weights are the addon's own
estimate from each spec's stat priority.

## Commands

- `/wellgeared`: open or close (also from the minimap's addon menu)
- `/wellgeared encantamentos` | `enchants`, `equipamentos` | `gear`, `consumiveis` | `consumables`, `score`
- `/wellgeared spec [name|auto]`: choose the spec, or follow the talents
- `/wellgeared stats [item link]`: what the addon reads from an item (all worn items without a link)
- `/wellgeared porque` | `why` `<item number or link>`: why an item is or isn't on the Gear tab
- `/wellgeared verificar` | `verify`: checks every item and spell number in the data against the game
- `/wellgeared score forget <name surname>`: a character you deleted no longer counts in the account's score
- `/wellgeared minimap`: show or hide the minimap button (click: home, right-click: gear, drag to move)
- `/wellgeared idioma` | `language` `pt` | `en` | `auto`
- `/wellgeared opcoes` | `options`: the options page (item levels, minimap button, PvP items, language), also under Options > AddOns

## Prices

With [Auctionator](https://www.curseforge.com/wow/addons/auctionator) installed, the addon shows the prices
of your own auction house: consumables, enchant scrolls, armor kits, the reagents of crafted items and
enchants, and gear for sale (the auction house section needs an auction house scan in Auctionator).

## Install

- With the CurseForge app: search for **Well Geared** ([project page](https://www.curseforge.com/projects/1874953)).
- By hand: extract the `WellGeared` folder of the release zip into `World of Warcraft\_forever_\Interface\AddOns\`.

It was called GearGuide before 1.3.0: remove the old `GearGuide` folder.

## Languages

English and Português (Brasil). Well Geared follows the game's language; `/wellgeared language` chooses another.

## License

[MIT](LICENSE)
