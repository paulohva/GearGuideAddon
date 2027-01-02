# Changelog

All notable changes to Well Geared (called GearGuide before 1.3.0) are listed here.

## 1.6.5

- Enchants: when the best enchant takes a soulbound reagent, like Blood of Heroes, a second one without it shows right
  below. It is marked as applied when it is the one on the item.
- Elemental shaman: Mighty Spell Power is that second option for staves.

## 1.6.4

- Shaman: stat values reviewed for level 60 in the three specs. Elemental values haste as much as crit, and spell piercing
  counts. Enhancement values hit, expertise (up to 6.5%), crit and Intellect more, and spell damage counts. Restoration
  values crit more, and haste counts.
- Shaman: hit from Tidal Focus counts. With all 5 points, Elemental needs 12% hit from gear for raids, not 17%.
- Shaman: the Raid gear box at level 60, as for mages and warriors.
- Shaman: raid lists for Elemental and Enhancement, more raid items for Restoration, and more items from outside the raids
  for the three.
- Shaman: hit counts for nothing while levelling.
- Shaman: Arcanum of Rapidity for Elemental's head and legs and Wisdom for the off hand, Crusader first for Enhancement's
  weapon, Mystic Rugged Armor Kit for Restoration's hands and feet.
- Enhancement: a sharpening stone or weightstone is among the consumables to take to raids, and spell damage, Nature damage
  and attack power elixirs are on the list.
- Fixed: Shadow Hunter Vosh'gajin's name in Portuguese.

## 1.6.3

- Arcane mage: values reviewed for the raid build with 16 points in Fire. Spell damage comes first; damage of a single
  school is worth less, and Fire damage now counts too.
- Arcane mage: a raid list, with 38 items from Hyjal Summit, The Barrow Deeps, Onyxia's Lair and outside the raids. The
  Raid gear box turns the raid ones on or off.
- Arcane mage: Magician's Cord, from Pix Xizzix, is among the belts.
- Arcane mage: Arcane Power is the best enchant for the gloves, with Minor Haste next, and Major Intellect for the chest.

## 1.6.2

- Warrior: stat values reviewed for level 60. Agility is worth a little more and crit a little less for Arms and Fury,
  and weapon damage more for Arms. For Protection, expertise is worth much more and crit now counts.
- Warrior: expertise has a goal of 6.5%. Past it, it no longer counts for Arms and Fury, and counts little for Protection.
- Warrior: your own talents count. Protection needs more Defense from gear with fewer than 5 points in Anticipation, and
  Fury sees the off-hand hit from Furious Precision next to the hit goal.
- Warrior: many more raid items on the lists of the three specs, from Hyjal Summit, The Barrow Deeps and Onyxia's Lair.
- Fixed: eight raid boss items counted as dungeon drops, so they were suggested with the Raid gear box off.
- Consumables: the Blasted Lands buff shows up only from level 45, the level of its quest.
- Consumables: the box on top has no star any more; only the recommended kinds in the list have it.

## 1.6.1

- New at level 60, for mages and warriors: a Raid gear box at the top. Off, the suggestions are for dungeons and the
  world: 6% hit is enough, so the other stats decide, raid items are left out and the consumables are the minimum ones.
  It is on by default and each character keeps its own choice. The other classes come later.
- Home: one list of swaps, the best combination of what you wear, your bags and your bank. Each swap in the list pays off
  alone; items that only pay off together, like a dagger and an off hand for a staff, are in one box.
- Home: swaps that bring less than half a percent are no longer suggested.
- Mage: the hit line shows gear and talents together, against the same goal as the priority line.
- The line next to the character's name is shorter: just the level.

## 1.6.0

- Set bonuses count: an item that breaks a set loses what the bonus gave, one that completes it gets it, and the row says
  which bonus is lost or gained. Hit from a set counts towards the cap. Bonuses that are effects are shown, not counted.
