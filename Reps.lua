-- Well Geared: the reputation each reputation item needs. GENERATED: don't edit by hand. standing:
-- the game's id (5 Friendly, 6 Honored, 7 Revered, 8 Exalted); the window compares it with the character's standing.
local _, ns = ...
local D = ns.Data

D.REPS_CHECKED = "2026-12-13"
D.REP_NEED = {
	[271903] = { faction = 2799, standing = 5 }, -- Enriched Seal, Bryanna Embreeze
	[271906] = { faction = 2799, standing = 5 }, -- Volunteer's Lucky Seal, Bryanna Embreeze
	[271907] = { faction = 2799, standing = 6 }, -- Expeditionary's Cape, Bryanna Embreeze
	[271908] = { faction = 2799, standing = 6 }, -- Theramore Signet, Bryanna Embreeze
	[271913] = { faction = 2799, standing = 6 }, -- Militant's Band, Bryanna Embreeze
	[271917] = { faction = 2799, standing = 6 }, -- Seal of the Expedition, Bryanna Embreeze
	[271924] = { faction = 2799, standing = 7 }, -- Rebels' Rugged Reaper, Bryanna Embreeze
	[271928] = { faction = 2799, standing = 7 }, -- Clever Expeditionary's Spellblade, Bryanna Embreeze
	[271932] = { faction = 2799, standing = 7 }, -- Insurgent's Manifesto, Bryanna Embreeze
	[271936] = { faction = 2799, standing = 7 }, -- Guerrilla's Jagged Mace, Bryanna Embreeze
	[271940] = { faction = 2799, standing = 8 }, -- Theramore Gauntlets, Bryanna Embreeze
	[271945] = { faction = 2799, standing = 8 }, -- Theramore Handwraps, Bryanna Embreeze
	[271948] = { faction = 2799, standing = 8 }, -- Theramore Gloves, Bryanna Embreeze
	[271950] = { faction = 2799, standing = 8 }, -- Theramore Handguards, Bryanna Embreeze
	[271953] = { faction = 2799, standing = 8 }, -- Theramore Shoulderpads, Bryanna Embreeze
	[271954] = { faction = 2799, standing = 8 }, -- Theramore Shoulders, Bryanna Embreeze
	[271955] = { faction = 2799, standing = 8 }, -- Theramore Pauldrons, Bryanna Embreeze
	[271956] = { faction = 2799, standing = 8 }, -- Theramore Epaulets, Bryanna Embreeze
	[271957] = { faction = 2799, standing = 8 }, -- Theramore Mantle, Bryanna Embreeze
	[271959] = { faction = 2799, standing = 8 }, -- Theramore Spaulders, Bryanna Embreeze
	[272060] = { faction = 2798, standing = 5 }, -- Relentless Raider's Seal, Creeg Bothunk
	[272061] = { faction = 2798, standing = 5 }, -- Darkspear Voodoo Seal, Creeg Bothunk
	[272063] = { faction = 2798, standing = 6 }, -- Darkspear Raider's Cloak, Creeg Bothunk
	[272064] = { faction = 2798, standing = 6 }, -- Insurgent's Band, Creeg Bothunk
	[272068] = { faction = 2798, standing = 6 }, -- Darkspear Signet, Creeg Bothunk
	[272072] = { faction = 2798, standing = 6 }, -- Darkspear Warding Pendant, Creeg Bothunk
	[272079] = { faction = 2798, standing = 7 }, -- Darkspear Raider's Reaper, Creeg Bothunk
	[272083] = { faction = 2798, standing = 7 }, -- Darkspear Insurgent's Spellblade, Creeg Bothunk
	[272087] = { faction = 2798, standing = 7 }, -- Tome of the Darkspear Prophecy, Creeg Bothunk
	[272091] = { faction = 2798, standing = 7 }, -- Darkspear Skirmisher's Bludgeon, Creeg Bothunk
	[272095] = { faction = 2798, standing = 8 }, -- Raider Gauntlets, Creeg Bothunk
	[272097] = { faction = 2798, standing = 8 }, -- Raider Handwraps, Creeg Bothunk
	[272099] = { faction = 2798, standing = 8 }, -- Raider Gloves, Creeg Bothunk
	[272101] = { faction = 2798, standing = 8 }, -- Raider Handguards, Creeg Bothunk
	[272103] = { faction = 2798, standing = 8 }, -- Darkspear Shoulderpads, Creeg Bothunk
	[272104] = { faction = 2798, standing = 8 }, -- Darkspear Shoulders, Creeg Bothunk
	[272105] = { faction = 2798, standing = 8 }, -- Darkspear Pauldrons, Creeg Bothunk
	[272106] = { faction = 2798, standing = 8 }, -- Darkspear Epaulets, Creeg Bothunk
	[272107] = { faction = 2798, standing = 8 }, -- Darkspear Mantle, Creeg Bothunk
	[272108] = { faction = 2798, standing = 8 }, -- Darkspear Spaulders, Creeg Bothunk
	[272957] = { faction = 2799, standing = 8 }, -- Theramore Shoulderguards, Bryanna Embreeze
	[272958] = { faction = 2798, standing = 8 }, -- Darkspear Shoulderguards, Creeg Bothunk
	[274740] = { faction = 470, standing = 5 }, -- Quilted Cloak, Winklespark
	[274741] = { faction = 470, standing = 5 }, -- Rumpled Kilt, Winklespark
	[274742] = { faction = 470, standing = 5 }, -- Ratchet Wristwraps, Winklespark
	[274743] = { faction = 470, standing = 6 }, -- Defective Samophlange, Winklespark
	[274744] = { faction = 470, standing = 6 }, -- Barrens Basher, Winklespark
	[274745] = { faction = 21, standing = 5 }, -- Deckswabber's Mitts, Gezzy Gunkgear
	[274746] = { faction = 21, standing = 5 }, -- Sea Giant's Toe Ring, Gezzy Gunkgear
	[274747] = { faction = 21, standing = 5 }, -- Soggy Boots, Gezzy Gunkgear
	[274748] = { faction = 21, standing = 6 }, -- Booty Bay Bruiser's Buckshot, Gezzy Gunkgear
	[274749] = { faction = 21, standing = 6 }, -- Souvenir Sea Shell, Gezzy Gunkgear
	[274750] = { faction = 369, standing = 5 }, -- Reflective Wristguards, Rettrick
	[274751] = { faction = 369, standing = 5 }, -- Sunburn Spaulders, Rettrick
	[274752] = { faction = 369, standing = 5 }, -- Sandstorm Cover, Rettrick
	[274753] = { faction = 369, standing = 6 }, -- Jhordy's Misplaced Screwdriver, Rettrick
	[274754] = { faction = 369, standing = 6 }, -- Suspicious Spare Part, Rettrick
	[274755] = { faction = 577, standing = 5 }, -- Steamwheedle Grips, Zippie Fizzbolt
	[274756] = { faction = 577, standing = 5 }, -- Impractical Headwarmer, Zippie Fizzbolt
	[274757] = { faction = 577, standing = 5 }, -- Substandard Belt Chain, Zippie Fizzbolt
	[274758] = { faction = 577, standing = 5 }, -- Coldmetal Guard, Zippie Fizzbolt
	[274759] = { faction = 577, standing = 6 }, -- Everlook Pathcarver, Zippie Fizzbolt
	[274761] = { faction = 577, standing = 6 }, -- Parachute-Priest Pager, Zippie Fizzbolt
	[275968] = { faction = 2819, standing = 5 }, -- Initiate's Signet of Ferocity, Nelanna Keeneye
	[275969] = { faction = 2819, standing = 5 }, -- Initiate's Signet of Brilliance, Nelanna Keeneye
	[275970] = { faction = 2819, standing = 5 }, -- Initiate's Signet of Resolve, Nelanna Keeneye
	[275971] = { faction = 2819, standing = 5 }, -- Initiate's Signet of Vigilance, Nelanna Keeneye
	[275972] = { faction = 2819, standing = 6 }, -- Tracker's Signet of Ferocity
	[275973] = { faction = 2819, standing = 6 }, -- Tracker's Signet of Brilliance
	[275974] = { faction = 2819, standing = 6 }, -- Tracker's Signet of Resolve
	[275975] = { faction = 2819, standing = 6 }, -- Tracker's Signet of Vigilance
	[275976] = { faction = 2819, standing = 7 }, -- Watcher's Signet of Ferocity
	[275977] = { faction = 2819, standing = 7 }, -- Watcher's Signet of Brilliance
	[275979] = { faction = 2819, standing = 7 }, -- Watcher's Signet of Resolve
	[275980] = { faction = 2819, standing = 7 }, -- Watcher's Signet of Vigilance
	[275981] = { faction = 2819, standing = 8 }, -- Warden's Signet of Ferocity
	[275982] = { faction = 2819, standing = 8 }, -- Warden's Signet of Brilliance
	[275983] = { faction = 2819, standing = 8 }, -- Warden's Signet of Resolve
	[275984] = { faction = 2819, standing = 8 }, -- Warden's Signet of Vigilance
	[276200] = { faction = 2827, standing = 5 }, -- Crawler's Clackers, Friz Frazzlespark
	[276201] = { faction = 2827, standing = 5 }, -- Misplaced Pantaloons, Friz Frazzlespark
	[276202] = { faction = 2827, standing = 5 }, -- Disengagement Ring, Friz Frazzlespark
	[276203] = { faction = 2827, standing = 6 }, -- Primitive Fishing Pole, Friz Frazzlespark
	[276204] = { faction = 2827, standing = 6 }, -- Thrash's Trash, Friz Frazzlespark
}
