-- Well Geared: the items of every spec's lists (raid = Phase 1 raid, prebis = pre-raid, realistic = realistic
-- pre-raid, def = Protection Warrior defense-cap list, alt = two-handed Fury). GENERATED: don't edit by hand.
-- I(id, "English name", kind, "where to get it pt", "where to get it en", unverified): unverified = the id is not
-- confirmed yet; /wellgeared verificar checks them in the game.
local _, ns = ...
local D = ns.Data
local P = ns.P
local ITEMS = {}
D.ITEMS = ITEMS
local function I(id, name, kind, pt, en, unverified)
	ITEMS[id] = { name = name, src = { kind = kind, text = P(pt, en) }, unverified = unverified or nil }
end

I(647, "Destiny", "world", "Bind-on-equip cai do mundo, levels 54 to 60, leilão", "Bind-on-equip world drop, levels 54 to 60, Auction House", true)
I(10263, "Adventurer's Shoulders of the Tiger", "world", "Bind-on-equip cai do mundo, leilão", "Bind-on-equip world drop, Auction House", true)
I(10829, "Dragon's Eye", "drop", "Shade of Eranikus, Templo de Atal'Hakkar", "Shade of Eranikus, Sunken Temple", true)
I(10847, "Dragon's Call", "drop", "Shade of Eranikus (5709), Templo de Atal'Hakkar", "Shade of Eranikus (5709), Sunken Temple")
I(11662, "Ban'thok Sash", "drop", "Ok'thor the Breaker, Abismo Rocha Negra", "Ok'thor the Breaker, Blackrock Depths")
I(11684, "Ironfoe", "drop", "Emperor Dagran Thaurissan (9019), Abismo Rocha Negra", "Emperor Dagran Thaurissan (9019), Blackrock Depths")
I(11822, "Omnicast Boots", "drop", "Golem Lord Argelmach, Abismo Rocha Negra", "Golem Lord Argelmach, Blackrock Depths")
I(11832, "Burst of Knowledge", "drop", "Ambassador Flamelash, Abismo Rocha Negra", "Ambassador Flamelash, Blackrock Depths")
I(11904, "Spirit of Aquementas", "quest", "missão It's Dangerous to Go Alone (3962), Cratera Un'Goro", "Quest It's Dangerous to Go Alone (3962), Un'Goro Crater")
I(12462, "Embrace of the Wind Serpent", "drop", "Shade of Hakkar, Templo de Atal'Hakkar (~2%)", "Shade of Hakkar, Sunken Temple (~2%)", true)
I(12543, "Songstone of Ironforge", "quest", "missão The Princess's Surprise 4363", "quest The Princess's Surprise 4363")
I(12545, "Eye of Orgrimmar", "quest", "missão The Princess Saved (4004), Abismo Rocha Negra", "Quest The Princess Saved (4004), Blackrock Depths")
I(12553, "Swiftwalker Boots", "drop", "Princess Moira Bronzebeard, Abismo Rocha Negra", "Princess Moira Bronzebeard, Blackrock Depths", true)
I(12590, "Felstriker", "drop", "Warchief Rend Blackhand, Pico da Rocha Negra Superior", "Warchief Rend Blackhand, Upper Blackrock Spire")
I(12602, "Draconian Deflector", "drop", "Boss: General Drakkisath (Pico da Rocha Negra Superior), about 23%", "Boss: General Drakkisath (Upper Blackrock Spire), about 23%")
I(12632, "Storm Gauntlets", "craft", "Couraria", "Leatherworking", true)
I(12640, "Lionheart Helm", "craft", "Ferraria, pré-raide, vinculado ao equipar; plano (12717) também cai de Well of Sorrow e The Barrow Deeps", "Blacksmithing, pre-raid, binds when equipped; plans (12717) also drop from Well of Sorrow and The Barrow Deeps")
I(12653, "Riphook", "drop", "Shadow Caçador Vosh'gajin (9236), Pico da Rocha Negra Inferior", "Shadow Hunter Vosh'gajin (9236), Lower Blackrock Spire", true)
I(12783, "Heartseeker", "craft", "Weaponsmith (Ferraria)", "Weaponsmith (Blacksmithing)", true)
I(12927, "Truestrike Shoulders", "drop", "Pyroguard Emberseer, Pico da Rocha Negra Superior (1.5% acerto)", "Pyroguard Emberseer, Upper Blackrock Spire (1.5% hit)", true)
I(12930, "Briarwood Reed (trinket 2)", "drop", "Jed Runewatcher, Pico da Rocha Negra Superior (rare spawn)", "Jed Runewatcher, Upper Blackrock Spire (rare spawn)")
I(12936, "Battleborn Armbraces", "drop", "Warchief Rend Blackhand, Pico da Rocha Negra Superior", "Warchief Rend Blackhand, Upper Blackrock Spire")
I(12939, "Dal'Rend's Tribal Guardian", "drop", "Warchief Rend Blackhand, Pico da Rocha Negra Superior", "Warchief Rend Blackhand, Upper Blackrock Spire", true)
I(12940, "Dal'Rend's Sacred Charge", "drop", "Warchief Rend Blackhand, Pico da Rocha Negra Superior", "Warchief Rend Blackhand, Upper Blackrock Spire")
I(12963, "Blademaster Leggings", "drop", "Pico da Rocha Negra Superior", "Upper Blackrock Spire")
I(13091, "Medallion of Grand Marshal Morris", "world", "cai do mundo, vinculado ao equipar", "World drop, binds when equipped", true)
I(13098, "Painweaver Band", "drop", "General Drakkisath (10363), Pico da Rocha Negra Superior", "General Drakkisath (10363), Upper Blackrock Spire")
I(13141, "Tooth of Gnarr", "drop", "General Drakkisath, Pico da Rocha Negra Superior", "General Drakkisath, Upper Blackrock Spire")
I(13170, "Skyshroud Leggings", "drop", "Highlord Omokk, Pico da Rocha Negra Inferior", "Highlord Omokk, Lower Blackrock Spire")
I(13178, "Rosewine Circle", "drop", "Urok Doomhowl, Pico da Rocha Negra Inferior", "Urok Doomhowl, Lower Blackrock Spire")
I(13211, "Slashclaw Bracers", "drop", "Halycon, Pico da Rocha Negra Inferior (1% acerto)", "Halycon, Lower Blackrock Spire (1% hit)", true)
I(13213, "Smolderweb's Eye", "drop", "Mother Smolderweb, Pico da Rocha Negra Inferior", "Mother Smolderweb, Lower Blackrock Spire")
I(13255, "Trueaim Gauntlets", "drop", "Shadow Caçador Vosh'gajin, Pico da Rocha Negra Inferior", "Shadow Hunter Vosh'gajin, Lower Blackrock Spire", true)
I(13340, "Cape of the Black Baron", "drop", "Baron Rivendare, Stratholme", "Baron Rivendare, Stratholme")
I(13346, "Robes of the Exalted", "drop", "Baron Rivendare, Stratholme (~14%)", "Baron Rivendare, Stratholme (~14%)", true)
I(13360, "Gift of the Elven Magi", "drop", "Dathrohan ou Balnazzar, Stratholme", "Dathrohan or Balnazzar, Stratholme")
I(13396, "Skul's Ghastly Touch", "drop", "Skul, Stratholme", "Skul, Stratholme")
I(13938, "Bonecreeper Stylus", "drop", "Darkmaster Gandling, Scolomântia", "Darkmaster Gandling, Scholomance")
I(13954, "Verdant Footpads", "drop", "Stonespine, Stratholme", "Stonespine, Stratholme", true)
I(13963, "Voone's Vice Grips", "quest", "missão Warlord's Command (Horde) ou Maxwell's Mission (Alliance), Pico da Rocha Negra Inferior (1.5% acerto)", "Quest Warlord's Command (Horde) or Maxwell's Mission (Alliance), Lower Blackrock Spire (1.5% hit)", true)
I(13964, "Witchblade", "drop", "Darkmaster Gandling, Scolomântia", "Darkmaster Gandling, Scholomance")
I(13965, "Blackhand's Breadth", "quest", "missão For The Horde! (4974) / General Drakkisath's Demise (5102)", "quest For The Horde! (4974) / General Drakkisath's Demise (5102)")
I(13967, "Windreaver Greaves", "drop", "Scolomântia", "Scholomance")
I(13968, "Eye of the Beast", "quest", "missão For The Horde! (4974), Pico da Rocha Negra Superior", "Quest For The Horde! (4974), Upper Blackrock Spire")
I(13969, "Loomguard Armbraces", "drop", "Kirtonos, Scolomântia", "Kirtonos, Scholomance")
I(13984, "Darrowspike", "quest", "missão The Lich, Ras Frostwhisper (5466), Scolomântia (guaranteed missão reward)", "Quest The Lich, Ras Frostwhisper (5466), Scholomance (guaranteed quest reward)")
I(14139, "Mooncloth Shoulders", "craft", "Alfaiataria; vinculado ao equipar", "Tailoring; binds when equipped")
I(14146, "Gloves of Spell Mastery", "craft", "Alfaiataria; Blackhand mobs, Pico da Rocha Negra", "Tailoring; Blackhand mobs, Blackrock Spire")
I(14152, "Robe of the Archmage", "craft", "Alfaiataria molde, Firebrand Pyromancer, Pico da Rocha Negra", "Tailoring pattern, Firebrand Pyromancer, Blackrock Spire")
I(14153, "Robe of the Void", "craft", "Alfaiataria, Bruxo apenas", "Tailoring, Warlock only")
I(14553, "Sash of Mercy", "world", "cai do mundo, leilão", "world drop, Auction House")
I(14557, "The Lion Horn of Stormwind", "world", "cai do mundo, vinculado ao equipar", "World drop, binds when equipped", true)
I(14615, "Bloodmail Gauntlets", "drop", "Scolomântia", "Scholomance")
I(14616, "Bloodmail Boots", "drop", "Scolomântia", "Scholomance")
I(15056, "Stormshroud Armor", "craft", "Elemental Couraria, Bind on Equip (2% crítico, 1% dodge, no Agility)", "Elemental Leatherworking, Bind on Equip (2% crit, 1% dodge, no Agility)")
I(15057, "Stormshroud Pants", "craft", "Elemental Couraria, Bind on Equip", "Elemental Leatherworking, Bind on Equip")
I(15058, "Stormshroud Shoulders", "craft", "Elemental Couraria, Bind on Equip", "Elemental Leatherworking, Bind on Equip")
I(15062, "Devilsaur Leggings", "craft", "Tribal Couraria (2% acerto apenas as a pair com gauntlets)", "Tribal Leatherworking (2% hit only as a pair with gauntlets)", true)
I(15063, "Devilsaur Gauntlets", "craft", "Tribal Couraria (2% acerto apenas as a pair com legs)", "Tribal Leatherworking (2% hit only as a pair with legs)", true)
I(15065, "Warbear Woolies", "craft", "Couraria, vinculado ao equipar; molde de Meilosh, Timbermaw Hold", "Leatherworking, BoE; pattern from Meilosh, Timbermaw Hold", true)
I(15411, "Mark of Fordring", "quest", "missão In Dreams (5944)", "quest In Dreams (5944)")
I(15805, "Penelope's Rose", "quest", "missão Kirtonos the Herald (5384), Scolomântia", "quest Kirtonos the Herald (5384), Scholomance")
I(15855, "Ring of Protection", "quest", "missão Hidden Treasures, Terras Pestilentas Orientais", "Quest Hidden Treasures, Eastern Plaguelands", true)
I(16058, "Fordring's Seal", "quest", "missão In Dreams (5944)", "quest In Dreams (5944)")
I(16694, "Devout Skirt", "drop", "Baron Rivendare, Stratholme (~10% in prebis)", "Baron Rivendare, Stratholme (~10% in prebis)", true)
I(16996, "Gorewood Bow", "quest", "missão The Scarlet Oracle, Demetria (6148) ou Order Must Be Restored (6187), Terras Pestilentas Orientais", "Quest The Scarlet Oracle, Demetria (6148) or Order Must Be Restored (6187), Eastern Plaguelands")
I(17045, "Blood of the Martyr", "quest", "missão Aurius' Reckoning (Stratholme)", "Quest Aurius' Reckoning (Stratholme)", true)
I(17068, "Deathbringer", "raid", "Onyxia, Covil da Onyxia", "Onyxia, Onyxia's Lair")
I(17075, "Vis'kag the Bloodletter", "raid", "Onyxia, Covil da Onyxia (cai in fewer than 2 of 100 Onyxia kills in early data; wear Yjn'raathma, Sword of the Still Wind, item 278224, de Tracker Stillwind until it cai)", "Onyxia, Onyxia's Lair (drops in fewer than 2 of 100 Onyxia kills in early data; wear Yjn'raathma, Sword of the Still Wind, item 278224, from Tracker Stillwind until it drops)")
I(17078, "Sapphiron Drape", "raid", "Onyxia, Covil da Onyxia", "Onyxia, Onyxia's Lair", true)
I(17705, "Thrash Blade", "quest", "missão Corruption of Earth e Seed, Maraudon", "Quest Corruption of Earth and Seed, Maraudon", true)
I(17713, "Blackstone Ring", "drop", "Maraudon", "Maraudon")
I(17754, "Infernal Trickster Leggings", "drop", "Lord Vyletongue, Maraudon", "Lord Vyletongue, Maraudon", true)
I(18048, "Mastersmith's Hammer", "drop", "Boss: Goraluk Anvilcrack (Pico da Rocha Negra Superior), about 21%", "Boss: Goraluk Anvilcrack (Upper Blackrock Spire), about 21%", true)
I(18204, "Eskhandar's Pelt", "raid", "Chillhowl, The Barrow Deeps (1% acerto)", "Chillhowl, The Barrow Deeps (1% hit)")
I(18205, "Eskhandar's Collar", "raid", "Onyxia, Covil da Onyxia", "Onyxia, Onyxia's Lair")
I(18314, "Ring of Demonic Guile", "drop", "Alzzin the Wildshaper, Gládio Cruel", "Alzzin the Wildshaper, Dire Maul")
I(18315, "Ring of Demonic Potency", "drop", "Boss: Alzzin the Wildshaper (Gládio Cruel), about 18%", "Boss: Alzzin the Wildshaper (Dire Maul), about 18%")
I(18316, "Obsidian Bauble", "drop", "Pusillin, Gládio Cruel", "Pusillin, Dire Maul")
I(18323, "Satyr's Bow", "drop", "Zevrim Thornhoof (11490), Gládio Cruel", "Zevrim Thornhoof (11490), Dire Maul")
I(18327, "Whipvine Cord", "drop", "Alzzin the Wildshaper, Gládio Cruel", "Alzzin the Wildshaper, Dire Maul")
I(18350, "Amplifying Cloak", "drop", "Magister Kalendris, Gládio Cruel", "Magister Kalendris, Dire Maul")
I(18371, "Mindtap Talisman", "drop", "Magister Kalendris, Gládio Cruel", "Magister Kalendris, Dire Maul")
I(18372, "Blade of the New Moon", "drop", "Immol'thar, Gládio Cruel", "Immol'thar, Dire Maul")
I(18375, "Bracers of the Eclipse", "drop", "Prince Tortheldrin, Gládio Cruel Oeste", "Prince Tortheldrin, Dire Maul West", true)
I(18392, "Distracting Dagger", "drop", "Prince Tortheldrin, Gládio Cruel Oeste", "Prince Tortheldrin, Dire Maul West")
I(18396, "Mind Carver", "drop", "Prince Tortheldrin, Gládio Cruel", "Prince Tortheldrin, Dire Maul")
I(18405, "Belt of the Archmage", "craft", "Alfaiataria", "Tailoring")
I(18407, "Felcloth Gloves", "craft", "Alfaiataria", "Tailoring")
I(18420, "Bonecrusher", "quest", "missão The Treasure of the Shen'dralar, Gládio Cruel", "Quest The Treasure of the Shen'dralar, Dire Maul", true)
I(18466, "Royal Seal of Eldre'Thalas", "quest", "Guerreiro missão Codex of Defense (7498), Gládio Cruel", "Warrior quest Codex of Defense (7498), Dire Maul")
I(18467, "Royal Seal of Eldre'Thalas", "quest", "missão Harnessing Shadows (7502), Gládio Cruel", "Quest Harnessing Shadows (7502), Dire Maul")
I(18468, "Royal Seal of Eldre'Thalas (trinket)", "quest", "Mago missão The Arcanist's Cookbook, Gládio Cruel", "Mage quest The Arcanist's Cookbook, Dire Maul")
I(18471, "Royal Seal of Eldre'Thalas", "quest", "missão Frost Shock e You (7505), Gládio Cruel", "quest Frost Shock and You (7505), Dire Maul")
I(18495, "Redoubt Cloak", "drop", "Mizzle the Crafty, baú do tributo, Gládio Cruel Norte", "Mizzle the Crafty, Dire Maul North tribute chest")
I(18497, "Sublime Wristguards", "drop", "Guard Slip'kik e Guard Mol'dar, Gládio Cruel Norte", "Guard Slip'kik and Guard Mol'dar, Dire Maul North")
I(18500, "Tarnished Elven Ring", "drop", "Mizzle the Crafty (14353), baú do tributo, Gládio Cruel Norte (1% acerto)", "Mizzle the Crafty (14353), Dire Maul North tribute chest (1% hit)")
I(18510, "Hide of the Wild", "craft", "Couraria molde, Knot Thimblejack's Cache, Gládio Cruel", "Leatherworking pattern, Knot Thimblejack's Cache, Dire Maul")
I(18527, "Harmonious Gauntlets", "drop", "King Gordok, Gládio Cruel", "King Gordok, Dire Maul")
I(18531, "Unyielding Maul", "drop", "Mizzle the Crafty, baú do tributo, Gládio Cruel Norte", "Mizzle the Crafty, Dire Maul North tribute chest", true)
I(18680, "Ancient Bone Bow", "drop", "Random cai, Scolomântia", "Random drop, Scholomance", true)
I(18691, "Dark Advisor's Pendant", "drop", "Vectus, Scolomântia", "Vectus, Scholomance")
I(18717, "Hammer of the Grand Crusader", "drop", "Grand Crusader Dathrohan ou Balnazzar, Stratholme (enchant 1248636)", "Grand Crusader Dathrohan or Balnazzar, Stratholme (enchant 1248636)")
I(18723, "Animated Chain Necklace", "drop", "Ramstein the Gorger, Stratholme", "Ramstein the Gorger, Stratholme")
I(18758, "Specter's Blade", "drop", "Death Knight Darkreaver, Scolomântia", "Death Knight Darkreaver, Scholomance", true)
I(19050, "Mantle of the Timbermaw", "craft", "Alfaiataria", "Tailoring")
I(19107, "Bloodseeker", "pvp", "missão Hero of the Stormpike ou Hero of the Frostwolf, Vale Alterac", "Quest Hero of the Stormpike or Hero of the Frostwolf, Alterac Valley")
I(19108, "Wand of Biting Cold", "pvp", "Vale Alterac missão", "Alterac Valley quests")
I(19169, "Nightfall", "craft", "Ferraria (Master Axesmith)", "Blacksmithing (Master Axesmith)")
I(19325, "Don Julio's Band", "pvp", "Vale Alterac, Exaltado", "Alterac Valley, Exalted")
I(20204, "Defiler's Plate Girdle", "pvp", "Bacia Arathi, The Defilers (faction 510), Honrado", "Arathi Basin, The Defilers (faction 510), Honored")
I(20521, "Fury Visor", "quest", "Guerreiro missão Voodoo Feathers (8425), Templo de Atal'Hakkar", "Warrior quest Voodoo Feathers (8425), Sunken Temple")
I(21278, "Stormshroud Gloves", "craft", "Elemental Couraria, Bind on Equip (1% acerto)", "Elemental Leatherworking, Bind on Equip (1% hit)")
I(22207, "Sash of the Grand Hunt", "drop", "Emperor Dagran Thaurissan, Abismo Rocha Negra", "Emperor Dagran Thaurissan, Blackrock Depths", true)
I(22232, "Marksman's Girdle", "drop", "Urok Doomhowl (10584), Pico da Rocha Negra Inferior (1% acerto)", "Urok Doomhowl (10584), Lower Blackrock Spire (1% hit)", true)
I(22234, "Mantle of Lost Hope", "drop", "Lord Roccor, Abismo Rocha Negra", "Lord Roccor, Blackrock Depths")
I(22254, "Wand of Eternal Light", "drop", "Secret Safe, Abismo Rocha Negra", "Secret Safe, Blackrock Depths")
I(22255, "Magma Forged Band", "drop", "Secret Safe, Abismo Rocha Negra", "Secret Safe, Blackrock Depths", true)
I(22267, "Spellweaver's Turban", "drop", "General Drakkisath, Pico da Rocha Negra Superior", "General Drakkisath, Upper Blackrock Spire")
I(22315, "Hammer of Revitalization", "drop", "Isalien, Gládio Cruel", "Isalien, Dire Maul", true)
I(22321, "Heart of Wyrmthalak", "drop", "Overlord Wyrmthalak, Pico da Rocha Negra Inferior", "Overlord Wyrmthalak, Lower Blackrock Spire")
I(22328, "Legplates of Vigilance", "drop", "Jarien (16101) e Sothos (16102), Stratholme; about 30% de Sothos e Jarien's Heirlooms", "Jarien (16101) and Sothos (16102), Stratholme; about 30% from Sothos and Jarien's Heirlooms")
I(22331, "Band of the Steadfast Hero", "drop", "Kormok, Scolomântia", "Kormok, Scholomance")
I(22333, "Hammer of Divine Might", "t05", "Boss/missão: Kormok (Scolomântia), summoned com the Brazier of Beckoning (missões do T0.5)", "Boss/quest: Kormok (Scholomance), summoned with the Brazier of Beckoning (Tier 0.5 questline)", true)
I(22334, "Band of Mending", "drop", "Grand Crusader Dathrohan, Stratholme", "Grand Crusader Dathrohan, Stratholme")
I(22335, "Lord Valthalak's Staff of Command (two-hand)", "drop", "Lord Valthalak, Pico da Rocha Negra Superior", "Lord Valthalak, Upper Blackrock Spire")
I(22336, "Draconian Aegis of the Legion", "drop", "Lord Valthalak", "Lord Valthalak")
I(22339, "Rune Band of Wizardry", "drop", "Lord Valthalak, Pico da Rocha Negra Superior", "Lord Valthalak, Upper Blackrock Spire")
I(22340, "Pendant of Celerity", "drop", "Lord Valthalak, Pico da Rocha Negra Superior (1% acerto)", "Lord Valthalak, Upper Blackrock Spire (1% hit)", true)
I(22342, "Leggings of Torment", "drop", "Lord Valthalak, Pico da Rocha Negra Superior", "Lord Valthalak, Upper Blackrock Spire")
I(22383, "Sageblade", "craft", "Ferraria", "Blacksmithing")
I(22385, "Titanic Leggings", "craft", "Ferraria, Armorsmith; plano: origem não confirmada", "Blacksmithing, Armorsmith; plans: origin not confirmed")
I(22395, "Totem of Rage", "drop", "Magmus, Abismo Rocha Negra", "Magmus, Blackrock Depths")
I(22397, "Idol of Ferocity", "drop", "Lord Roccor, Abismo Rocha Negra", "Lord Roccor, Blackrock Depths", true)
I(22401, "Libram of Hope", "drop", "Isalien, Gládio Cruel", "Isalien, Dire Maul", true)
I(22403, "Nacreous Shell Necklace", "drop", "Cannon Master Willey, Stratholme", "Cannon Master Willey, Stratholme")
I(22433, "Don Mauricio's Band of Domination", "drop", "Darkmaster Gandling, Scolomântia", "Darkmaster Gandling, Scholomance")
I(22673, "Outrider's Chain Leggings", "pvp", "Ravina Brado Guerreiro, Exaltado", "Warsong Gulch, Exalted")
I(23198, "Idol of Brutality", "drop", "Magistrate Barthilas, Stratholme", "Magistrate Barthilas, Stratholme", true)
I(23200, "Totem of Sustaining", "drop", "Scolomântia bosses", "Scholomance bosses")
I(226773, "Feralheart Cowl", "t05", "missões do T0.5, versão Equilíbrio", "Tier 0.5 questline, Balance version")
I(226774, "Feralheart Galoshes", "t05", "missões do T0.5, versão Equilíbrio", "Tier 0.5 questline, Balance version")
I(226775, "Feralheart Wraps", "t05", "missões do T0.5, versão Equilíbrio", "Tier 0.5 questline, Balance version")
I(226776, "Feralheart Vest", "t05", "missões do T0.5, versão Equilíbrio", "Tier 0.5 questline, Balance version")
I(226777, "Feralheart Hands", "t05", "missões do T0.5, versão Equilíbrio", "Tier 0.5 questline, Balance version")
I(226778, "Feralheart Spaulders", "t05", "missões do T0.5, versão Equilíbrio", "Tier 0.5 questline, Balance version")
I(226780, "Feralheart Cord", "t05", "conjunto T0.5, Restauração", "Tier 0.5, Restoration", true)
I(226781, "Feralheart Sandals", "t05", "conjunto T0.5, Restauração", "Tier 0.5, Restoration", true)
I(226782, "Feralheart Bindings", "t05", "conjunto T0.5, Restauração", "Tier 0.5, Restoration", true)
I(226784, "Feralheart Gauntlets", "t05", "conjunto T0.5, Restauração", "Tier 0.5, Restoration", true)
I(226785, "Feralheart Mantle", "t05", "conjunto T0.5, Restauração", "Tier 0.5, Restoration", true)
I(226786, "Feralheart Headdress", "t05", "conjunto T0.5, Restauração", "Tier 0.5, Restoration", true)
I(226789, "Feralheart Girdle", "t05", "conjunto T0.5, etapa 2 (0.7% acerto)", "Tier 0.5, step 2 (0.7% hit)", true)
I(226791, "Feralheart Trousers", "t05", "conjunto T0.5, etapa 3", "Tier 0.5, step 3", true)
I(226792, "Feralheart Cap", "t05", "conjunto T0.5, etapa 4", "Tier 0.5, step 4", true)
I(226793, "Feralheart Fists", "t05", "conjunto T0.5, etapa 2", "Tier 0.5, step 2", true)
I(226794, "Feralheart Walkers", "t05", "conjunto T0.5, etapa 3", "Tier 0.5, step 3", true)
I(226795, "Feralheart Tunic", "t05", "conjunto T0.5, etapa 4", "Tier 0.5, step 4", true)
I(226796, "Feralheart Wristguards", "t05", "conjunto T0.5, versão tanque", "Tier 0.5, tank version", true)
I(226797, "Feralheart Waistguard", "t05", "missões do T0.5, versão tanque", "Tier 0.5 questline, tank version", true)
I(226799, "Feralheart Legguards", "t05", "conjunto T0.5, versão tanque", "Tier 0.5, tank version", true)
I(226802, "Feralheart Grips", "t05", "conjunto T0.5, versão tanque (1% dodge)", "Tier 0.5, tank version (1% dodge)", true)
I(226803, "Feralheart Treads", "t05", "conjunto T0.5, versão tanque", "Tier 0.5, tank version", true)
I(226804, "Feralheart Armor", "t05", "missões do T0.5, versão tanque", "Tier 0.5 questline, tank version", true)
I(226825, "Darkmantle Tunic", "t05", "missões do T0.5 (1.5% acerto)", "Tier 0.5 questline (1.5% hit)")
I(226826, "Darkmantle Spaulders", "t05", "missões do T0.5, missão Anthion's Parting Words (0.6% acerto)", "Tier 0.5 questline, quest Anthion's Parting Words (0.6% hit)")
I(226827, "Darkmantle Pants", "t05", "missões do T0.5 (0.5% acerto)", "Tier 0.5 questline (0.5% hit)")
I(226828, "Darkmantle Grips", "t05", "missões do T0.5", "Tier 0.5 questline")
I(226829, "Darkmantle Cap", "t05", "missões do T0.5, missão Saving the Best for Last", "Tier 0.5 questline, quest Saving the Best for Last")
I(226830, "Darkmantle Bracers", "t05", "missões do T0.5, missão An Earnest Proposition", "Tier 0.5 questline, quest An Earnest Proposition")
I(226831, "Darkmantle Footpads", "t05", "missões do T0.5, missão Anthion's Parting Words (0.7% acerto)", "Tier 0.5 questline, quest Anthion's Parting Words (0.7% hit)")
I(226832, "Darkmantle Belt", "t05", "missões do T0.5", "Tier 0.5 questline")
I(226857, "Battleboots of Heroism", "t05", "missões do T0.5, versão Armas e Fúria", "Tier 0.5 questline, Arms and Fury version")
I(226858, "Spaulders of Heroism", "t05", "missões do T0.5, versão Armas e Fúria", "Tier 0.5 questline, Arms and Fury version")
I(226859, "Legplates of Heroism", "t05", "missões do T0.5, versão Armas e Fúria", "Tier 0.5 questline, Arms and Fury version")
I(226861, "Gauntlets of Heroism", "t05", "missões do T0.5, versão Armas e Fúria", "Tier 0.5 questline, Arms and Fury version")
I(226862, "Breastplate of Heroism", "t05", "missões do T0.5, versão Armas e Fúria", "Tier 0.5 questline, Arms and Fury version")
I(226864, "Belt of Heroism", "t05", "missões do T0.5, versão Armas e Fúria", "Tier 0.5 questline, Arms and Fury version")
I(226865, "Wristguards of Heroism", "t05", "missões do T0.5, versão Proteção", "Tier 0.5 questline, Protection version")
I(226866, "Waistguard of Heroism", "t05", "missões do T0.5, versão Proteção", "Tier 0.5 questline, Protection version")
I(226867, "Pauldrons of Heroism", "t05", "missões do T0.5, versão Proteção", "Tier 0.5 questline, Protection version")
I(226868, "Legguards of Heroism", "t05", "missões do T0.5, versão Proteção", "Tier 0.5 questline, Protection version")
I(226869, "Faceguard of Heroism", "t05", "missões do T0.5, versão Proteção", "Tier 0.5 questline, Protection version")
I(226870, "Handguards of Heroism", "t05", "missões do T0.5, versão Proteção", "Tier 0.5 questline, Protection version")
I(226871, "Sabatons of Heroism", "t05", "missões do T0.5, versão Proteção", "Tier 0.5 questline, Protection version")
I(226872, "Chestguard of Heroism", "t05", "missões do T0.5, versão Proteção", "Tier 0.5 questline, Protection version")
I(226881, "Beastmaster's Treads", "t05", "conjunto T0.5, missão Anthion's Parting Words (84180 / 84188)", "Tier 0.5, quest Anthion's Parting Words (84180 / 84188)", true)
I(226882, "Beastmaster's Pants", "t05", "missões do T0.5, etapa 3", "Tier 0.5 questline, stage 3", true)
I(226883, "Beastmaster's Gauntlets", "t05", "missões do T0.5, etapa 2", "Tier 0.5 questline, stage 2", true)
I(226884, "Beastmaster's Mantle", "t05", "missões do T0.5", "Tier 0.5 questline", true)
I(226885, "Beastmaster's Bindings", "t05", "missões do T0.5", "Tier 0.5 questline", true)
I(226886, "Beastmaster's Tunic", "t05", "missões do T0.5, etapa 4", "Tier 0.5 questline, stage 4", true)
I(226887, "Beastmaster's Cap", "t05", "missões do T0.5, etapa 4 (1% acerto)", "Tier 0.5 questline, stage 4 (1% hit)", true)
I(226905, "Deathmist Belt", "t05", "missões do T0.5", "Tier 0.5 questline")
I(226907, "Deathmist Bracers", "t05", "missões do T0.5", "Tier 0.5 questline")
I(226908, "Deathmist Sandals", "t05", "missões do T0.5", "Tier 0.5 questline")
I(226909, "Deathmist Mask", "t05", "missões do T0.5", "Tier 0.5 questline")
I(226910, "Deathmist Leggings", "t05", "missões do T0.5", "Tier 0.5 questline")
I(226911, "Deathmist Wraps", "t05", "missões do T0.5", "Tier 0.5 questline")
I(226912, "Deathmist Mantle", "t05", "missões do T0.5", "Tier 0.5 questline")
I(226929, "Sorcerer's Bindings", "t05", "missões do T0.5", "Tier 0.5 questline")
I(226930, "Sorcerer's Gauntlets", "t05", "missões do T0.5", "Tier 0.5 questline")
I(226931, "Sorcerer's Sandals", "t05", "missões do T0.5", "Tier 0.5 questline")
I(226932, "Sorcerer's Robes", "t05", "missões do T0.5", "Tier 0.5 questline")
I(226933, "Sorcerer's Leggings", "t05", "missões do T0.5", "Tier 0.5 questline")
I(226934, "Sorcerer's Belt", "t05", "missões do T0.5", "Tier 0.5 questline")
I(226935, "Sorcerer's Crown", "t05", "missões do T0.5", "Tier 0.5 questline")
I(226936, "Sorcerer's Mantle", "t05", "missões do T0.5", "Tier 0.5 questline")
I(226945, "Virtuous Robe", "t05", "conjunto T0.5", "Tier 0.5 set")
I(226946, "Virtuous Skirt", "t05", "conjunto T0.5", "Tier 0.5 set")
I(226947, "Virtuous Crown", "t05", "missões do T0.5 (versão cura)", "Tier 0.5 questline (healer version)")
I(226949, "Virtuous Bracers", "t05", "conjunto T0.5", "Tier 0.5 set")
I(226950, "Virtuous Mitts", "t05", "conjunto T0.5", "Tier 0.5 set")
I(226951, "Virtuous Mantle", "t05", "conjunto T0.5", "Tier 0.5 set", true)
I(226952, "Virtuous Sandals", "t05", "conjunto T0.5", "Tier 0.5 set")
I(226953, "Virtuous Wraps", "t05", "conjunto T0.5", "Tier 0.5 set")
I(226954, "Virtuous Cord", "t05", "conjunto T0.5", "Tier 0.5 set")
I(226955, "Virtuous Epaulets", "t05", "conjunto T0.5, versão Sombra", "Tier 0.5, Shadow version")
I(226956, "Virtuous Leggings", "t05", "conjunto T0.5", "Tier 0.5 set")
I(226958, "Virtuous Hands", "t05", "conjunto T0.5", "Tier 0.5 set")
I(226959, "Virtuous Slippers", "t05", "conjunto T0.5, versão Sombra", "Tier 0.5, Shadow version")
I(226969, "Soulforge Spaulders", "t05", "missão missões do T0.5 (versão Retribuição)", "Quest Tier 0.5 questline (Retribution version)", true)
I(226970, "Soulforge Bracers", "t05", "missão missões do T0.5 (versão Retribuição)", "Quest Tier 0.5 questline (Retribution version)", true)
I(226971, "Soulforge Belt", "t05", "missão missões do T0.5 (versão Retribuição)", "Quest Tier 0.5 questline (Retribution version)", true)
I(226972, "Soulforge Legplates", "t05", "missão missões do T0.5", "Quest Tier 0.5 questline", true)
I(226973, "Soulforge Breastplate", "t05", "missão missões do T0.5 (versão Retribuição)", "Quest Tier 0.5 questline (Retribution version)", true)
I(226974, "Soulforge Warboots", "t05", "missão missões do T0.5 (versão Retribuição)", "Quest Tier 0.5 questline (Retribution version)", true)
I(226975, "Soulforge Gauntlets", "t05", "missão missões do T0.5", "Quest Tier 0.5 questline", true)
I(226976, "Soulforge Greathelm", "t05", "missão missões do T0.5 (versão Retribuição)", "Quest Tier 0.5 questline (Retribution version)", true)
I(226977, "Soulforge Bindings", "t05", "missão missões do T0.5 (versão Sagrado)", "Quest Tier 0.5 questline (Holy version)", true)
I(226978, "Soulforge Cord", "t05", "missão missões do T0.5 (versão Sagrado)", "Quest Tier 0.5 questline (Holy version)", true)
I(226979, "Soulforge Epaulets", "t05", "missão missões do T0.5 (versão Sagrado)", "Quest Tier 0.5 questline (Holy version)", true)
I(226980, "Soulforge Leggings", "t05", "missão missões do T0.5 (versão Sagrado)", "Quest Tier 0.5 questline (Holy version)", true)
I(226981, "Soulforge Crown", "t05", "missão missões do T0.5 (versão Sagrado)", "Quest Tier 0.5 questline (Holy version)", true)
I(226983, "Soulforge Treads", "t05", "missão missões do T0.5 (versão Sagrado)", "Quest Tier 0.5 questline (Holy version)", true)
I(226984, "Soulforge Embrace", "t05", "missão missões do T0.5 (versão Sagrado)", "Quest Tier 0.5 questline (Holy version)", true)
I(226985, "Soulforge Wristguards", "t05", "missão missões do T0.5 (versão Proteção)", "Quest Tier 0.5 questline (Protection version)", true)
I(226986, "Soulforge Waistguard", "t05", "missão missões do T0.5 (versão Proteção)", "Quest Tier 0.5 questline (Protection version)", true)
I(226987, "Soulforge Pauldrons", "t05", "missão missões do T0.5 (versão Proteção)", "Quest Tier 0.5 questline (Protection version)", true)
I(226988, "Soulforge Legguards", "t05", "missão missões do T0.5 (versão Proteção)", "Quest Tier 0.5 questline (Protection version)", true)
I(226989, "Soulforge Faceguard", "t05", "missão missões do T0.5 (versão Proteção)", "Quest Tier 0.5 questline (Protection version)", true)
I(226990, "Soulforge Handguards", "t05", "missão missões do T0.5 (versão Proteção)", "Quest Tier 0.5 questline (Protection version)", true)
I(226991, "Soulforge Sabatons", "t05", "missão missões do T0.5 (versão Proteção)", "Quest Tier 0.5 questline (Protection version)", true)
I(226992, "Soulforge Chestguards", "t05", "missão missões do T0.5 (versão Proteção)", "Quest Tier 0.5 questline (Protection version)", true)
I(227001, "Bindings of The Five Thunders", "t05", "missões do T0.5", "Tier 0.5 questline")
I(227002, "Coif of The Five Thunders", "t05", "missões do T0.5 (versão Elemental)", "Tier 0.5 questline (Elemental version)")
I(227003, "Pauldrons of The Five Thunders", "t05", "missões do T0.5", "Tier 0.5 questline")
I(227004, "Vest of The Five Thunders", "t05", "missões do T0.5", "Tier 0.5 questline")
I(227005, "Kilt of The Five Thunders", "t05", "missões do T0.5", "Tier 0.5 questline")
I(227006, "Gauntlets of The Five Thunders", "t05", "missões do T0.5", "Tier 0.5 questline")
I(227007, "Slippers of The Five Thunders", "t05", "missões do T0.5", "Tier 0.5 questline")
I(227008, "Cord of The Five Thunders", "t05", "missões do T0.5", "Tier 0.5 questline")
I(227009, "Bracers of The Five Thunders", "t05", "missões do T0.5", "Tier 0.5 questline")
I(227011, "Mantle of The Five Thunders", "t05", "missões do T0.5 (versão Restauração)", "Tier 0.5 questline (Restoration version)")
I(227012, "Leggings of The Five Thunders", "t05", "missões do T0.5", "Tier 0.5 questline")
I(227013, "Crown of The Five Thunders", "t05", "missões do T0.5 (versão Restauração)", "Tier 0.5 questline (Restoration version)")
I(227014, "Grasp of The Five Thunders", "t05", "missões do T0.5", "Tier 0.5 questline")
I(227015, "Greaves of The Five Thunders", "t05", "missões do T0.5", "Tier 0.5 questline")
I(227016, "Tunic of The Five Thunders", "t05", "missões do T0.5", "Tier 0.5 questline")
I(227017, "Bands of The Five Thunders", "t05", "missões do T0.5", "Tier 0.5 questline")
I(227018, "Girdle of The Five Thunders", "t05", "missões do T0.5 (versão Aperfeiçoamento)", "Tier 0.5 questline (Enhancement version)")
I(227019, "Spaulders of The Five Thunders", "t05", "missões do T0.5", "Tier 0.5 questline")
I(227021, "Face of The Five Thunders", "t05", "missões do T0.5 (versão Aperfeiçoamento)", "Tier 0.5 questline (Enhancement version)")
I(227022, "Fists of The Five Thunders", "t05", "missões do T0.5", "Tier 0.5 questline")
I(227024, "Chain of The Five Thunders", "t05", "missões do T0.5", "Tier 0.5 questline")
I(228165, "Dragonslayer's Javelin", "raid", "Onyxia, Covil da Onyxia", "Onyxia, Onyxia's Lair")
I(228166, "Key to the Kingdom", "raid", "Onyxia, Covil da Onyxia", "Onyxia, Onyxia's Lair")
I(228176, "Totem of Thunder", "craft", "Encantamento 300 (formula 249532), 240 Merchant's Favor de Alynsia ou Beneris, binds when picked up", "Enchanting 300 (formula 249532), 240 Merchant's Favor from Alynsia or Beneris, binds when picked up")
I(235044, "Goo-Covered Demonic Gauntlet", "drop", "origem não confirmada", "origin not confirmed", true)
I(250573, "Warder's Waistguard", "rep", "Ferraria, plano for 90 Merchant's Favor (Honrado)", "Blacksmithing, plans for 90 Merchant's Favor (Honored)", true)
I(250582, "Sentinel's Wristguards", "craft", "Ferraria, plano for 90 Merchant's Favor", "Blacksmithing, plans for 90 Merchant's Favor", true)
I(250598, "Champion's Legplates", "craft", "Ferraria (plano: origem não confirmada)", "Blacksmithing (plans: origin not confirmed)", true)
I(250599, "Stalwart Helm", "craft", "Ferraria", "Blacksmithing", true)
I(250600, "Martyr's Legplates", "craft", "Ferraria (plano de Gordok Brute, Gládio Cruel)", "Blacksmithing (plans from Gordok Brute, Dire Maul)", true)
I(250601, "Breastplate of Salvation", "craft", "Ferraria (plano de Legashi Summoner, Blackmaw Hold)", "Blacksmithing (plans from Legashi Summoner, Blackmaw Hold)", true)
I(252483, "Dawn Armor", "craft", "Couraria (molde 252892, Gordok Ogre-Mages outside Gládio Cruel) (1% acerto)", "Leatherworking (pattern 252892, Gordok Ogre-Mages outside Dire Maul) (1% hit)")
I(252484, "Timbermaw Tunic", "craft", "Couraria", "Leatherworking")
I(252486, "Ironfeather Leggings", "craft", "Couraria", "Leatherworking")
I(252561, "Living Crown", "craft", "Couraria (Warpwood Treant molde, Gládio Cruel)", "Leatherworking (Warpwood Treant pattern, Dire Maul)")
I(252605, "Black Dragonscale Helm", "craft", "Couraria", "Leatherworking")
I(254067, "Netherpearl Cuffs", "craft", "Alfaiataria; origem não confirmada", "Tailoring; origin not confirmed")
I(260216, "Ouroboros Ring", "quest", "missão Blackmaw Reclamation, Blackmaw Hold", "Quest Blackmaw Reclamation, Blackmaw Hold", true)
I(260219, "Engraved Band", "quest", "missão Blackmaw Reclamation (92065), Blackmaw Hold", "Quest Blackmaw Reclamation (92065), Blackmaw Hold")
I(270124, "Warpwood Bracers", "quest", "missão Lethtendris's Web, Gládio Cruel", "Quest Lethtendris's Web, Dire Maul", true)
I(272095, "Raider Gauntlets", "rep", "Creeg Bothunk, Darkspear Raiders, Exaltado", "Creeg Bothunk, Darkspear Raiders, Exalted")
I(272097, "Raider Handwraps", "rep", "Reputation: Darkspear Raiders (Exaltado)", "Reputation: Darkspear Raiders (Exalted)", true)
I(272099, "Raider Gloves", "rep", "Exaltado, Darkspear Raiders", "Exalted, Darkspear Raiders", true)
I(272105, "Darkspear Pauldrons", "rep", "Exaltado, Darkspear Raiders", "Exalted, Darkspear Raiders", true)
I(272106, "Darkspear Epaulets", "rep", "Creeg Bothunk, Darkspear Raiders Exaltado", "Creeg Bothunk, Darkspear Raiders Exalted")
I(272107, "Darkspear Mantle", "rep", "Reputation: Darkspear Raiders (Exaltado)", "Reputation: Darkspear Raiders (Exalted)", true)
I(272108, "Darkspear Spaulders", "rep", "Creeg Bothunk, Darkspear Raiders, Exaltado", "Creeg Bothunk, Darkspear Raiders, Exalted")
I(272393, "Magician's Cord", "vendor", "Pix Xizzix, 100 Tarnished Undermine Real", "Pix Xizzix, 100 Tarnished Undermine Real")
I(272394, "Penitent's Cinch", "vendor", "Pix Xizzix, 100 Tarnished Undermine Real", "Pix Xizzix, 100 Tarnished Undermine Real")
I(272395, "Assassin's Waistguard", "vendor", "Pix Xizzix, 100 Tarnished Undermine Real (2% acerto)", "Pix Xizzix, 100 Tarnished Undermine Real (2% hit)")
I(272396, "Shifter's Belt", "vendor", "Pix Xizzix, 100 Tarnished Undermine Real", "Pix Xizzix, 100 Tarnished Undermine Real", true)
I(272398, "Caretaker's Cord", "vendor", "Pix Xizzix, 100 Tarnished Undermine Real", "Pix Xizzix, 100 Tarnished Undermine Real", true)
I(272403, "Valiant's Waistguard", "vendor", "Pix Xizzix, 100 Tarnished Undermine Real", "Pix Xizzix, 100 Tarnished Undermine Real")
I(272406, "Channeler's Ring", "vendor", "Pix Xizzix, 75 Tarnished Undermine Real", "Pix Xizzix, 75 Tarnished Undermine Real")
I(272407, "Blessed Band of Light", "vendor", "Pix Xizzix, 75 Tarnished Undermine Real", "Pix Xizzix, 75 Tarnished Undermine Real")
I(272408, "Cutthroat's Signet", "vendor", "Pix Xizzix, 75 Tarnished Undermine Real (1% acerto)", "Pix Xizzix, 75 Tarnished Undermine Real (1% hit)")
I(272409, "Ring of Awareness", "vendor", "Pix Xizzix, 75 Tarnished Undermine Real", "Pix Xizzix, 75 Tarnished Undermine Real")
I(272411, "Arcanoweave Cloak", "vendor", "Pix Xizzix, 75 Tarnished Undermine Real", "Pix Xizzix, 75 Tarnished Undermine Real")
I(272413, "Drape of Recovery", "vendor", "Pix Xizzix, 75 Tarnished Undermine Real", "Pix Xizzix, 75 Tarnished Undermine Real")
I(272414, "Howler's Furs", "vendor", "Pix Xizzix, 75 Tarnished Undermine Real", "Pix Xizzix, 75 Tarnished Undermine Real")
I(272415, "Stalwart Cloak", "vendor", "Pix Xizzix, 75 Tarnished Undermine Real", "Pix Xizzix, 75 Tarnished Undermine Real")
I(272427, "Howling Idol", "vendor", "Pix Xizzix, 50 Tarnished Undermine Real", "Pix Xizzix, 50 Tarnished Undermine Real", true)
I(272429, "Idol of Synthesis", "vendor", "Pix Xizzix, 50 Tarnished Undermine Real", "Pix Xizzix, 50 Tarnished Undermine Real", true)
I(272430, "Swarming Idol", "vendor", "Pix Xizzix, 50 Tarnished Undermine Real", "Pix Xizzix, 50 Tarnished Undermine Real")
I(272433, "Burning Totem", "vendor", "Pix Xizzix, 50 Tarnished Undermine Real", "Pix Xizzix, 50 Tarnished Undermine Real")
I(272435, "Libram of Law", "vendor", "Vendedor: Pix Xizzix, 50 Tarnished Undermine Real", "Vendor: Pix Xizzix, 50 Tarnished Undermine Real", true)
I(272436, "Libram of Economy", "vendor", "Vendedor: Pix Xizzix, 50 Tarnished Undermine Real, pré-raide", "Vendor: Pix Xizzix, 50 Tarnished Undermine Real, pre-raid", true)
I(272437, "Adaptive Combat Assistant", "vendor", "Pix Xizzix, 125 Tarnished Undermine Real", "Pix Xizzix, 125 Tarnished Undermine Real")
I(272438, "Weakness Analyzer", "vendor", "Pix Xizzix, 125 Tarnished Undermine Real", "Pix Xizzix, 125 Tarnished Undermine Real")
I(272439, "Serenity Field", "vendor", "Pix Xizzix, 125 Tarnished Undermine Real", "Pix Xizzix, 125 Tarnished Undermine Real")
I(272440, "Defender's Grip Stabilizer", "vendor", "Pix Xizzix, 125 Tarnished Undermine Real", "Pix Xizzix, 125 Tarnished Undermine Real")
I(272958, "Darkspear Shoulderguards", "rep", "Reputation: Darkspear Raiders (Exaltado)", "Reputation: Darkspear Raiders (Exalted)", true)
I(273898, "Grovekeeper Spaulders", "craft", "Couraria, vinculado ao equipar, Druida apenas", "Leatherworking, binds when equipped, Druid only", true)
I(273899, "Grovekeeper Treads", "craft", "Couraria, vinculado ao equipar, Druida apenas", "Leatherworking, binds when equipped, Druid only", true)
I(273911, "Justice Greaves", "craft", "Ferraria", "Blacksmithing", true)
I(273924, "Leggings of Conviction", "craft", "Alfaiataria conjunto de profissão", "Tailoring crafted tier")
I(273927, "Boots of Conviction", "craft", "Alfaiataria conjunto de profissão; a segunda peça de profissão pede Rousing Seed Pod 274379", "Tailoring crafted tier; second crafted piece needs Rousing Seed Pod 274379")
I(273928, "Grimstitch Pants", "craft", "Couraria, molde de Aisarra Nightmeadow (Mount Hyjal), vinculado ao equipar (1.5% acerto)", "Leatherworking, pattern from Aisarra Nightmeadow (Mount Hyjal), binds when equipped (1.5% hit)")
I(273929, "Grimstitch Gloves", "craft", "Couraria, molde de Aisarra Nightmeadow (Mount Hyjal), vinculado ao equipar", "Leatherworking, pattern from Aisarra Nightmeadow (Mount Hyjal), binds when equipped")
I(273947, "Greaves of Glory", "craft", "Ferraria com Malleable Essence of Nature (274030), vinculado ao equipar", "Blacksmithing with Malleable Essence of Nature (274030), binds when equipped")
I(273951, "Sabatons of Glory", "craft", "Ferraria, vinculado ao equipar", "Blacksmithing, binds when equipped")
I(274419, "Bear Poking Stick", "rep", "Dala Fairmaw (256629), Mount Hyjal, Reverenciado com Barkskin Burrow", "Dala Fairmaw (256629), Mount Hyjal, Revered with Barkskin Burrow", true)
I(275736, "Horn of Ve'han", "raid", "missão Work Well Done, Mount Hyjal", "Quest Work Well Done, Mount Hyjal")
I(275740, "Ring of Nature's Cycles", "quest", "missão Work Well Done, Mount Hyjal", "Quest Work Well Done, Mount Hyjal", true)
I(275983, "Warden's Signet of Resolve", "rep", "The Watchers, Exaltado", "The Watchers, Exalted")
I(275984, "Warden's Signet of Vigilance", "rep", "The Watchers, Exaltado", "The Watchers, Exalted")
I(276404, "Masterwork Crimson Hammer", "drop", "origem desconhecida", "origin unknown", true)
I(276786, "Quel'Shalla, the Perfect Darkness", "raid", "Sonya Darkhallow, The Barrow Deeps", "Sonya Darkhallow, The Barrow Deeps")
I(278205, "Longwatch Handguards", "raid", "Bandalar, Hyjal Summit", "Bandalar, Hyjal Summit", true)
I(278207, "Ironoak Breastplate", "raid", "Bandalar, Hyjal Summit", "Bandalar, Hyjal Summit")
I(278208, "Seed of Eternity", "raid", "Bandalar, Hyjal Summit", "Bandalar, Hyjal Summit")
I(278210, "Moonwake Bands", "raid", "Bandalar, Hyjal Summit", "Bandalar, Hyjal Summit")
I(278211, "Grovewalker Treads", "raid", "Bandalar, Hyjal Summit", "Bandalar, Hyjal Summit")
I(278214, "Rootbreaker Boots", "raid", "Bandalar, Hyjal Summit", "Bandalar, Hyjal Summit")
I(278215, "Drape of the Black Thorn", "raid", "Bandalar, Hyjal Summit", "Bandalar, Hyjal Summit")
I(278216, "Bulwark of Lost Seasons", "raid", "Ancient of Decay, Hyjal Summit", "Ancient of Decay, Hyjal Summit")
I(278217, "Wyr'raendor, the Rotcleaver", "raid", "Ancient of Decay, Hyjal Summit", "Ancient of Decay, Hyjal Summit")
I(278218, "Rumination", "raid", "Time-Lost Battalion, Hyjal Summit", "Time-Lost Battalion, Hyjal Summit")
I(278224, "Yjn'raathma, Sword of the Still Wind", "raid", "Tracker Stillwind, Hyjal Summit", "Tracker Stillwind, Hyjal Summit")
I(278226, "Wand of Forgotten Wails", "raid", "Old Gloomlurker, Hyjal Summit", "Old Gloomlurker, Hyjal Summit")
I(278229, "Soulrip Staff", "raid", "Kathris the Haunted, Hyjal Summit", "Kathris the Haunted, Hyjal Summit")
I(278236, "Robe of Withered Boughs", "raid", "Ancient of Decay, Hyjal Summit", "Ancient of Decay, Hyjal Summit")
I(278237, "Mask of Festering Madness", "raid", "Ancient of Decay, Hyjal Summit", "Ancient of Decay, Hyjal Summit")
I(278239, "Grips of Fading Life", "raid", "Ancient of Decay, Hyjal Summit", "Ancient of Decay, Hyjal Summit")
I(278240, "Rootbound Girdle", "raid", "Ancient of Decay, Hyjal Summit", "Ancient of Decay, Hyjal Summit", true)
I(278248, "Leggings of Forgotten Duty", "raid", "Ancient of Decay, Hyjal Summit", "Ancient of Decay, Hyjal Summit", true)
I(278258, "Greathelm of the Colossus", "raid", "Time-Lost Battalion, Hyjal Summit", "Time-Lost Battalion, Hyjal Summit")
I(278259, "Phantom Commander Cloak", "raid", "Time-Lost Battalion, Hyjal Summit", "Time-Lost Battalion, Hyjal Summit")
I(278260, "Wraithfang Knives", "raid", "Time-Lost Battalion, Hyjal Summit", "Time-Lost Battalion, Hyjal Summit")
I(278263, "Spritewing Mantle", "raid", "Time-Lost Battalion, Hyjal Summit", "Time-Lost Battalion, Hyjal Summit")
I(278267, "Legguards of the Last Stand", "raid", "Time-Lost Battalion, Hyjal Summit", "Time-Lost Battalion, Hyjal Summit", true)
I(278269, "Basaltus' Seal", "raid", "Time-Lost Battalion, Hyjal Summit", "Time-Lost Battalion, Hyjal Summit")
I(278270, "Decayer's Drape", "raid", "Ancient of Decay, Hyjal Summit", "Ancient of Decay, Hyjal Summit")
I(278271, "Seed of Unreason", "raid", "Ancient of Decay, Hyjal Summit", "Ancient of Decay, Hyjal Summit")
I(278272, "Belt of Restorative Gales", "raid", "Sylvestris Dusksong, Hyjal Summit", "Sylvestris Dusksong, Hyjal Summit")
I(278277, "Huntmaster's Gauntlets", "raid", "Sylvestris Dusksong, Hyjal Summit", "Sylvestris Dusksong, Hyjal Summit", true)
I(278280, "Tempestwing Circlet", "raid", "Sylvestris Dusksong, Hyjal Summit", "Sylvestris Dusksong, Hyjal Summit")
I(278294, "Dusksong Dungarees", "raid", "Sylvestris Dusksong, Hyjal Summit", "Sylvestris Dusksong, Hyjal Summit")
I(278297, "Thundercrest Pauldrons", "raid", "Sylvestris Dusksong, Hyjal Summit", "Sylvestris Dusksong, Hyjal Summit")
I(278300, "Astral Bindings", "raid", "Anara Chillwind, Hyjal Summit", "Anara Chillwind, Hyjal Summit", true)
I(278303, "Shattering Star Girdle", "raid", "Anara Chillwind, Hyjal Summit", "Anara Chillwind, Hyjal Summit")
I(278304, "Prism of Duality", "raid", "Anara Chillwind, Hyjal Summit (1.2% acerto)", "Anara Chillwind, Hyjal Summit (1.2% hit)")
I(278305, "Wand of Pale Light", "raid", "Anara Chillwind, Hyjal Summit", "Anara Chillwind, Hyjal Summit")
I(278308, "Moonsplitter Cord", "raid", "Anara Chillwind, Hyjal Summit", "Anara Chillwind, Hyjal Summit")
I(278311, "Ring of Last Light", "raid", "Anara Chillwind, Hyjal Summit", "Anara Chillwind, Hyjal Summit")
I(278314, "Chain of the Dark Elder", "raid", "Elder Minderel, Hyjal Summit", "Elder Minderel, Hyjal Summit", true)
I(278315, "Helm of the Unbreakable", "raid", "Elder Minderel, Hyjal Summit", "Elder Minderel, Hyjal Summit")
I(278317, "Shroud of Vitality", "raid", "Elder Minderel, Hyjal", "Elder Minderel, Hyjal", true)
I(278319, "Leggings of the White Summit", "raid", "Elder Minderel, Hyjal Summit", "Elder Minderel, Hyjal Summit")
I(278322, "Bearclaw Bracers", "raid", "Elder Minderel, Hyjal Summit", "Elder Minderel, Hyjal Summit")
I(278323, "Great Bear's Mark", "raid", "Elder Minderel, Hyjal Summit", "Elder Minderel, Hyjal Summit")
I(278389, "Wildweave Pants", "raid", "Tracker Stillwind, Hyjal Summit", "Tracker Stillwind, Hyjal Summit")
I(278394, "Drake Root Pauldrons", "raid", "Nythus the Dreambound, Hyjal Summit", "Nythus the Dreambound, Hyjal Summit")
I(278395, "Band of the Bound Wyrm", "raid", "Nythus the Dreambound, Hyjal Summit", "Nythus the Dreambound, Hyjal Summit")
I(278405, "Despair's End", "raid", "Nythus the Dreambound, Hyjal Summit", "Nythus the Dreambound, Hyjal Summit")
I(278412, "Cloak of the Unerring", "raid", "Tracker Stillwind, Hyjal Summit", "Tracker Stillwind, Hyjal Summit")
I(278414, "Miststalker Leggings", "raid", "Old Gloomlurker, Hyjal Summit", "Old Gloomlurker, Hyjal Summit")
I(278416, "Belt of Faded Steps", "raid", "Old Gloomlurker, Hyjal Summit", "Old Gloomlurker, Hyjal Summit")
I(278418, "Suffocating Gauntlets", "raid", "Old Gloomlurker, Hyjal Summit", "Old Gloomlurker, Hyjal Summit")
I(278419, "Old Gloomlurker Eye", "raid", "Old Gloomlurker, Hyjal Summit", "Old Gloomlurker, Hyjal Summit", true)
I(278420, "Robe of Unseen Whispers", "raid", "Old Gloomlurker, Hyjal", "Old Gloomlurker, Hyjal")
I(278422, "Gloomhide Chestguard", "raid", "Old Gloomlurker, Hyjal Summit (fallback Robe of Unseen Whispers 278420)", "Old Gloomlurker, Hyjal Summit (fallback Robe of Unseen Whispers 278420)")
I(278424, "Girdle of the Drowned", "raid", "Old Gloomlurker, Hyjal Summit", "Old Gloomlurker, Hyjal Summit", true)
I(278426, "Gloomrunner's Ring", "raid", "Old Gloomlurker, Hyjal Summit (1.5% acerto)", "Old Gloomlurker, Hyjal Summit (1.5% hit)")
I(278428, "Cincture of Possession", "raid", "Gharalis the Abyssal, Hyjal Summit", "Gharalis the Abyssal, Hyjal Summit")
I(278429, "Dreambound Husk", "raid", "Nythus the Dreambound, Hyjal Summit", "Nythus the Dreambound, Hyjal Summit", true)
I(278433, "Loop of Lingering Echoes", "raid", "Gharalis the Abyssal, Hyjal Summit", "Gharalis the Abyssal, Hyjal Summit")
I(278434, "Specterskin Bracers", "raid", "Gharalis the Abyssal, Hyjal", "Gharalis the Abyssal, Hyjal")
I(278435, "Bands of the Abyss", "raid", "Gharalis the Abyssal, Hyjal Summit", "Gharalis the Abyssal, Hyjal Summit")
I(278436, "Leggings of Borrowed Flesh", "raid", "Gharalis the Abyssal, Hyjal Summit", "Gharalis the Abyssal, Hyjal Summit", true)
I(278439, "Monolith Sabatons", "raid", "Gharalis the Abyssal, Hyjal Summit", "Gharalis the Abyssal, Hyjal Summit", true)
I(278441, "Dreamless Sky Epaulets", "raid", "Nythus the Dreambound, Hyjal Summit", "Nythus the Dreambound, Hyjal Summit")
I(278442, "Sunken Spaulders", "raid", "Gharalis the Abyssal, Hyjal", "Gharalis the Abyssal, Hyjal", true)
I(278445, "Vambraces of Bound Spirit", "raid", "Kathris the Haunted, Hyjal Summit", "Kathris the Haunted, Hyjal Summit")
I(278446, "Cloak of the Verdant Conclave", "raid", "Council of Thorns, Hyjal Summit", "Council of Thorns, Hyjal Summit")
I(278452, "Warplate of Burden", "raid", "Nythus the Dreambound, Hyjal Summit", "Nythus the Dreambound, Hyjal Summit")
I(278453, "Whisperchain Amulet", "raid", "Kathris the Haunted, Hyjal Summit", "Kathris the Haunted, Hyjal Summit", true)
I(278459, "Direclaw Greaves", "raid", "Council of Thorns, Hyjal Summit", "Council of Thorns, Hyjal Summit")
I(278461, "Secare'alas, Edge of Shattering Skies", "raid", "Nythus the Dreambound, Hyjal Summit", "Nythus the Dreambound, Hyjal Summit")
I(278464, "Gloves of Bitter Service", "raid", "Nythus the Dreambound, Hyjal Summit", "Nythus the Dreambound, Hyjal Summit")
I(278473, "Sky-Shorn Bracers", "raid", "Nythus the Dreambound, Hyjal Summit", "Nythus the Dreambound, Hyjal Summit", true)
I(278475, "Gorget of Remorse", "raid", "Nythus the Dreambound, Hyjal Summit", "Nythus the Dreambound, Hyjal Summit")
I(278478, "Temerabor, Greatsword of Reckoning", "raid", "The Wild King, Hyjal Summit", "The Wild King, Hyjal Summit")
I(278486, "Mortal King Legguards", "raid", "The Wild King, Hyjal Summit", "The Wild King, Hyjal Summit")
I(278488, "Thaloruun, Crown of the Wild King", "raid", "The Wild King, Hyjal Summit", "The Wild King, Hyjal Summit")
I(278495, "King's Covenant", "raid", "The Wild King, Hyjal Summit", "The Wild King, Hyjal Summit")
I(278499, "Kindred Bands", "raid", "Sylvestris Dusksong, Hyjal Summit", "Sylvestris Dusksong, Hyjal Summit")
I(278508, "Last Seer's Handwraps", "raid", "Old Gloomlurker, Hyjal Summit", "Old Gloomlurker, Hyjal Summit")
I(278509, "Vest of the Lightless Sky", "raid", "Bandalar, Hyjal Summit", "Bandalar, Hyjal Summit")
I(278513, "Belt of Fallen Kingdoms", "raid", "Bandalar, Hyjal Summit", "Bandalar, Hyjal Summit")
I(278519, "Votive Ring", "raid", "Bandalar, Hyjal Summit", "Bandalar, Hyjal Summit")
I(278520, "Moonscribe Trousers", "raid", "Time-Lost Battalion, Hyjal Summit", "Time-Lost Battalion, Hyjal Summit")
I(278537, "Great-Horn Gauntlets", "raid", "Sylvestris Dusksong, Hyjal Summit", "Sylvestris Dusksong, Hyjal Summit")
I(278539, "Astral Veil", "raid", "Time-Lost Battalion, Hyjal Summit", "Time-Lost Battalion, Hyjal Summit")
I(278541, "Vest of Unshackled Beasts", "raid", "Elder Minderel, Hyjal Summit", "Elder Minderel, Hyjal Summit")
I(278542, "Dreamsap Wristguards", "raid", "Elder Minderel, Hyjal Summit", "Elder Minderel, Hyjal Summit", true)
I(278546, "Shockseed Amulet", "raid", "Sylvestris Dusksong, Hyjal Summit", "Sylvestris Dusksong, Hyjal Summit")
I(278549, "Bracers of Royal Authority", "raid", "Onyxia, Covil da Onyxia", "Onyxia, Onyxia's Lair")
I(278550, "Regent's Veil", "raid", "Onyxia, Covil da Onyxia", "Onyxia, Onyxia's Lair")
I(278551, "Matron's Call", "raid", "Onyxia, Covil da Onyxia", "Onyxia, Onyxia's Lair")
I(278556, "Sayaadstep Sandals", "raid", "Ravus e Darlissa, The Barrow Deeps", "Ravus and Darlissa, The Barrow Deeps")
I(278615, "Crown of the Hollow Queen", "raid", "Chillhowl, The Barrow Deeps", "Chillhowl, The Barrow Deeps")
I(278657, "Deepwell Armguards", "raid", "Chillhowl, Barrow Deeps", "Chillhowl, Barrow Deeps", true)
I(278658, "Crystalline Rampart", "raid", "Amethrax, The Barrow Deeps", "Amethrax, The Barrow Deeps")
I(278659, "Webwoven Sash", "raid", "Khalith the Dreadspinner, The Barrow Deeps", "Khalith the Dreadspinner, The Barrow Deeps")
I(278660, "Twin Fang Mantle", "raid", "Khalith the Dreadspinner, The Barrow Deeps", "Khalith the Dreadspinner, The Barrow Deeps")
I(278661, "Hexcalibur", "raid", "Well of Sorrow, The Barrow Deeps", "Well of Sorrow, The Barrow Deeps")
I(278664, "Gallowsbough", "raid", "Khalith the Dreadspinner, Barrow Deeps (enchant 1248636)", "Khalith the Dreadspinner, Barrow Deeps (enchant 1248636)")
I(278666, "Crystalstring Hornbow", "raid", "Chillhowl, The Barrow Deeps (1% acerto)", "Chillhowl, The Barrow Deeps (1% hit)")
I(278669, "Blackmaw Chopper", "raid", "Elder Tangleclaw, The Barrow Deeps (1.4% acerto)", "Elder Tangleclaw, The Barrow Deeps (1.4% hit)", true)
I(278671, "Parallax", "raid", "Del'lynar Songwood, The Barrow Deeps", "Del'lynar Songwood, The Barrow Deeps")
I(278678, "Drazhuul, Harvester of Empires", "raid", "Umbrinoth, The Barrow Deeps", "Umbrinoth, The Barrow Deeps")
I(278685, "Armplates of Dominion", "raid", "Umbrinoth, The Barrow Deeps", "Umbrinoth, The Barrow Deeps")
I(278915, "Pauldrons of Shattered Summits", "raid", "Umbrinoth, The Barrow Deeps", "Umbrinoth, The Barrow Deeps")
I(278919, "Pulsewalker Boots", "raid", "Amethrax, The Barrow Deeps", "Amethrax, The Barrow Deeps")
I(278920, "Talusguard Legplates", "raid", "Amethrax, The Barrow Deeps", "Amethrax, The Barrow Deeps")
I(278921, "Ring of Violet Diamonds", "raid", "Amethrax, The Barrow Deeps", "Amethrax, The Barrow Deeps")
I(278923, "Grips of Tortured Worlds", "raid", "Umbrinoth, The Barrow Deeps", "Umbrinoth, The Barrow Deeps")
I(278930, "Stillwater Striders", "raid", "Well of Sorrow, The Barrow Deeps", "Well of Sorrow, The Barrow Deeps")
I(278932, "Undertow Legplates", "raid", "Well of Sorrow, The Barrow Deeps", "Well of Sorrow, The Barrow Deeps")
I(278933, "Riptide Pendant", "raid", "Well of Sorrow, The Barrow Deeps", "Well of Sorrow, The Barrow Deeps")
I(278935, "Scarletfang Vest", "raid", "Khalith the Dreadspinner, The Barrow Deeps", "Khalith the Dreadspinner, The Barrow Deeps")
I(278942, "Gravesilk Mantle", "raid", "Khalith the Dreadspinner, Barrow Deeps", "Khalith the Dreadspinner, Barrow Deeps", true)
I(278945, "The Uncertain Circle", "raid", "Del'lynar Songwood, The Barrow Deeps", "Del'lynar Songwood, The Barrow Deeps")
I(278946, "Deepburn Mantle", "raid", "Umbrinoth, The Barrow Deeps", "Umbrinoth, The Barrow Deeps")
I(278947, "Hands of the Ancestors", "raid", "Elder Tangleclaw, Barrow Deeps", "Elder Tangleclaw, Barrow Deeps")
I(278948, "Destructive Bindings", "raid", "Umbrinoth, The Barrow Deeps", "Umbrinoth, The Barrow Deeps")
I(278961, "Earthshaker Sabatons", "raid", "Elder Tangleclaw, The Barrow Deeps", "Elder Tangleclaw, The Barrow Deeps")
I(278962, "Omenfur Pelt", "raid", "Elder Tangleclaw, The Barrow Deeps", "Elder Tangleclaw, The Barrow Deeps")
I(278965, "Lover's Guile", "raid", "Ravus e Darlissa, The Barrow Deeps", "Ravus and Darlissa, The Barrow Deeps")
I(278968, "Mantle of Desire", "raid", "Ravus e Darlissa, The Barrow Deeps", "Ravus and Darlissa, The Barrow Deeps")
I(278971, "Gloves of Distant Self", "raid", "Del'lynar Songwood, The Barrow Deeps", "Del'lynar Songwood, The Barrow Deeps")
I(278972, "Hood of Fractured Halls", "raid", "The Barrow Deeps", "The Barrow Deeps")
I(278975, "Inverted Stopwatch", "raid", "Del'lynar Songwood, The Barrow Deeps", "Del'lynar Songwood, The Barrow Deeps")
I(278976, "Footpads of Final Judgment", "raid", "Sonya Darkhallow, The Barrow Deeps", "Sonya Darkhallow, The Barrow Deeps")
I(278977, "Nightwarden Bindings", "raid", "Sonya Darkhallow, The Barrow Deeps", "Sonya Darkhallow, The Barrow Deeps")
I(278979, "Warden's Resolve", "raid", "Sonya Darkhallow, The Barrow Deeps", "Sonya Darkhallow, The Barrow Deeps")
I(278981, "Signet of Darkhallow", "raid", "Sonya Darkhallow, The Barrow Deeps", "Sonya Darkhallow, The Barrow Deeps")
I(278992, "Barrow Bastion", "raid", "Well of Sorrow, The Barrow Deeps", "Well of Sorrow, The Barrow Deeps")
I(279256, "Tranquil Wristguards", "craft", "Couraria", "Leatherworking")
I(279259, "Ironwood Blade", "craft", "Ferraria; plano (279308) cai de Well of Sorrow e The Barrow Deeps; binds on equip", "Blacksmithing; plans (279308) drop from Well of Sorrow and The Barrow Deeps; binds on equip")
I(279260, "Forest Defender's Axe", "craft", "Ferraria", "Blacksmithing")
I(279486, "Dynastic Breastplate", "raid", "Ancient of Decay, Hyjal Summit", "Ancient of Decay, Hyjal Summit")
I(279492, "Boots of Gentle Rain", "raid", "Gharalis the Abyssal, Hyjal Summit", "Gharalis the Abyssal, Hyjal Summit")
I(279493, "Chillhowl's Dominion", "raid", "Chillhowl, The Barrow Deeps", "Chillhowl, The Barrow Deeps")
I(279496, "Broodweaver's Sabatons", "raid", "Khalith the Dreadspinner, Barrow Deeps", "Khalith the Dreadspinner, Barrow Deeps", true)
I(279497, "Warbelt of the Wildlord", "raid", "Elder Tangleclaw, The Barrow Deeps", "Elder Tangleclaw, The Barrow Deeps")
I(279498, "Locket of Forbidden Love", "raid", "Ravus e Darlissa, The Barrow Deeps", "Ravus and Darlissa, The Barrow Deeps")
I(279499, "Paradox Band", "raid", "Del'lynar Songwood, The Barrow Deeps", "Del'lynar Songwood, The Barrow Deeps")
I(279517, "Frost Giant Belt", "raid", "monstros comuns, Hyjal Summit", "Trash mobs, Hyjal Summit")
I(279910, "Beastslayer's Trident", "quest", "missão Mapping the Way Forward (95925) ou The Dark Crystal (95926), The Shaper's Terrace (1.6% acerto)", "Quest Mapping the Way Forward (95925) or The Dark Crystal (95926), The Shaper's Terrace (1.6% hit)", true)
I(280018, "Hammer of Thundering Hooves", "drop", "Thunderhoof, The Shaper's Terrace", "Thunderhoof, The Shaper's Terrace")
I(280020, "Deep Jungle Rifle", "drop", "Thunderhoof (261812), The Shaper's Terrace (0.5% acerto)", "Thunderhoof (261812), The Shaper's Terrace (0.5% hit)")
I(280021, "Tooth of the Matriarch", "drop", "Direhorn Matriarch, The Shaper's Terrace", "Direhorn Matriarch, The Shaper's Terrace", true)
I(280057, "Robes of Dark Summons", "drop", "Impaan the Imprisoner, Blackmaw Hold", "Impaan the Imprisoner, Blackmaw Hold")
I(280207, "Amalgamation Splitter", "raid", "The Wild King, Hyjal Summit", "The Wild King, Hyjal Summit")
I(280208, "Bracers of the Unmade King", "raid", "The Wild King, Hyjal Summit", "The Wild King, Hyjal Summit")
I(280209, "Gloves of Stolen Divinity", "raid", "The Wild King, Hyjal Summit", "The Wild King, Hyjal Summit")
I(280212, "Band of Fallen Ambition", "raid", "The Wild King, Hyjal Summit", "The Wild King, Hyjal Summit")
I(280213, "Darkened Apotheosis Signet", "raid", "The Wild King, Hyjal Summit", "The Wild King, Hyjal Summit")
I(280450, "Manaflare Robes", "raid", "The Wild King, Hyjal Summit", "The Wild King, Hyjal Summit")
I(280451, "Manaflare Gloves", "raid", "Ravus e Darlissa, The Barrow Deeps", "Ravus and Darlissa, The Barrow Deeps")
I(280452, "Manaflare Boots", "raid", "Tracker Stillwind, Hyjal Summit", "Tracker Stillwind, Hyjal Summit")
I(280453, "Manaflare Pants", "raid", "Sonya Darkhallow, The Barrow Deeps", "Sonya Darkhallow, The Barrow Deeps")
I(280454, "Manaflare Mantle", "raid", "Kathris the Haunted, Hyjal Summit", "Kathris the Haunted, Hyjal Summit")
I(280455, "Manaflare Crown", "raid", "Onyxia, Covil da Onyxia", "Onyxia, Onyxia's Lair")
I(280573, "Right Tusk of Umbrinoth", "raid", "Umbrinoth, The Barrow Deeps", "Umbrinoth, The Barrow Deeps")
I(280876, "Grimstitch Spaulders", "raid", "ficha de conjunto de Kathris the Haunted, Hyjal Summit", "Tier token from Kathris the Haunted, Hyjal Summit")
I(280877, "Grimstitch Mask", "raid", "ficha de conjunto de Onyxia, Covil da Onyxia (1.6% acerto)", "Tier token from Onyxia, Onyxia's Lair (1.6% hit)")
I(280897, "Wildstalker's Spaulders", "raid", "Kathris the Haunted token, Hyjal Summit; missão The Weight of the World (98979)", "Kathris the Haunted token, Hyjal Summit; quest The Weight of the World (98979)", true)
I(280899, "Gauntlets of Glory", "raid", "ficha de conjunto de Ravus e Darlissa, The Barrow Deeps", "Tier token from Ravus and Darlissa, The Barrow Deeps")
I(280900, "Greaves of Glory", "raid", "ficha de conjunto de Tracker Stillwind, Hyjal Summit", "Tier token from Tracker Stillwind, Hyjal Summit")
I(280901, "Legplates of Glory", "raid", "ficha de conjunto de Sonya Darkhallow, The Barrow Deeps", "Tier token from Sonya Darkhallow, The Barrow Deeps")
I(280902, "Breastplate of Glory", "raid", "ficha de conjunto de The Wild King, Hyjal Summit", "Tier token from The Wild King, Hyjal Summit")
I(280903, "Shoulders of Glory", "raid", "ficha de conjunto de Kathris the Haunted, Hyjal Summit", "Tier token from Kathris the Haunted, Hyjal Summit")
I(280904, "Helm of Glory", "raid", "ficha de conjunto de Onyxia, Covil da Onyxia", "Tier token from Onyxia, Onyxia's Lair")
I(280905, "Handguards of Glory", "raid", "ficha de conjunto de Ravus e Darlissa, The Barrow Deeps", "Tier token from Ravus and Darlissa, The Barrow Deeps")
I(280906, "Sabatons of Glory", "raid", "ficha de conjunto de Tracker Stillwind, Hyjal Summit", "Tier token from Tracker Stillwind, Hyjal Summit")
I(280908, "Chestguard of Glory", "raid", "ficha de conjunto de The Wild King, Hyjal Summit", "Tier token from The Wild King, Hyjal Summit")
I(280909, "Pauldrons of Glory", "raid", "ficha de conjunto de Kathris the Haunted, Hyjal Summit", "Tier token from Kathris the Haunted, Hyjal Summit")
I(280910, "Greathelm of Glory", "raid", "ficha de conjunto de Onyxia, Covil da Onyxia", "Tier token from Onyxia, Onyxia's Lair")
I(280917, "Pauldrons of Conviction", "raid", "ficha de conjunto Sentinel, Kathris the Haunted, Hyjal Summit", "Tier token Sentinel, Kathris the Haunted, Hyjal Summit")
I(280918, "Halo of Conviction", "raid", "ficha de conjunto Sentinel, Covil da Onyxia (Onyxia)", "Tier token Sentinel, Onyxia's Lair (Onyxia)")
I(280929, "Justice Spaulders", "raid", "ficha de conjunto de Kathris the Haunted", "Tier token from Kathris the Haunted", true)
I(280986, "Grovekeeper Headdress", "raid", "ficha de conjunto de Onyxia, Covil da Onyxia", "Tier token from Onyxia, Onyxia's Lair", true)
I(280987, "Grovekeeper Spaulders", "raid", "ficha de conjunto de Kathris the Haunted, Hyjal Summit", "Tier token from Kathris the Haunted, Hyjal Summit", true)
I(281636, "Museum Keeper's Chain", "quest", "missão Greater Friend of the Library", "Quest Greater Friend of the Library", true)
I(284079, "High Clerist's Seal", "drop", "Scarlet High Clerist, Terras Pestilentas Ocidentais", "Scarlet High Clerist, Western Plaguelands", true)

