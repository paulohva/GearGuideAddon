-- Score tab: what counts and for how much. Everything the score uses is in this file; the characters only
-- store raw facts, so changing a number here changes every character's score at once, without logging in again.
-- The Score tab's own functions and data live in ns.CS (this one, CharTables, CharScan, CharPoints, CharTab).
local _, ns = ...
local CS = ns.CS

----------------------------------------------------------------------------------------------------
-- weights

CS.W = {
	level = 1000,          -- a level 60; below it, by the square of the level (level 30 = a quarter)
	hour = 20,             -- x the square root of the hours played (100 h = 200, 400 h = 400)
	-- gear: only what is worn gives points, each slot by its item level
	quality = { [0] = 0.2, [1] = 0.4, [2] = 0.7, [3] = 1, [4] = 1.5, [5] = 2.5, [6] = 2.5, [7] = 1 }, -- x the item level
	tierQuality = { T05 = 1.1 }, -- a Tier 0.5 piece, rare or epic: a little more than a rare; the other tiers go by their quality
	prof = 1, secondary = 0.4,  -- x the skill
	recipe = 0.5,          -- each recipe learned
	dungeon = 30,          -- each level 60 dungeon finished, once: the repeats are counted but give nothing
	rep = { [6] = 15, [7] = 40, [8] = 100 }, -- Honored, Revered, Exalted
	legacy = 30,           -- each Legacy point
	pvpRank = 40,          -- each rank (the highest seen)
	honorKill = 3,         -- x the square root of the honorable kills
	earned = 5,            -- each 100g earned since the character was made (1400g = 70); the gold it has now gives none
	quest = 0.25, zone = 3,
	riding = { [75] = 100, [150] = 300 },
}

CS.TIERS = { "T0", "T05", "ZG", "AQ20", "T1", "T2", "T25", "T3" }
CS.TIER_NAME = { T0 = "T0", T05 = "T0.5", ZG = "Zul'Gurub", AQ20 = "AQ20", T1 = "T1", T2 = "T2", T25 = "T2.5", T3 = "T3" }

----------------------------------------------------------------------------------------------------
-- dungeons and raids. How many times each was finished is the highest of three counts:
--   stat    the game's own statistic for the final boss (counts since the character was made)
--   journal the run log of the player's dungeon journal addon, when there is one (`name` is the name it uses)
--   boss    our own count of the final boss (encounter ids), from the day this version was installed
-- `name` is also what the counts are saved under: it doesn't change with the language (`pt` is shown in Portuguese).

-- the level 60 ones
CS.DUNGEONS = {
	{ name = "Stratholme: Undead", pt = "Stratholme: Mortos-vivos", stat = { 1097, 15031 }, boss = { 484 } },
	{ name = "Stratholme: Living", pt = "Stratholme: Vivos", boss = { 478 } },
	{ name = "Scholomance", pt = "Scolomântia", stat = { 15030 }, boss = { 2801 } },
	{ name = "Upper Blackrock Spire", pt = "Pico da Rocha Negra Superior", stat = { 1096 }, boss = { 3069, 280 } },
	{ name = "Lower Blackrock Spire", pt = "Pico da Rocha Negra Inferior", stat = { 6145 }, boss = { 275 } },
	{ name = "Shaper's Terrace", stat = { 63574 }, boss = { 3502 } },
	{ name = "Blackmaw Hold", boss = { 3334 } },
	{ name = "Dire Maul: North", pt = "Gládio Cruel: Norte", stat = { 6146 }, boss = { 368 } },
	{ name = "Dire Maul: West", pt = "Gládio Cruel: Oeste", boss = { 361 } },
	{ name = "Dire Maul: East", pt = "Gládio Cruel: Leste", boss = { 346 } },
	{ name = "Blackrock Depths", pt = "Abismo Rocha Negra", stat = { 1095 }, boss = { 2790 } },
	{ name = "Sunken Temple", pt = "Templo de Atal'Hakkar", stat = { 6144 }, boss = { 493, 2959, 3584 } },
}

-- `points`: once, the first time, as the dungeons
CS.RAIDS = {
	{ name = "Hyjal Summit", stat = { 63580 }, boss = { 3349 }, points = 150 },
	{ name = "Barrow Deeps", stat = { 63581 }, boss = { 3490 }, points = 150 },
	{ name = "Onyxia's Lair", pt = "Covil da Onyxia", stat = { 1098 }, boss = { 1084 }, points = 100 },
	{ name = "Molten Core", pt = "Núcleo Derretido", boss = { 672 }, points = 150 },
	{ name = "Zul'Gurub", boss = { 793 }, points = 100 },
	{ name = "Blackwing Lair", pt = "Covil Asa Negra", boss = { 617 }, points = 200 },
	{ name = "Ruins of Ahn'Qiraj", pt = "Ruínas de Ahn'Qiraj", boss = { 723 }, points = 100 },
	{ name = "Temple of Ahn'Qiraj", pt = "Templo de Ahn'Qiraj", boss = { 717 }, points = 250 },
	{ name = "Naxxramas", boss = { 1114 }, points = 300 },
}

----------------------------------------------------------------------------------------------------
-- the game's statistics we keep (besides the bosses above)

CS.STAT = { quests = 98, honorKills = 588, deaths = 60, bgPlayed = 839, bgWon = 840 }
-- gold since the character was made; total = loot + quests + vendors + auctions (no trades nor mail from players)
CS.GOLD_STAT = { total = 328, loot = 333, quests = 326, vendors = 921, auctions = 919, most = 334 }
CS.RECIPE_STATS = { 178, 1729, 1730, 1734, 1740, 1741, 1745, 1748, 3216 }

-- skill lines
CS.PROFS = { 171, 164, 333, 202, 182, 165, 186, 393, 197 }
CS.SECONDARY = { 185, 129, 356 }
CS.RIDING = 762
CS.RIDING_SPELLS = { [33388] = 75, [33391] = 150 }

-- the game's two tracks: PvP rank (the character's) and Legacy (the account's)
CS.PVP_FACTION, CS.LEGACY_FACTION = 2800, 2802
CS.LEGACY_CURRENCY = 4225 -- the Legacy points, to ask the game how many there are in all