- Home: the best combination of what you wear, your bags and your bank, when it takes more than one swap: set pieces
  together, and hit only up to the cap.
- Mage: the hit you need from gear follows your own points in Precision (and Arcane Focus, for Arcane).
- Mage: stat values reviewed for the December changes. Spell piercing is worth much more, crit more on every spec, haste
  more for Frost and Arcane, Intellect more for Fire and Arcane. Hit up to the cap still comes first.
- Mage: Arcanum of Rapidity (1% haste) now counts for spells: Arcane wants it on head and legs, Frost on one of them with
  Arcanum of Focus on the other, and Fire keeps Focus on both.
- Fixed: the 1% haste enchant on gloves was not recognized.
- `/wellgeared stats` also lists the sets you wear and what each bonus adds.

## 1.5.1

- Score: hovering the account's score lists your characters and each one's points, the highest first (up to 10).
- Score: all the gold the character has earned so far, and how much came from loot, quests, vendors and auctions.
  Each 100g earned gives 5 points; the gold the character has now no longer gives any.
- Score: only the gear you wear gives points, each slot by its item level and quality. Tier pieces no longer give extra
  points; a Tier 0.5 piece counts a little more than a rare item. What is in the bags and the bank is still shown.

## 1.5.0

- New Score tab: your character in one number and where it comes from: gear, Tier 0 to Tier 3 pieces, raids, level 60
  dungeons, professions, reputations, Legacy, PvP, time played, gold and riding. A raid or dungeon gives its points the
  first time only; how many times you did it is still shown. The Legacy bar fills up to all the points there are (65).
- The account's score is at the top of that tab: the sum of the characters you have logged into, with Legacy counted once.
  `/wellgeared score forget <name surname>` takes out a character you deleted.
- The Guide tab is gone: what it said is on the Home, Enchants and Gear tabs.
- Fixed: two characters with the same first name shared the chosen spec, the bank and the hidden Tier 0.5 pieces.

## 1.4.5

