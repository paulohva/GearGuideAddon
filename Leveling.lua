-- Well Geared: items for the way up, and the level-60 reputation and PvP items outside the BiS lists.
-- Written by hand (Items.lua is generated), checked on 2026-12-12.
-- The ids here are not confirmed yet: /wellgeared verificar checks them in the game.
-- The names are short labels filled out (only shown until the game sends the real name; nil where only the
-- number is known), so the check doesn't compare them.
-- The window only shows an item when the character can wear it, its level fits and it beats what is worn.
-- opts: faction = "Alliance" | "Horde", class = "MAGE" (class quests)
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
