-- Well Geared: items for the way up, and the level-60 reputation and PvP items outside the BiS lists.
-- Written by hand (Items.lua is generated), checked on 2026-12-12.
-- The ids here are not confirmed yet: /wellgeared verificar checks them in the game.
-- The names are short labels filled out (only shown until the game sends the real name; nil where only the
-- number is known), so the check doesn't compare them.
-- The window only shows an item when the character can wear it, its level fits and it beats what is worn.
-- opts: faction = "Alliance" | "Horde", class = "MAGE" (class quests), from + to = levels it is looked at
local _, ns = ...
local D = ns.Data
local S = D.SRC
local P = ns.P

D.LEVELING = {}
local function L(id, name, src, opts)
	if not D.ITEMS[id] then D.ITEMS[id] = { name = name, src = src, unverified = true, nameGuess = true } end
	local e = { id = id }
	if opts then for k, v in pairs(opts) do e[k] = v end end
	D.LEVELING[#D.LEVELING + 1] = e
end
local A, H = { faction = "Alliance" }, { faction = "Horde" }

-- Steamwheedle Cartel: each town sells for gold, by town level; Honored items marked. The standing is with the
-- town's own faction (the items' required faction, checked 2026-12-13: Ratchet 470, Booty Bay 21,
-- Gadgetzan 369, Everlook 577, Powderfuse 2827), not with one Steamwheedle faction (seen in game: confusing)
local TOWN_FACTION = { ratchet = "Ratchet", bb = "Booty Bay", gadget = "Gadgetzan", everlook = "Everlook", powderfuse = "Powderfuse" }
local function SW(npc, town, honored)
	return S.Rep(TOWN_FACTION[town], honored and "honored" or "friendly", npc, town)
end
L(274740, "Quilted Cloak", SW("Winklespark", "ratchet"))
L(274741, "Rumpled Kilt", SW("Winklespark", "ratchet"))
L(274742, "Ratchet Wristwraps", SW("Winklespark", "ratchet"))
L(274743, "Defective Samophlange", SW("Winklespark", "ratchet", true))
L(274744, "Barrens Basher", SW("Winklespark", "ratchet", true))
L(274745, "Deckswabber's Mitts", SW("Gezzy Gunkgear", "bb"))
L(274746, "Sea Giant's Toe Ring", SW("Gezzy Gunkgear", "bb"))
L(274747, "Soggy Boots", SW("Gezzy Gunkgear", "bb"))
L(274748, "Booty Bay Bruiser's Buckshot", SW("Gezzy Gunkgear", "bb", true))
L(274749, "Souvenir Sea Shell", SW("Gezzy Gunkgear", "bb", true))
L(274750, "Reflective Wristguards", SW("Rettrick", "gadget"))
L(274751, "Sunburn Spaulders", SW("Rettrick", "gadget"))
L(274752, "Sandstorm Cover", SW("Rettrick", "gadget"))
L(274753, "Jhordy's Misplaced Screwdriver", SW("Rettrick", "gadget", true))
L(274754, "Suspicious Spare Part", SW("Rettrick", "gadget", true))
L(276200, "Crawler's Clackers", SW("Friz Frazzlespark", "powderfuse"))
L(276201, "Misplaced Pantaloons", SW("Friz Frazzlespark", "powderfuse"))
L(276202, "Disengagement Ring", SW("Friz Frazzlespark", "powderfuse"))
L(276203, "Primitive Fishing Pole", SW("Friz Frazzlespark", "powderfuse", true))
L(276204, "Thrash's Trash", SW("Friz Frazzlespark", "powderfuse", true))
L(274755, "Steamwheedle Grips", SW("Zippie Fizzbolt", "everlook"))
L(274756, "Impractical Headwarmer", SW("Zippie Fizzbolt", "everlook"))
L(274757, "Substandard Belt Chain", SW("Zippie Fizzbolt", "everlook"))
L(274758, "Coldmetal Guard", SW("Zippie Fizzbolt", "everlook"))
L(274759, "Everlook Pathcarver", SW("Zippie Fizzbolt", "everlook", true))
L(274761, "Parachute-Priest Pager", SW("Zippie Fizzbolt", "everlook", true))

-- Darkspear: Alliance buys from Bryanna Embreeze (Northwatch Hold), Horde from Creeg Bothunk (Merchant Coast)
local function DA(standing) return S.Rep("Darkspear", standing, "Bryanna Embreeze", "Northwatch Hold") end
local function DH(standing) return S.Rep("Darkspear", standing, "Creeg Bothunk", "Merchant Coast") end
local DARKSPEAR = {
	-- { standing, Alliance id, Alliance name, Horde id, Horde name }
	{ "friendly", 271903, "Enriched Seal", 272061, "Darkspear Voodoo Seal" },
	{ "friendly", 271906, "Volunteer's Lucky Seal", 272060, "Relentless Raider's Seal" },
	{ "honored", 271917, "Seal of the Expedition", 272072, "Darkspear Warding Pendant" },
	{ "honored", 271908, "Theramore Signet", 272064, "Insurgent's Band" },
	{ "honored", 271913, "Militant's Band", 272068, "Darkspear Signet" },
	{ "honored", 271907, "Expeditionary's Cape", 272063, "Darkspear Raider's Cloak" },
	{ "revered", 271924, "Rebels' Rugged Reaper", 272079, "Darkspear Raider's Reaper" },
	{ "revered", 271928, "Clever Expeditionary's Spellblade", 272083, "Insurgent's Spellblade" },
	{ "revered", 271936, "Guerrilla's Jagged Mace", 272091, "Skirmisher's Bludgeon" },
	{ "revered", 271932, "Insurgent's Manifesto", 272087, "Tome of the Darkspear Prophecy" },
	{ "exalted", 271953, "Theramore Shoulderpads", 272103, nil },
	{ "exalted", 271955, "Theramore Pauldrons", 272105, nil },
	{ "exalted", 271954, "Theramore Shoulders", 272104, nil },
	{ "exalted", 271956, "Theramore Epaulets", 272106, nil },
	{ "exalted", 272957, "Theramore Shoulderguards", 272958, nil },
	{ "exalted", 271957, "Theramore Mantle", 272107, nil },
	{ "exalted", 271959, "Theramore Spaulders", 272108, nil },
	{ "exalted", 271945, "Theramore Handwraps", 272097, nil },
	{ "exalted", 271948, "Theramore Gloves", 272099, nil },
	{ "exalted", 271950, "Theramore Handguards", 272101, nil },
	{ "exalted", 271940, "Theramore Gauntlets", 272095, nil },
}
for _, d in ipairs(DARKSPEAR) do
	L(d[2], d[3], DA(d[1]), A)
	L(d[4], d[5], DH(d[1]), H)