- Consumables: what to have at least now stands out. A box on top lists it with what you have and what is missing: the
  recommended minimum for your level while levelling (food, the weapon's stone or oil, the main elixir, potions), and
  at 60 what to take to raids (a flask and the other elixirs too). The same ones have a star and come first in the list.
- Fixed: the window could open with an empty Home tab, after scrolling down a longer tab and opening it again. If a tab
  can't be drawn, it now says so.

## 1.4.4

- Item stats: a few texts were read as a stat they aren't, which put wrong items in the suggestions. "Reduces the chance of
  Charm effects to hit you" (Grovekeeper's Drape, Maraudon) counted as 5% hit, "reduces chance to be dodged or parried"
  as dodge instead of expertise, and the pet's crit as yours.

## 1.4.3

- Consumables: the ones that take each other's place are now grouped, one at a time: the elixir and scroll of the same
  stat (Juju Power too), an oil and a stone on the same weapon, and foods. When you have one of a group, the others
  show as optional. Potions are grouped by their shared cooldown, and the rest adds up.
- Consumables: Winterfall Firewater and Distilled Firewater last 30 minutes. The Blasted Lands buff has its own line, as
  it adds to the Strength ones.

## 1.4.2

- The automatic spec now follows your talents. The points weren't being read, so every character got the class's default
  spec (Arms for Warriors) until one was chosen by hand. It also changes when you respec or switch between two specs.
- With no talent points spent, the window says the spec is the default.
- Tanks: with the damage stats box on, the priority line says whose order it is ("Fury priority"), and the tanks' own
  order below level 60 now names Defense, which already counted.

## 1.4.1

- Protection Warriors: shields with caster stats are offered too when their armor is better, such as Thrash's Trash. The
  shield was meant to be picked by its armor, but these were left out.
- Gear tab: plate for level 40 shows up from level 35 on (mail for Hunters and Shamans too), like the other items up to 5
  levels above yours. Before, it only showed at 40.
- Reputation items no longer say "id to confirm": they were checked.

## 1.4.0

- New tabs: **Home** has only what you already have: better items in your bags and bank, enchants you can put on now
  (armor kits, ready scrolls, or all the reagents), and what you wear with the enchant each piece has. **Gear** is
  the old Upgrades tab. The Enchants tab comes right after Home.
- New **Guide** tab: what is left to do, the places and reputations with the most upgrades for you, and the
  dungeons, vendors and reputations for your level and the next ones.
- Enchants: the low-cost suggestion is now a really cheap one for each slot, up to 2 gold, one for sale ready on the auction house
  when there is any (with Auctionator). Before, it was often as expensive as the best.
- Enchants: when the enchant on the item is a low-cost one, the tab says so. The tab shows a loading note until the game
  has sent the items, instead of a list that changes a moment later.
- Enchants: another rank of an enchant is no longer taken for the suggested one.
- After an Auctionator scan, the auction house suggestions are searched again by themselves; before, a scan that only
  changed prices was missed. The section shows when the prices last changed.
- Tanks have a box for **damage stats** (Fury for a Protection Warrior, Retribution for a Protection Paladin, Feral cat for
  a bear): still a tank, with a shield if the class uses one, but everything else follows the damage stats.
- Protection Warriors and Paladins are only offered a shield for the off hand, picked by its armor first, and no two-handers.
- **Consumables** is now one list for your level, with elixirs, food, stones, oils, scrolls and potions for every level:
  each kind shows what you have and how many, or, when you have none, the best one and a low-cost one (up to 1 gold,
  food up to 20 silver; at 60, 5 gold and 1 gold). It shows a loading note until the game has sent the items.
- Without Auctionator, everything works without the auction house: no auction section, no price limits in the texts, and a
  simpler consumable next to the best one instead of a low-cost one.
- Arms and Fury Warriors: Agility before Stamina while levelling.
- The dungeons part of the Gear tab has a title for each dungeon, with its items under it.
- Options: how many levels above yours the Gear tab suggests items for while levelling (5 by default, 0 to 10), and how
  many below (1 to 20, no limit by default). A gear at the top right of the window opens the options.
- The Gear tab now has the drops of the dungeon bosses from level 13 to 55 (Zul'Farrak still to come).
- Before level 60 there is no hit or Defense goal: items are weighed by each spec's levelling stat order (for a Fury
  Warrior: weapon damage, Strength and attack power, Agility, Stamina), and hit is worth little.
- Fury Warriors who fight with two weapons are no longer offered two-handers, and get enchants for the off hand too.
- Warriors and Protection and Retribution Paladins are no longer offered cloth or leather, only mail, and plate from
  level 40, except for the pieces on the spec's own lists.

## 1.3.3

- New version of the logo: the green arrow moved to the top right, so the Zul's Toolkit mark in the addon list
  no longer covers it.
- The window portrait and the minimap button show the whole helm and arrow, centred.

## 1.3.2

- Options page (Options > AddOns > Well Geared, or under Zul's Toolkit when it's installed, or
  `/wellgeared options`): minimap button, PvP items in the upgrades, and language.

## 1.3.1

- The window title shows the addon's version.

## 1.3.0

- First release on CurseForge.
- New name: **Well Geared**. The command is `/wellgeared` (`/gearguide` still works); the folder is `WellGeared`.
  Settings start fresh: choose the spec again if you had picked one by hand, and open the bank once.
- New logo: a plate helm with a green upgrade arrow, in the addon list, the window, the minimap button and the
  minimap's addon menu.
- Shorter notes in the window: the end of the Upgrades tab now says only when the lists were last checked, and
  the enchant and consumable notes talk about the spec's list.

## 1.2.2

- Upgrades tab: a new first section, "Tier 0 and 0.5 sets", from level 58. It lists every piece of your class's
  Tier 0.5 set that you don't have yet, even when it adds nothing over what you wear. Each piece says which part
  of the chain gives it and which Tier 0 piece it takes: green when you have it, red with the boss, dungeon and
  bind when you don't (and the auction price for the ones that bind when equipped).
- Each Tier 0.5 piece can be hidden with the button on its row (saved per character); "Show the hidden pieces"
  lists them again.
- The class's Tier 0 pieces show only in that section, no longer in the dungeon and auction house sections too.
- Upgrades tab: two-handed weapons count apart from one-hand weapons, in every section (dungeons, vendor and
  reputation, auction house): a staff that beats your dagger and off hand now shows next to the best daggers,
  marked "Two-hand".
- The two-handed weapons of the class's other specs with the same role are checked too (a Frost mage's list has
  only dagger and off hand; Arcane's staff now shows when it beats them).
- `/gearguide porque <item>`: also says what the auction house search did with the item (seen when and for how
  much, and whether it made the search or why it was left out); a two-hander is compared with main and off hand.

## 1.2.1

- Upgrades tab: while the lists load and the auction house is searched, the whole tab shows one loading panel
  with the progress of both; then every section shows at once.

## 1.2.0

- Upgrades tab: the lists no longer keep changing while you read them. Each group (dungeons, Tier 0.5, vendor
  and reputation, world, raids) shows once all its items came from the game, with a "Loading" line meanwhile.
- Auction house section: blue or better items only. The search starts once the lists above have loaded, shows
  how far it got, and its list shows once, when it's done. It no longer starts over in a loop, and no longer
  makes items flicker in the lists above.
- Reputation items: the source line is green when you have the standing the item needs and red when not, with
  your standing. The Steamwheedle items name the town's own faction (Ratchet, Booty Bay, Gadgetzan, Everlook,
  Powderfuse), and their sellers were checked.