D.BIS = {
	aff = {
		realistic = { 226909, 22403, 226912, 272411, 280057, 226907, 226911, 226905, 226910, 11822, 22339, 18314, 13968, 18467, 18372, 18316, 13396 },
		prebis = { 22267, 18691, 19050, 272411, 14153, 254067, 18407, 18405, 22342, 11822, 12545, 22433, 272438, 18467, 22383, 18316, 13396 },
	},
	demo = {
		realistic = { 22267, 22403, 226912, 272411, 280057, 226907, 226911, 226905, 226910, 226908, 22339, 18314, 13968, 18467, 18372, 11904, 13938 },
		prebis = { 22267, 22403, 19050, 272411, 14153, 18497, 226911, 18405, 13170, 11822, 22339, 272406, 272438, 13968, 22383, 11904, 13938 },
	},
	destro = {
		realistic = { 22267, 22403, 226912, 272411, 280057, 226907, 226911, 226905, 13170, 11822, 18314, 22433, 272438, 18467, 18396, 18316, 13938 },
		prebis = { 22267, 22403, 19050, 272411, 14153, 18497, 226911, 18405, 13170, 11822, 272406, 22339, 272438, 18467, 22383, 18316, 13938 },
	},
	ele = {
		realistic = { 227008, 227005, 12545, 228176 },
		prebis = { 227002, 22403, 227003, 272411, 227004, 227001, 227006, 18405, 252486, 227007, 272406, 22339, 18471, 272438, 13964, 22336, 272433 },
	},
	enh = {
		realistic = { 227021, 227019, 227024, 227017, 227022, 12963, 13967, 17713, 18314, 280018 },
		prebis = { 252605, 15411, 272106, 272414, 252484, 279256, 14615, 227018, 22673, 14616, 19325, 272406, 22321, 13965, 279260, 22395 },
	},
	restosha = {
		realistic = { 227013, 13141, 272413, 18527, 18327, 13178, 13360, 15805, 23200 },
		prebis = { 252561, 18723, 227011, 227016, 227009, 227014, 14553, 227012, 227015, 16058, 22334, 11832, 272439, 18717, 23200 },
		raid = { 252561, 18723, 278263, 18510, 278422, 13969, 278947, 278272, 278414, 279492, 280213, 278519, 11832, 272439, 278664, 23200 },
	},
	balance = {
		realistic = { 226773, 22403, 226778, 18350, 226776, 226775, 226777, 11662, 13170, 226774, 22339, 12545, 13968, 13213, 13964, 18316, 272430 },
		prebis = { 226773, 22403, 226778, 272411, 226776, 226775, 226777, 18405, 252486, 226774, 22339, 272406, 13968, 272438, 13964, 18316, 272430 },
	},
	cat = {
		realistic = { 15411, 12927, 13340, 226795, 270124, 226793, 226789, 226791, 226794, 272408, 22255, 22321, 13965, 18420, 22397 },
		prebis = { 226792, 15411, 272105, 13340, 252484, 270124, 272099, 272396, 15065, 12553, 272408, 22255, 22321, 13965, 18420, 272427 },
	},
	bear = {
		realistic = { 275736, 272415, 226804, 226796, 226802, 226797, 226799, 226803, 260216, 15855, 272437, 22321, 18531, 23198 },
		prebis = { 275736, 272415, 226804, 226796, 235044, 226797, 226799, 226803, 260216, 15855, 272437, 22321, 18531, 23198 },
		raid = { 280986, 275736, 280987, 18495, 278429, 278300, 278464, 226797, 278248, 273899, 275984, 272409, 278208, 272440, 18531, 23198 },
		def = { 18495, 226804, 226796, 226802, 226797, 226799, 226803, 272409, 22331, 272440, 14557, 18531, 23198, 13091, 273898 },
	},
	restodru = {
		realistic = { 226786, 10829, 226785, 18350, 13346, 226782, 226784, 226780, 16694, 226781, 275740, 284079, 18371, 272439, 13360, 15805, 272429 },
		prebis = { 252561, 10829, 226785, 18350, 12462, 226782, 226784, 272398, 16694, 226781, 275740, 284079, 18371, 272439, 13360, 15805, 272429 },
		raid = { 252561, 18723, 278442, 278317, 278420, 278434, 278947, 278272, 278414, 13954, 278519, 280213, 18371, 272439, 278664, 272429 },
	},
	holypal = {
		realistic = { 226981, 13141, 226979, 272413, 226984, 226977, 18527, 18327, 226980, 226983, 16058, 13178, 18371, 272439, 276404 },
		prebis = { 252561, 13141, 272958, 18510, 250601, 226977, 272097, 226978, 250600, 226983, 16058, 22334, 18371, 272439, 22315, 15805, 272436 },
		raid = { 252561, 278453, 278942, 18510, 278422, 278657, 278947, 278272, 250600, 279496, 280213, 278519, 18371, 272439, 278551, 278405, 272436 },
	},
	protpal = {
		realistic = { 226989, 275736, 226987, 18495, 226992, 226985, 226990, 226986, 226988, 226991, 272409, 18315, 272437, 22321, 18048, 12602 },
		prebis = { 226989, 281636, 272107, 18495, 226992, 226985, 226990, 250573, 226988, 226991, 272409, 17045, 272437, 22321, 22383, 22336, 272435 },
		raid = { 278315, 275736, 278297, 18495, 278207, 278445, 278418, 278240, 278267, 278439, 275984, 272409, 278208, 272440, 22383, 278992, 272435 },
	},
	ret = {
		realistic = { 226976, 15411, 226969, 272411, 226973, 226970, 226975, 226971, 226972, 226974, 17713, 18314, 22321, 272437, 280018, 22401 },
		prebis = { 226976, 15411, 226969, 272411, 226973, 226970, 12632, 226971, 250598, 226974, 272406, 22433, 22321, 272437, 19169, 272435 },
		raid = { 250599, 278271, 280929, 17078, 278314, 278542, 278277, 278424, 250598, 273911, 278921, 278433, 22321, 278419, 19169, 272435 },
	},
	shockadin = {
		realistic = { 226976, 22403, 226969, 272411, 226973, 226970, 226975, 226971, 226972, 226974, 18314, 22433, 22321, 13213, 22333, 22401 },
		prebis = { 250599, 22403, 226969, 272411, 226973, 226970, 12632, 18405, 250598, 226974, 272406, 22433, 22321, 13213, 22333, 272435 },
	},
	arcane = {
		realistic = { 226935, 22403, 226936, 272411, 226932, 226929, 226930, 226934, 226933, 226931, 22339, 12545, 13968, 18468, 22335, 13938, 272393 },
		prebis = { 226935, 22403, 226936, 272411, 14152, 226929, 226930, 18405, 226933, 226931, 272406, 12545, 13968, 272438, 22383, 18316, 13938 },
		raid = { 280455, 278615, 278280, 278495, 278546, 280454, 278441, 278946, 278270, 278539, 280450, 278541, 278236, 280208, 278210, 278971, 278923, 280451, 18405, 278428, 278659, 280453, 278520, 278389, 280452, 278556, 278976, 272406, 278981, 278395, 279499, 18468, 278304, 278975, 228166, 278229, 278671, 278226 },
	},
	fire = {
		realistic = { 22267, 22403, 226936, 272411, 280057, 226929, 226930, 226934, 226933, 226931, 12545, 22339, 13968, 13213, 13964, 18316, 13938 },
		prebis = { 226935, 22403, 226936, 272411, 14152, 226929, 226930, 18405, 226933, 226931, 272406, 22339, 272438, 13968, 22383, 18316, 13938 },
	},
	frost = {
		realistic = { 22267, 22403, 226936, 272411, 280057, 226929, 226930, 226934, 226933, 226931, 22339, 12545, 13968, 12930, 13964, 11904, 19108 },
		prebis = { 226935, 22403, 226936, 272411, 14152, 226929, 226930, 18405, 226933, 226931, 272406, 22339, 272438, 13968, 22383, 11904, 19108 },
	},
	bm = {
		realistic = { 226887, 15411, 12927, 13340, 226886, 13211, 226883, 22232, 226882, 226881, 272408, 18500, 22321, 13965, 279910, 280020 },
		prebis = { 252605, 15411, 272106, 272414, 252483, 13211, 15063, 22232, 15062, 226881, 272408, 18500, 22321, 13965, 274419, 12653 },
		raid = { 252605, 278271, 280897, 18204, 252483, 13211, 278205, 278308, 278436, 278919, 278433, 278426, 13965, 278304, 278669, 278666 },
	},
	mm = {
		realistic = { 226887, 22340, 226884, 13340, 226886, 226885, 13963, 22232, 226882, 226881, 272408, 18500, 22321, 13965, 279910, 280020 },
		prebis = { 252605, 15411, 272106, 272414, 252483, 18375, 15063, 22232, 15062, 13967, 272408, 18500, 22321, 13965, 280021, 12783, 18680 },
		raid = { 252605, 278271, 280897, 18204, 252483, 13211, 278205, 278308, 278436, 278919, 278433, 278426, 13965, 278304, 278669, 278666 },
	},
	sv = {
		realistic = { 226887, 15411, 12927, 13340, 226886, 18375, 226883, 22207, 226882, 13967, 272408, 18500, 22321, 13965, 12940, 12939, 280020 },
		prebis = { 252605, 15411, 272106, 272414, 252483, 18375, 13255, 22207, 17754, 13967, 272408, 18500, 22321, 13965, 12940, 18392, 12653 },
		raid = { 252605, 278271, 280897, 18204, 252483, 278473, 278205, 278308, 278436, 278919, 278433, 278426, 22321, 13965, 17068, 278461, 278666 },
	},
	arms = {
		realistic = { 20521, 15411, 226858, 272414, 226862, 12936, 226861, 226864, 226859, 226857, 17713, 18500, 22321, 13965, 280018, 18323 },
		prebis = { 12640, 15411, 272106, 272414, 252484, 12936, 272095, 272403, 22385, 226857, 260219, 13098, 22321, 13965, 19169, 18323 },
		raid = { 12640, 278271, 280903, 278412, 252484, 12936, 278239, 278308, 22385, 273947, 278433, 19325, 22321, 13965, 19169, 278666, 278488, 278972, 280904, 18205, 278475, 278933, 279498, 278297, 278394, 278915, 278452, 278509, 279486, 278965, 279497, 279517, 278486, 278932, 278459, 278919, 278930, 278499, 278549, 278685, 278948, 278977, 278464, 278537, 280209, 278311, 278426, 280212, 18204, 278215, 278962, 278217, 278478, 278661, 278678, 280900 },
	},
	fury = {
		realistic = { 20521, 15411, 226858, 272414, 226862, 12936, 226861, 226864, 226859, 226857, 17713, 18500, 22321, 13965, 12940, 12939, 18323 },
		prebis = { 12640, 15411, 272106, 13340, 252484, 12936, 272095, 20204, 22385, 226857, 272408, 260219, 22321, 13965, 11684, 10847, 18323 },
		raid = { 12640, 278271, 280903, 278412, 252484, 12936, 278239, 278308, 22385, 273947, 278433, 19325, 22321, 13965, 17068, 279259, 228165, 278237, 278258, 278488, 278972, 280904, 278475, 278933, 279498, 278297, 278660, 278915, 278968, 278452, 278509, 278935, 279486, 278303, 278416, 278965, 279517, 280901, 278294, 278319, 278486, 278932, 278211, 278459, 278919, 278930, 278685, 278948, 278977, 278537, 280209, 278311, 278426, 278945, 280212, 276786, 278218, 278224, 278666, 18204, 278215, 278962, 280900 },
		alt = { 12640, 15411, 10263, 272414, 252484, 12936, 15063, 272403, 15062, 226857, 19325, 13098, 22321, 13965, 647, 19107 },
	},
	protwar = {
		realistic = { 226869, 275736, 226867, 18495, 226872, 226865, 226870, 226866, 226868, 226871, 18315, 22331, 272437, 18466, 17705, 12602, 16996 },
		prebis = { 226869, 275736, 272108, 272415, 226872, 226865, 272095, 226866, 226868, 226871, 272409, 22331, 272437, 18466, 12590, 12602, 16996 },
		raid = { 280910, 275736, 280909, 18204, 278207, 278445, 278418, 278513, 22328, 273951, 275984, 278426, 278208, 272440, 279259, 278992, 278260, 278315, 280904, 278323, 278475, 279498, 278297, 278915, 278979, 279486, 280902, 280908, 278303, 279517, 280901, 278486, 278920, 280900, 278214, 278961, 278322, 278549, 280899, 280905, 278537, 279493, 278269, 278311, 280212, 280573, 278224, 280207, 278216, 278658, 278666, 278412, 278446, 278550, 278962, 280906 },
		def = { 226869, 275736, 226867, 18495, 226872, 250582, 226870, 226866, 22328, 226871, 272409, 22331, 272440, 14557, 12590, 12602, 16996 },
	},
	disc = {
		realistic = { 226947, 18723, 22234, 272413, 226945, 226949, 226950, 18327, 226946, 226952, 16058, 13178, 18371, 272439, 13360, 15805, 22254 },
		prebis = { 226947, 18723, 14139, 18510, 226945, 226949, 226950, 272394, 226946, 226952, 22334, 272407, 18371, 272439, 13360, 15805, 22254 },
		raid = { 280918, 18723, 280917, 18510, 278420, 278434, 278508, 278272, 273924, 273927, 278519, 280213, 18371, 272439, 278551, 278405, 278305 },
	},
	holypri = {
		realistic = { 226947, 18723, 226951, 272413, 226945, 226949, 226950, 18327, 226946, 226952, 16058, 13178, 18371, 272439, 13360, 15805, 22254 },
		prebis = { 226947, 18723, 14139, 18510, 226945, 226949, 226950, 272394, 226946, 226952, 22334, 272407, 18371, 272439, 13360, 15805, 22254 },
		raid = { 280918, 18723, 280917, 18510, 278420, 278434, 278508, 278272, 273924, 273927, 278519, 275983, 18371, 272439, 278551, 278405, 278305 },
	},
	shadow = {
		realistic = { 22267, 22403, 226955, 272411, 280057, 226953, 226958, 226954, 226956, 226959, 12543, 22433, 272438, 13968, 18372, 18316, 13396 },
		prebis = { 22267, 22403, 226955, 272411, 280057, 254067, 14146, 18405, 22342, 226959, 22339, 272406, 272438, 13968, 18372, 18316, 13396 },
	},
	assa = {
		realistic = { 226829, 15411, 226826, 13340, 226825, 226830, 226828, 226832, 226827, 226831, 272408, 13098, 22321, 13965, 13984, 18392, 18323 },
		prebis = { 226829, 15411, 226826, 13340, 15056, 226830, 21278, 272395, 15057, 226831, 272408, 13098, 22321, 13965, 12590, 18392, 19107 },
		raid = { 280877, 278271, 280876, 278259, 252483, 278435, 273929, 278308, 273928, 278930, 278433, 278921, 22321, 13965, 12590, 278461, 278666 },
	},
	combat = {
		realistic = { 226829, 15411, 226826, 13340, 226825, 226830, 226828, 226832, 226827, 226831, 272408, 13098, 22321, 13965, 12940, 12939, 18323 },
		prebis = { 226829, 15411, 15058, 13340, 226825, 226830, 21278, 272395, 15057, 226831, 272408, 13098, 22321, 13965, 10847, 18392, 19107 },
		raid = { 280877, 278271, 280876, 278259, 252483, 278435, 273929, 278308, 273928, 278930, 278433, 278921, 22321, 13965, 17075, 18392, 19107 },
	},
	sub = {
		realistic = { 226829, 15411, 226826, 13340, 226825, 226830, 226828, 226832, 226827, 226831, 272408, 13098, 22321, 13965, 18758, 18392, 18323 },
		prebis = { 226829, 15411, 15058, 13340, 226825, 226830, 21278, 272395, 15057, 226831, 272408, 13098, 22321, 13965, 12590, 18392, 19107 },
		raid = { 280877, 278271, 280876, 278259, 252483, 278435, 273929, 278308, 273928, 278930, 278433, 278921, 22321, 13965, 12590, 18392, 19107 },
	},
}