end

-- The Watchers (Nelanna Keeneye, Winterspring): one ring per standing and role; only one can be worn
local function W(standing) return S.Rep("The Watchers", standing, "Nelanna Keeneye", "winter") end
for _, r in ipairs({
	{ "friendly", 275968, "Initiate's Ring of Ferocity", 275969, "Initiate's Ring of Brilliance", 275970, "Initiate's Ring of Resolve", 275971, "Initiate's Ring of Vigilance" },
	{ "honored", 275972, "Tracker's Ring of Ferocity", 275973, "Tracker's Ring of Brilliance", 275974, "Tracker's Ring of Resolve", 275975, "Tracker's Ring of Vigilance" },
	{ "revered", 275976, "Watcher's Ring of Ferocity", 275977, "Watcher's Ring of Brilliance", 275979, "Watcher's Ring of Resolve", 275980, "Watcher's Ring of Vigilance" },
	{ "exalted", 275981, "Warden's Ring of Ferocity", 275982, "Warden's Ring of Brilliance", 275983, "Warden's Ring of Resolve", 275984, "Warden's Ring of Vigilance" },
}) do
	for i = 2, 8, 2 do L(r[i], r[i + 1], W(r[1])) end
end

-- Mount Hyjal, quest Work Well Done (level 54): one reward
local WWD = S.Quest("Work Well Done", "mthyjal")
L(275736, "Horn of Ve'han", WWD)
L(275737, "Hermit's Pauldron", WWD)
L(275738, "Jereman's Bauble", WWD)
L(275739, "Wild Wristguards", WWD)
L(275740, "Ring of Nature's Cycles", WWD)
L(275741, "Ketharas' Linked Belt", WWD)

-- class weapon quests
L(276631, "Coldflame Saber", S.Quest(P("de classe (segredo de Baron Silverlaine)", "class (Baron Silverlaine's secret)"), "sfk"), { class = "MAGE" })
-- the warrior's Whirlwind chain (quests 1718, 1719, 1791, 1712, 1713, 1792 and NPCs 6236, 6176,
-- checked 2026-12-13): the reward of Whirlwind Weapon, the last of six
local WHIRLWIND = { kind = "quest", text = P(
	"cadeia de guerreiro a partir do nível 30: The Islander e The Affray com Klannoc Macleod (Fray Island, Sertões 68,49); depois The Windwatcher, Cyclonian, The Summoning e Whirlwind Weapon com Bath'rah the Windwatcher (Montanhas de Alterac 80,67)",
	"warrior chain from level 30: The Islander and The Affray with Klannoc Macleod (Fray Island, The Barrens 68,49); then The Windwatcher, Cyclonian, The Summoning and Whirlwind Weapon with Bath'rah the Windwatcher (Alterac Mountains 80,67)") }
L(6975, "Whirlwind Axe", WHIRLWIND, { class = "WARRIOR" })
L(6976, "Whirlwind Warhammer", WHIRLWIND, { class = "WARRIOR" })
L(6977, "Whirlwind Sword", WHIRLWIND, { class = "WARRIOR" })
L(280604, "Rage of the Storm", S.Quest("The Tempest's Weapons", "Bath'rah"), { class = "SHAMAN" })
L(280605, "Tidebringer's Claw", S.Quest("The Tempest's Weapons", "Bath'rah"), { class = "SHAMAN" })
L(280607, "Lightning's Grasp", S.Quest("The Tempest's Weapons", "Bath'rah"), { class = "SHAMAN" })
L(267369, "Wolfsbane", S.Quest("A Moon-Kissed Blade", P("Danitha Morr, Clareiras de Tirisfal", "Danitha Morr, Tirisfal Glades")), { class = "PALADIN" })
L(6953, "Verigan's Fist", S.Quest("The Test of Righteousness"), { class = "PALADIN" })
L(277246, "Ruby-Adorned Blade", S.Quest("The Eye of Bhossca"), { class = "ROGUE" })
L(7513, "Ragefire Wand", S.Quest(P("da varinha do Mago (Tabetha, Pântano Vadeoso)", "Mage's Wand (Tabetha, Dustwallow Marsh)")), { class = "MAGE" })
L(7514, "Icefury Wand", S.Quest(P("da varinha do Mago (Tabetha, Pântano Vadeoso)", "Mage's Wand (Tabetha, Dustwallow Marsh)")), { class = "MAGE" })
L(11263, "Nether Force Wand", S.Quest(P("da varinha do Mago (Tabetha, Pântano Vadeoso)", "Mage's Wand (Tabetha, Dustwallow Marsh)")), { class = "MAGE" })
L(15109, "Staff of Soran'ruk", S.Quest(P("de classe do Bruxo", "Warlock class quest")), { class = "WARLOCK" })