- Whirlwind weapons: the whole warrior chain, who gives it and where (The Islander with Klannoc Macleod on Fray
  Island, then Bath'rah the Windwatcher in the Alterac Mountains).
- Where to look: a dungeon's set is named only to the classes it is for.
- The PvP items box is now a small box at the top right of the window, on the Upgrades tab.
- `/gearguide diag`: redraws, items that arrived and the auction house search, to find what keeps the window busy.

## 1.1.0

- Upgrades tab: a new "On the auction house" section, with Auctionator. It shows the best item per slot that
  Auctionator saw for sale in the last 7 days, green or better and usable at your level, with its price and
  when it was seen. Random suffix items ("of the Bear") count with their own stats.
- Items of the lists that Auctionator saw on the auction house show their price.

## 1.0.2

- Caster items (Intellect, Spirit, spell damage, healing) are no longer suggested to specs that use none
  of these, such as a warrior: before, cloth caster gloves with 1% hit showed up as an upgrade.
  `/gearguide porque` says why such an item is left out.

## 1.0.1

- In the game's AddOns list it's under the "Zul's Toolkit" category and, with Zul's Toolkit installed,
  listed inside Zul's Toolkit (as Spoken's modules are). It still works on its own, without the toolkit.

## 1.0.0

- First release: a gear guide for WoW: Forever, for the spec you play (from your talents, or chosen).
- Gear: items in your bags and bank that beat what you wear, and each worn slot with its enchant (a check
  when it is the ideal one, otherwise what it has and the best one).
- Upgrades: better items for each slot and where to get them, grouped by source (dungeons and PvP, the
  Tier 0.5 set, vendor, reputation, quest and profession, auction house, raids), with a box for PvP items.
  Items for your level while levelling; the spec's realistic, pre-raid and raid lists at 60.
- Enchants and consumables, best and low cost, with how many you have.
- Professions: the skill, where the recipe comes from and the reagents of crafted items and enchants, and
  the enchant scrolls sold ready.
- With Auctionator: auction prices of reagents, scrolls, armor kits and consumables.
- `/gearguide porque <item>` (`why`): why an item is or isn't on the upgrades list.
- Minimap button; English and PortuguÃªs (Brasil).