-- dungeon bosses, level 13 to 55 (checked on 2026-12-23; quest items and trash drops left out, Zul'Farrak still missing).
-- { boss, rare spawn, { { id, name }, ... } }
-- from, to: the dungeon's levels; its items are only looked at from 5 levels before (more if the options say so) to 10 after, so the window
-- doesn't ask the game for hundreds of them
local function Dungeon(zone, from, to, bosses)
	local range = { from = from, to = to + 10 }
	for _, b in ipairs(bosses) do
		local src = S.Drop(b[2] and P(b[1] .. " (raro)", b[1] .. " (rare)") or b[1], zone)
		for _, it in ipairs(b[3]) do
			L(it[1], it[2], src, range)
			D.ITEMS[it[1]].unverified = nil
		end
	end
end
Dungeon("rfc", 13, 18, {
	{ "Oggleflint", false, { { 272996, "Trogg Scepter" }, { 272999, "Barbaric Crossbow" }, { 272998, "Bone Knuckles" } } },
	{ "Taragaman the Hungerer", false, { { 14149, "Subterranean Cape" }, { 14148, "Crystalline Cuffs" }, { 14145, "Cursed Felblade" } } },
	{ "Jergosh the Invoker", false, { { 14150, "Robe of Evocation" }, { 14147, "Cavedweller Bracers" }, { 14151, "Chanting Blade" } } },
	{ "Bazzalan", false, { { 273007, "Chasm Walkers" }, { 273005, "Satyrskin Cloak" }, { 273003, "Searing Dagger" } } },
})
Dungeon("thanes", 13, 18, {
	{ "Faldrim Anvilmar", false, { { 271096, "Aetherwisp Bracers" }, { 271097, "Spiritwraith Drape" }, { 270227, "Ephemeral Choker" } } },
	{ "Magmatus", false, { { 270230, "Kindlegem Girdle" }, { 270231, "Flamefist Grips" }, { 271095, "Fang of Magmatus" } } },
	{ "Plunder", false, { { 270228, "Golemheart Stave" }, { 271098, "Golemguard Chest" }, { 270229, "Treads of the Protector Golem" } } },
	{ "Durgen Dirgehammer", false, { { 270256, "Durgen's Crescent Axe" }, { 270260, "Direhammer Leggings" }, { 270261, "Robes of the Disgraced Thane" } } },
})
Dungeon("wc", 15, 25, {
	{ "Lady Anacondra", false, { { 5404, "Serpent's Shoulders" }, { 10412, "Belt of the Fang" }, { 273088, "Snake Eye Kaleidoscope" } } },
	{ "Kresh", false, { { 6447, "Worn Turtle Shell Shield" }, { 13245, "Kresh's Back" }, { 273084, "Cloak of Hermitic Bliss" } } },
	{ "Lord Cobrahn", false, { { 6465, "Robe of the Moccasin" }, { 6460, "Cobrahn's Grasp" }, { 10410, "Leggings of the Fang" } } },
	{ "Deviate Faerie Dragon", true, { { 6632, "Feyscale Cloak" }, { 5243, "Firebelcher" } } },
	{ "Lord Pythas", false, { { 6473, "Armor of the Fang" }, { 6472, "Stinging Viper" }, { 273089, "Slither Cord" } } },
	{ "Skum", false, { { 6449, "Glowing Lizardscale Cloak" }, { 6448, "Tail Spike" }, { 273137, "Skum's Bucket" } } },
	{ "Lord Serpentis", false, { { 6459, "Savage Trodders" }, { 10411, "Footpads of the Fang" }, { 5970, "Serpent Gloves" }, { 6469, "Venomstrike" } } },
	{ "Verdan the Everliving", false, { { 6631, "Living Root" }, { 6630, "Seedcloud Buckler" }, { 6629, "Sporid Cape" }, { 935, "Night Watch Shortsword" } } },
	{ "Mutanus the Devourer", false, { { 6463, "Deep Fathom Ring" }, { 6461, "Slime-encrusted Pads" }, { 6627, "Mutant Scale Breastplate" } } },
})
Dungeon("ruins", 15, 20, {
	{ "Witherfang", false, { { 271201, "Atrophic Girdle" }, { 271203, "Segmented Spider Leg" }, { 271202, "Witherbite Bracers" } } },
	{ "The Baron", false, { { 271204, "Meathook Slicer" }, { 271205, "Abomination Bones" }, { 271206, "Leftover Abomination Skin" } } },
	{ "Viktor the Vile", false, { { 271218, "Vileblood Scimitar" }, { 271212, "Bloodied Chestwraps" }, { 271211, "Vilewalkers" } } },
	{ "The Abandoned", false, { { 271216, "Scepter of the Abandoned" }, { 271208, "Grip of Fear" }, { 271207, "Rotmender's Leggings" } } },
	{ "Bjork", false, { { 271217, "Corpse Chopper" }, { 271209, "Bonerust Leggings" }, { 271210, "Tuskwrap Belt" } } },
	{ "Rath'Mael", false, { { 271213, "Mirror of Rath'mael" }, { 271215, "Coldspire Staff" }, { 271214, "Rotmender's Treads" } } },
})
Dungeon("dmines", 15, 25, {
	{ "Rhahk'Zor", false, { { 5187, "Rhahk'Zor's Hammer" }, { 872, "Rockslicer" }, { 273289, "Ogre Loincloth" } } },
	{ "Miner Johnson", true, { { 5444, "Miner's Cape" }, { 5443, "Gold-plated Buckler" } } },
	{ "Sneed and Sneed's Shredder", false, { { 2169, "Buzzer Blade" }, { 1937, "Buzz Saw" }, { 285292, "Dull Sawblade" } } },
	{ "Gilnid", false, { { 5199, "Smelting Pants" }, { 1156, "Lavishly Jeweled Ring" }, { 273297, "Goblin Hammer" } } },
	{ "Mr. Smite", false, { { 5196, "Smite's Reaver" }, { 5192, "Thief's Blade" }, { 7230, "Smite's Mighty Hammer" }, { 284715, "First Mate Band" } } },
	{ "Cookie", false, { { 5197, "Cookie's Tenderizer" }, { 5198, "Cookie's Stirring Rod" }, { 273298, "Lookie's Spyglass" } } },
	{ "Captain Greenskin", false, { { 5201, "Emberstone Staff" }, { 5200, "Impaling Harpoon" }, { 10403, "Blackened Defias Belt" } } },
	{ "Edwin VanCleef", false, { { 5193, "Cape of the Brotherhood" }, { 5202, "Corsair's Overshirt" }, { 10399, "Blackened Defias Armor" }, { 5191, "Cruel Barb" } } },
})
Dungeon("sfk", 22, 30, {
	{ "Rethilgore", false, { { 5254, "Rugged Spaulders" }, { 273457, "Sorcerer Collar" }, { 273456, "Cell Keeper's Claws" } } },
	{ "Razorclaw the Butcher", false, { { 6226, "Bloody Apron" }, { 6633, "Butcher's Slicer" }, { 1292, "Butcher's Cleaver" } } },
	{ "Baron Silverlaine", false, { { 6323, "Baron's Scepter" }, { 6321, "Silverlaine's Family Seal" }, { 273637, "Blade of Silverlaine" } } },
	{ "Commander Springvale", false, { { 3191, "Arced War Axe" }, { 6320, "Commander's Crest" }, { 273643, "Worgenbane Talisman" } } },
	{ "Odo the Blindwatcher", false, { { 6319, "Girdle of the Blindwatcher" }, { 6318, "Odo's Ley Staff" }, { 273645, "Blindwatcher's Sight" } } },
	{ "Deathsworn Captain", true, { { 6641, "Haunting Blade" }, { 6642, "Phantom Armor" } } },
	{ "Fenrus the Devourer", false, { { 6340, "Fenrus' Hide" }, { 3230, "Black Wolf Bracers" }, { 273646, "Half-Eaten Boots" } } },
	{ "Wolf Master Nandos", false, { { 3748, "Feline Mantle" }, { 6314, "Wolfmaster Cape" }, { 273647, "Worgpelt Leggings" } } },
	{ "Archmage Arugal", false, { { 6392, "Belt of Arugal" }, { 6324, "Robes of Arugal" }, { 6220, "Meteor Shard" } } },
})
Dungeon("stock", 22, 30, {
	{ "Targorr the Dread", false, { { 273806, "Dark Horde Band" }, { 273805, "Blackrock Harness" }, { 273804, "Executioner Mantle" } } },
	{ "Dextren Ward", false, { { 273817, "Graverobber's Shovel" }, { 273819, "Boneslicer" }, { 273820, "Nightskulker Ring" } } },
	{ "Kam Deepfury", false, { { 2280, "Kam's Walking Stick" }, { 273807, "Demolition Girdle" }, { 273808, "Bridgebreaker Bindings" } } },
	{ "Hamhock", false, { { 273809, "Hamhock's Cleaver" }, { 273811, "Repurposed Rack" }, { 273810, "Ogre Grips" } } },
	{ "Bazil Thredd", false, { { 273827, "Debt Collector" }, { 273824, "Defias Jailbreakers" }, { 273825, "Red Wool Cloak" }, { 273829, "Concealed Hand Crossbow" } } },
	{ "Bruegal Ironknuckle", true, { { 3228, "Jimmied Handcuffs" }, { 2942, "Iron Knuckles" }, { 2941, "Prison Shank" } } },
})
Dungeon("bfd", 24, 32, {
	{ "Ghamoo-ra", false, { { 6908, "Ghamoo-ra's Bind" }, { 6907, "Tortoise Armor" }, { 273839, "Spiked Shell Band" } } },
	{ "Lady Sarevess", false, { { 11121, "Darkwater Talwar" }, { 888, "Naga Battle Gloves" }, { 3078, "Naga Heartpiercer" } } },
	{ "Gelihast", false, { { 6905, "Reef Axe" }, { 6906, "Algae Fists" }, { 273840, "Cursed Murloc Eye" } } },
	{ "Old Serra'kis", false, { { 6901, "Glowing Thresher Cape" }, { 6902, "Bands of Serra'kis" }, { 6904, "Bite of Serra'kis" } } },
	{ "Twilight Lord Kelris", false, { { 1155, "Rod of the Sleepwalker" }, { 6903, "Gaze Dreamer Pants" }, { 273846, "Twilight Lord Girdle" } } },
	{ "Aku'mai", false, { { 6910, "Leech Pants" }, { 6911, "Moss Cinch" }, { 6909, "Strike of the Hydra" } } },
})
Dungeon("excav", 24, 29, {
	{ "Saltspine", false, { { 273024, "Glinteye Slippers" }, { 273023, "Saltscale Girdle" }, { 273022, "Supple Bellyskin Leggings" } } },
	{ "Shadetooth", false, { { 273025, "Raptorclaw Greaves" }, { 273027, "Raptor's Gaze" }, { 273026, "Garb of Florid Feathers" } } },
	{ "Relic Guardian", false, { { 273030, "Ring of Power Regulation" }, { 273029, "Golemsight Long Gun" }, { 273028, "Reliquary Mantle" } } },
})
Dungeon("dalaran", 28, 33, {
	{ "Atrexis the Grave Knight", false, { { 273036, "Graveweave Bindings" }, { 273032, "Bonebinder's Signet" }, { 273033, "Gravespike Repeater" } } },
	{ "Lyn the Ignored", false, { { 273055, "Bonepile Gaze" }, { 273054, "Cartilage Shapers" }, { 273053, "Tendonscraper Dagger" } } },
	{ "Arcane Anomaly", false, { { 273035, "Mana-Warped Chain Shirt" }, { 273034, "Ephemeral Grips" }, { 273031, "Runemender's Seal" } } },
	{ "Arcanic Enigma", false, { { 273045, "Drape of Shifting Energy" }, { 273044, "Violet Sorcerer's Robes" }, { 273043, "Wand of Mana Concentration" } } },
	{ "Unstable Sentinel", false, { { 273046, "Guardian's Dualblade" }, { 273047, "Unstable Crystalline Shoulderpads" }, { 273048, "Refractory Scaleguards" } } },
	{ "Fel Ancient", false, { { 273039, "Blightleaf Rope" }, { 273038, "Garb of Fallen Felbark" }, { 273037, "Felbough Arm" } } },
	{ "Mana Devourer", false, { { 273042, "Manascale Treads" }, { 273041, "Slitherwrap Girdle" }, { 273040, "Spine of the Devourer" } } },
	{ "Shade of the Archmage", false, { { 273052, "Ponderous Orb" }, { 273049, "Archmagister's Faceted Pendant" }, { 273051, "Violet Sorcerer's Mantle" } } },
})
Dungeon("smgy", 28, 38, {
	{ "Interrogator Vishas", false, { { 6582, "Scouting Boots" }, { 274290, "Painwalker Buckler" }, { 7683, "Bloody Brass Knuckles" } } },
	{ "Bloodmage Thalnos", false, { { 7684, "Bloodmage Mantle" }, { 274291, "Polished Skullcap" }, { 7685, "Orb of the Forgotten Seer" } } },
	{ "Azshir the Sleepless", true, { { 7731, "Ghostshard Talisman" }, { 7708, "Necrotic Wand" }, { 7709, "Blighted Leggings" } } },
	{ "Fallen Champion", true, { { 7690, "Ebon Vise" }, { 7691, "Embalmed Shroud" }, { 7689, "Morbid Dawn" } } },
	{ "Ironspine", true, { { 7688, "Ironspine's Ribcage" }, { 7686, "Ironspine's Eye" }, { 7687, "Ironspine's Fist" } } },
})
Dungeon("smlib", 29, 39, {
	{ "Houndmaster Loksey", false, { { 7710, "Loksey's Training Stick" }, { 7756, "Dog Training Gloves" }, { 274292, "Houndmaster Boomerang" }, { 3456, "Dog Whistle" } } },
	{ "Arcanist Doan", false, { { 7714, "Hypnotic Blade" }, { 7713, "Illusionary Rod" }, { 274293, "Spellsever Crossbow" }, { 7712, "Mantle of Doan" }, { 7711, "Robe of Doan" }, { 274294, "Library Walkers" } } },
})
Dungeon("gnomer", 29, 38, {
	{ "Grubbis", false, { { 9445, "Grubbis Paws" }, { 274043, "Irradiated Shield" }, { 274042, "Skullduggery Belt" } } },
	{ "Viscous Fallout", false, { { 9454, "Acidic Walkers" }, { 9452, "Hydrocane" }, { 9453, "Toxic Revenger" } } },
	{ "Electrocutioner 6000", false, { { 9448, "Spidertank Oilrag" }, { 9447, "Electrocutioner Lagnut" }, { 9446, "Electrocutioner Leg" } } },
	{ "Crowd Pummeler 9-60", false, { { 9450, "Gnomebot Operating Boots" }, { 274068, "Thermaplugg Medal of Honor" } } },
	{ "Dark Iron Ambassador", true, { { 9455, "Emissary Cuffs" }, { 9456, "Glass Shooter" }, { 9457, "Royal Diplomatic Scepter" } } },
	{ "Mekgineer Thermaplugg", false, { { 9461, "Charged Gear" }, { 9458, "Thermaplugg's Central Core" }, { 9459, "Thermaplugg's Left Arm" }, { 9492, "Electromagnetic Gigaflux Reactivator" } } },
})
Dungeon("rfk", 30, 40, {
	{ "Roogug", false, { { 274155, "Geomancer Headdress" }, { 274152, "Roogug's Severed Head" }, { 274149, "Thornweaver Drape" } } },
	{ "Death Speaker Jargba", false, { { 6685, "Death Speaker Mantle" }, { 6682, "Death Speaker Robes" }, { 2816, "Death Speaker Scepter" } } },
	{ "Aggem Thorncurse", false, { { 6681, "Thornspike" }, { 274159, "Thorncursed Grips" }, { 274158, "Death Prophet Spine" } } },
	{ "Overlord Ramtusk", false, { { 6686, "Tusken Helm" }, { 6687, "Corpsemaker" }, { 274161, "Quillord Mail Leggings" } } },
	{ "Agathelos the Raging", false, { { 6690, "Ferine Leggings" }, { 6691, "Swinetusk Shank" }, { 274160, "Quilrager Throwing Axe" } } },
	{ "Blind Hunter", true, { { 6697, "Batwing Mantle" }, { 6696, "Nightstalker Bow" }, { 6695, "Stygian Bone Amulet" } } },
	{ "Earthcaller Halmgar", false, { { 6689, "Wind Spirit Staff" }, { 6688, "Whisperwind Headdress" } } },
	{ "Charlga Razorflank", false, { { 6693, "Agamaggan's Clutch" }, { 6694, "Heart of Agamaggan" }, { 6692, "Pronged Reaver" } } },
})
Dungeon("drowned", 35, 40, {
	{ "Zul'Alai", false, { { 274600, "Berserker Shackles" }, { 274599, "Oathbound Bracers" }, { 274598, "Bloodslash Axe" } } },
	{ "Var'Taka", false, { { 274601, "Harpoon of Command" }, { 274602, "Brinebelly Leggings" }, { 274613, "Priestess Cloak" } } },
	{ "Primeval Elemental", false, { { 274615, "Heart of the Primeval" }, { 274611, "Robe of the Drowned" }, { 274612, "Waterlogged Burial Shroud" } } },
	{ "Captain Dreadrise", false, { { 274605, "Briny Sash" }, { 274603, "Dreadfrost Saber" }, { 274604, "Frosty Blunderbuss" } } },
	{ "Deathless Marrow", false, { { 274606, "Bloodspine Staff" }, { 274614, "Knucklebone Ring" }, { 274607, "Viscera Spaulders" } } },
	{ "Min'loth the Serpent", false, { { 274610, "Ritual-Binder's Gloves" }, { 274609, "Serpentbane Crown" }, { 274608, "Maw of Min'loth" } } },
	{ "Umbra (rare spawn)", false, { { 286662, "Deep-Dweller's Grips" }, { 286658, "Umbral Scaled Belt" } } },
	{ "Gill (rare spawn)", false, { { 286649, "Tidebound Dagger" }, { 286646, "Gill's Gills" } } },
})
Dungeon("smarm", 32, 42, {
	{ "Herod", false, { { 7719, "Raging Berserker's Helm" }, { 7717, "Ravager" }, { 274295, "Band of Crimson Light" }, { 7718, "Herod's Shoulder" }, { 10330, "Scarlet Leggings" } } },
})
Dungeon("smcath", 35, 45, {
	{ "Scarlet Commander Mograine", false, { { 7723, "Mograine's Might" }, { 7726, "Aegis of the Scarlet Commander" }, { 7724, "Gauntlets of Divinity" }, { 10330, "Scarlet Leggings" } } },
	{ "High Inquisitor Whitemane", false, { { 7722, "Triune Amulet" }, { 7720, "Whitemane's Chapeau" }, { 7721, "Hand of Righteousness" } } },
	{ "High Inquisitor Fairbanks", false, { { 19509, "Dusty Mail Boots" }, { 19508, "Branded Leather Bracers" }, { 19507, "Inquisitor's Shawl" } } },
})
Dungeon("kroldok", 40, 55, {
	{ "Slavecrusher Grox", false, { { 274997, "Chain of Binding" }, { 274995, "Slavecrusher Scepter" }, { 274996, "Resistance Breaker Spaulder" } } },
	{ "Twilight Commander Zarmok", false, { { 274999, "Shadecaster's Leggings" }, { 274998, "Shadowlight Athame" }, { 275000, "Zarmok's Plated Signet" } } },
	{ "War Handler Ashka", false, { { 275001, "Bloodied Gutslicer" }, { 275002, "War Handler's Gaze" }, { 275003, "Worgbinder's Treads" } } },
	{ "Nar'gurk", false, { { 275004, "Chain of the Corruptor" }, { 275006, "Krol'dok Warplate Helmet" }, { 275005, "Krol'dok Warplate Chest" } } },
	{ "Bossman Toof", false, { { 286428, "Band of Bossman" }, { 286429, "Big-Belly Belt" }, { 286430, "Toofbreaker" } } },
	{ "Overlord Mugg", false, { { 275010, "Strongly Scented Hood" }, { 275008, "Mugg's Crosser" }, { 275009, "Emblem of Slamming" }, { 275007, "Mugg's Jabber" } } },
})
Dungeon("rfd", 40, 50, {
	{ "Tuten'kash", false, { { 10775, "Carapace of Tuten'kash" }, { 10776, "Silky Spider Cape" }, { 10777, "Arachnid Gloves" } } },
	{ "Mordresh Fire Eye", false, { { 10769, "Glowing Eye of Mordresh" }, { 10770, "Mordresh's Lifeless Skull" }, { 10771, "Deathmage Sash" } } },
	{ "Plaguemaw the Rotting", false, { { 274380, "Decaying Flesh Bands" }, { 10760, "Swine Fists" }, { 10766, "Plaguerot Sprig" } } },
	{ "Glutton", false, { { 10772, "Glutton's Cleaver" }, { 10774, "Fleshhide Shoulders" }, { 274385, "Abomination Chain" } } },
	{ "Ragglesnout", true, { { 10758, "X'caliboar" }, { 10767, "Savage Boar's Guard" }, { 10768, "Boar Champion's Belt" } } },
	{ "Amnennar the Coldbringer", false, { { 10761, "Coldrage Dagger" }, { 274381, "Coldbringer Spine" }, { 10763, "Icemetal Barbute" }, { 10762, "Robes of the Lich" }, { 10764, "Deathchill Armor" }, { 10765, "Bonefingers" } } },
})
Dungeon("ulda", 42, 52, {
	{ "Revelosh", false, { { 9387, "Revelosh's Boots" }, { 9389, "Revelosh's Spaulders" }, { 9388, "Revelosh's Armguards" }, { 9390, "Revelosh's Gloves" } } },
	{ "The Lost Dwarves", false, { { 9400, "Baelog's Shortbow" }, { 9401, "Nordic Longshank" }, { 9394, "Horned Viking Helmet" }, { 9398, "Worn Running Boots" }, { 9404, "Olaf's All Purpose Shield" }, { 9403, "Battered Viking Shield" } } },
	{ "Ironaya", false, { { 9409, "Ironaya's Bracers" }, { 9408, "Ironshod Bludgeon" }, { 9407, "Stoneweaver Leggings" }, { 274484, "Axe of Inevitable Ruin" } } },
	{ "Obsidian Sentinel", false, { { 274430, "Rock Sentinel Slicer" }, { 274425, "White Obsidian Wand" }, { 274428, "Dark Golem Breastplate" }, { 274485, "Axe of Lingering Dread" } } },
	{ "Ancient Stone Keeper", false, { { 9411, "Rockshard Pauldrons" }, { 9410, "Cragfists" }, { 274431, "Sandstorm Staff" }, { 8116, "Heraldic Belt" } } },
	{ "Galgann Firehammer", false, { { 11311, "Emberscale Cape" }, { 11310, "Flameseer Mantle" }, { 9412, "Galgann's Fireblaster" }, { 9419, "Galgann's Firehammer" }, { 9914, "Royal Scepter" } } },
	{ "Grimlok", false, { { 9415, "Grimlok's Tribal Vestments" }, { 9416, "Grimlok's Charge" }, { 9414, "Oilskin Leggings" }, { 7539, "Champion's Leggings" } } },
	{ "Archaedas", false, { { 11118, "Archaedic Stone" }, { 274432, "Stone Keeper Spire" }, { 9413, "The Rockpounder" }, { 9418, "Stoneslayer" } } },
})
Dungeon("mara", 46, 55, {
	{ "Noxxion", false, { { 17744, "Heart of Noxxion" }, { 17745, "Noxious Shooter" }, { 17746, "Noxxion's Shackles" } } },
	{ "Lord Vyletongue", false, { { 17754, "Infernal Trickster Leggings" }, { 275864, "Putridus Wall" }, { 17752, "Satyr's Lash" }, { 17755, "Satyrmane Sash" } } },
	{ "Razorlash", false, { { 17750, "Chloromesh Girdle" }, { 17749, "Phytoskin Spaulders" }, { 17751, "Brusslehide Leggings" }, { 17748, "Vinerot Sandals" } } },
	{ "Meshlok the Harvester", true, { { 17741, "Nature's Embrace" }, { 17767, "Bloomsprout Headpiece" }, { 17742, "Fungus Shroud Armor" } } },
	{ "Celebras the Cursed", false, { { 17738, "Claw of Celebras" }, { 17740, "Soothsayer's Headdress" }, { 17739, "Grovekeeper's Drape" } } },
	{ "Landslide", false, { { 17734, "Helm of the Mountain" }, { 17737, "Cloud Stone" }, { 17736, "Rockgrip Gauntlets" }, { 17943, "Fist of Stone" } } },
	{ "Tinkerer Gizlock", false, { { 17719, "Inventor's Focal Sword" }, { 17718, "Gizlock's Hypertech Buckler" }, { 17717, "Megashot Rifle" } } },
	{ "Princess Theradras", false, { { 17714, "Bracers of the Stone Princess" }, { 17713, "Blackstone Ring" }, { 17715, "Eye of Theradras" }, { 17707, "Gemshard Heart" }, { 17711, "Elemental Rockridge Leggings" }, { 17710, "Charstone Dirk" }, { 17766, "Princess Theradras' Scepter" } } },
	{ "Rotgrip", false, { { 17732, "Rotgrip Mantle" }, { 17728, "Albino Crocscale Boots" }, { 17730, "Gatorbite Axe" } } },
})
Dungeon("alcaz", 48, 53, {
	{ "Tidemistress Ca'zass", false, { { 276736, "Seascale Bracers" }, { 276737, "Cloak of the Tidemistress" }, { 276735, "Tidesong Wand" } } },
	{ "Overseer Wrex", false, { { 276734, "Wrex's Pinky Ring" }, { 276733, "Grips of Control" }, { 276732, "Alcaz Willcrusher" } } },
	{ "The Questioner", false, { { 276743, "Fingerbreaker Stamp" }, { 276741, "Defias Enforcer's Shoulderpads" }, { 276742, "Girdle of Extracted Answers" } } },
	{ "Katerina the Cleaner", false, { { 276739, "Cutthroat Chestguard" }, { 276738, "Katerina's Shanker" }, { 276740, "Sentimental Locket" } } },
	{ "Zarla Ober / Blazeroar", false, { { 276746, "Defias Enforcer's Legguards" }, { 276744, "Zarla's Snack Pouch" }, { 276745, "Beastbond Robe" } } },
})

-- the new dungeons' sets
for _, id in ipairs({ 286978, 286979, 286980, 271207, 271214 }) do L(id, "Rotmender's Raiment", S.Drop(nil, "ruins")) end
for _, id in ipairs({ 273051, 273044, 286989, 286988, 286987 }) do L(id, "Violet Sorcerer's Vestments", S.Drop(nil, "dalaran")) end
for _, id in ipairs({ 275006, 287014, 275005, 287012, 287013 }) do L(id, "Krol'dok Battlegear", S.Drop(nil, "kroldok")) end
for _, id in ipairs({ 287019, 276741, 287020, 276746, 287021 }) do L(id, "Defias Enforcer's Garb", S.Drop(nil, "alcaz")) end
L(284715, "First Mate Band", S.Drop("Mr. Smite", "dmines"))

-- Alterac Valley (level 55 and 60) and Arathi Basin (58-60 versions)
local function AV(standing) return S.PvP("av", standing) end
for _, e in ipairs({
	{ 19084, "Stormpike Soldier's Cloak", "honored", A }, { 19086, "Stormpike Sage's Cloak", "honored", A },
	{ 19091, "Stormpike Plate Girdle", "honored", A }, { 19092, "Stormpike Mail Girdle", "honored", A },
	{ 19093, "Stormpike Leather Girdle", "honored", A }, { 19094, "Stormpike Cloth Girdle", "honored", A },
	{ 19097, "Stormpike Soldier's Pendant", "honored", A }, { 19098, "Stormpike Sage's Pendant", "honored", A },
	{ 19100, "Electrified Dagger", "revered", A }, { 19104, "Stormstrike Hammer", "revered", A }, { 19102, "Crackling Staff", "revered", A },
	{ 19083, "Frostwolf Legionnaire's Cloak", "honored", H }, { 19085, "Frostwolf Advisor's Cloak", "honored", H },
	{ 19087, "Frostwolf Plate Belt", "honored", H }, { 19088, "Frostwolf Mail Belt", "honored", H },
	{ 19089, "Frostwolf Leather Belt", "honored", H }, { 19090, "Frostwolf Cloth Belt", "honored", H },
	{ 19095, "Frostwolf Legionnaire's Pendant", "honored", H }, { 19096, "Frostwolf Advisor's Pendant", "honored", H },
	{ 19099, "Glacial Blade", "revered", H }, { 19103, "Frostbite", "revered", H }, { 19101, "Whiteout Staff", "revered", H },
	{ 19323, "The Unstoppable Force", "exalted" }, { 19324, "The Lobotomizer", "exalted" }, { 19321, "The Immovable Object", "exalted" },
	{ 19325, "Don Julio's Band", "exalted" }, { 21563, "Don Rodrigo's Band", "exalted" },
}) do
	L(e[1], e[2], AV(e[3]), e[4])
end
local function AB(standing) return S.PvP("ab", standing) end
for _, e in ipairs({
	{ 20043, "Highlander's Chain Girdle", "honored", A }, { 20047, "Highlander's Cloth Girdle", "honored", A },
	{ 20042, "Highlander's Lamellar Girdle", "honored", A }, { 20045, "Highlander's Leather Girdle", "honored", A },
	{ 20046, "Highlander's Lizardhide Girdle", "honored", A }, { 20041, "Highlander's Plate Girdle", "honored", A },
	{ 20050, "Highlander's Chain Greaves", "revered", A }, { 20054, "Highlander's Cloth Boots", "revered", A },
	{ 20049, "Highlander's Lamellar Greaves", "revered", A }, { 20052, "Highlander's Leather Boots", "revered", A },
	{ 20053, "Highlander's Lizardhide Boots", "revered", A }, { 20048, "Highlander's Plate Greaves", "revered", A },
	{ 20055, "Highlander's Chain Pauldrons", "exalted", A }, { 20061, "Highlander's Epaulets", "exalted", A },
	{ 20058, "Highlander's Lamellar Spaulders", "exalted", A }, { 20059, "Highlander's Leather Shoulders", "exalted", A },
	{ 20060, "Highlander's Lizardhide Shoulders", "exalted", A }, { 20057, "Highlander's Plate Spaulders", "exalted", A },
	{ 20073, "Cloak of the Honor Guard", "exalted", A }, { 20069, "Ironbark Staff", "exalted", A }, { 20070, "Sageclaw", "exalted", A },
	{ 20150, "Defiler's Chain Girdle", "honored", H }, { 20195, "Defiler's Mail Girdle", "honored", H },
	{ 20163, "Defiler's Cloth Girdle", "honored", H }, { 20190, "Defiler's Leather Girdle", "honored", H },
	{ 20171, "Defiler's Lizardhide Girdle", "honored", H }, { 20204, "Defiler's Plate Girdle", "honored", H },
	{ 20154, "Defiler's Chain Greaves", "revered", H }, { 20199, "Defiler's Mail Greaves", "revered", H },
	{ 20159, "Defiler's Cloth Boots", "revered", H }, { 20186, "Defiler's Leather Boots", "revered", H },
	{ 20167, "Defiler's Lizardhide Boots", "revered", H }, { 20208, "Defiler's Plate Greaves", "revered", H },
	{ 20158, "Defiler's Chain Pauldrons", "exalted", H }, { 20203, "Defiler's Mail Pauldrons", "exalted", H },
	{ 20176, "Defiler's Epaulets", "exalted", H }, { 20194, "Defiler's Leather Shoulders", "exalted", H },
	{ 20175, "Defiler's Lizardhide Shoulders", "exalted", H }, { 20212, "Defiler's Plate Spaulders", "exalted", H },
	{ 20068, "Deathguard's Cloak", "exalted", H }, { 20220, "Ironbark Staff", "exalted", H }, { 20214, "Mindfang", "exalted", H },
}) do
	L(e[1], e[2], AB(e[3]), e[4])
end
