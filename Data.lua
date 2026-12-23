-- Well Geared: what the guide knows, only about WoW: Forever (patch 1.60.x), checked on 2026-12-12.
-- Items and where to get them are in Items.lua.
-- Every text the player reads is a pair P("Português", "English") (Locale.lua): write both, always.
-- Names of NPCs, factions and places new in Forever stay in English in both languages.
-- What is the addon's own estimate says so: the stat weights below.
local _, ns = ...
local D = {}
ns.Data = D
local P = ns.P

D.CHECKED = P("12/12/2026", "Dec 12, 2026")

----------------------------------------------------------------------------------------------------
-- places (Portuguese: the ptBR client's names; new Forever places in English in both)

D.Z = {
	brd = P("Abismo Rocha Negra", "Blackrock Depths"),
	lbrs = P("Pico da Rocha Negra Inferior", "Lower Blackrock Spire"),
	ubrs = P("Pico da Rocha Negra Superior", "Upper Blackrock Spire"),
	scholo = P("Scolomântia", "Scholomance"),
	strat = "Stratholme",
	dm = P("Gládio Cruel", "Dire Maul"),
	mara = "Maraudon",
	st = P("Templo de Atal'Hakkar", "Sunken Temple"),
	ony = P("Covil da Onyxia", "Onyxia's Lair"),
	hyjal = "Hyjal Summit",
	barrow = "The Barrow Deeps",
	mthyjal = "Mount Hyjal",
	blackmaw = "Blackmaw Hold",
	shaper = "The Shaper's Terrace",
	wpl = P("Terras Pestilentas Ocidentais", "Western Plaguelands"),
	epl = P("Terras Pestilentas Orientais", "Eastern Plaguelands"),
	bb = P("Angra do Butim", "Booty Bay"),
	winter = P("Hibérnia", "Winterspring"),
	bs = P("Estepes Ardentes", "Burning Steppes"),
	ungoro = P("Cratera Un'Goro", "Un'Goro Crater"),
	av = P("Vale Alterac", "Alterac Valley"),
	ab = P("Bacia Arathi", "Arathi Basin"),
	wsg = P("Ravina Brado Guerreiro", "Warsong Gulch"),
	ratchet = P("Vila Catraca (Sertões)", "Ratchet (The Barrens)"),
	gadget = P("Geringontzan (Tanaris)", "Gadgetzan (Tanaris)"),
	everlook = P("Visteterna (Hibérnia)", "Everlook (Winterspring)"),
	powderfuse = "Powderfuse (Riverglades)",
	sfk = P("Bastilha da Presa Negra", "Shadowfang Keep"),
	dmines = P("Minas Mortas", "Deadmines"),
	wc = P("Caverna Ululante", "Wailing Caverns"),
	bfd = P("Profundezas Negras", "Blackfathom Deeps"),
	ruins = "Ruins of Lordaeron",
	dalaran = "City of Dalaran",
	kroldok = "Krol'dok Stronghold",
	alcaz = "Alcaz Island Prison",
}
local Z = D.Z

D.STANDING = {
	friendly = P("Amistoso", "Friendly"), honored = P("Honrado", "Honored"),
	revered = P("Reverenciado", "Revered"), exalted = P("Exaltado", "Exalted"),
}
D.PROF = {
	BS = P("Ferraria", "Blacksmithing"), LW = P("Couraria", "Leatherworking"), TS = P("Alfaiataria", "Tailoring"),
	ENCH = P("Encantamento", "Enchanting"), ENG = P("Engenharia", "Engineering"), ALC = P("Alquimia", "Alchemy"),
}

-- rank of each kind of source; the Equipamentos tab groups by it (dungeons first, then 1-2, 4, 5)
D.EASE = { vendor = 1, rep = 2, quest = 2, craft = 2, t05 = 3, drop = 3, pvp = 3, world = 4, raid = 5 }
D.KIND_NAME = {
	vendor = P("Vendedor", "Vendor"), rep = P("Reputação", "Reputation"), quest = P("Missão", "Quest"),
	craft = P("Profissão", "Profession"), t05 = P("Missão T0.5", "T0.5 quest"), drop = P("Masmorra", "Dungeon"),
	pvp = P("JxJ", "PvP"), world = P("Leilão / mundo", "Auction / world"), raid = P("Raide", "Raid"),
}

----------------------------------------------------------------------------------------------------
-- source helpers: each returns { kind, text = P(pt, en) }. Used by Items.lua.
-- A zone argument is a key of D.Z or a plain string.

local function Place(z)
	if z == nil then return nil end
	return Z[z] or z
end
local function PT(v) return ns.IsPair(v) and v[1] or v end
local function EN(v) return ns.IsPair(v) and v[2] or v end
local function Join(...)
	local pt, en = {}, {}
	for i = 1, select("#", ...) do
		local v = select(i, ...)
		if v ~= nil then pt[#pt + 1] = PT(v) en[#en + 1] = EN(v) end
	end
	return P(table.concat(pt, ", "), table.concat(en, ", "))
end

local S = {}
D.SRC = S
function S.Drop(boss, zone) return { kind = "drop", text = Join(boss, Place(zone)) } end
function S.Raid(boss, zone) return { kind = "raid", text = Join(boss, Place(zone or "hyjal")) } end
function S.Token(boss, zone)
	return { kind = "raid", text = Join(P("ficha de conjunto de " .. boss, "tier token from " .. boss), Place(zone or "hyjal")) }
end
function S.Quest(name, zone)
	return { kind = "quest", text = Join(P("missão " .. PT(name), "quest " .. EN(name)), Place(zone)) }
end
function S.T05() return { kind = "t05", text = P("missões do conjunto T0.5 (Tier 0.5)", "Tier 0.5 set questline") } end
-- faction names stay in English; the standing is translated
function S.Rep(faction, standing, npc, zone)
	local st = D.STANDING[standing]
	return { kind = "rep", text = Join(P(faction .. " " .. PT(st), faction .. " " .. EN(st)), npc, Place(zone)) }
end
function S.Vendor(npc, zone, cost) return { kind = "vendor", text = Join(npc, Place(zone), cost) } end
function S.Pix(n)
	return { kind = "vendor", text = Join("Pix Xizzix", Z.bb, n .. " Tarnished Undermine Real") }
end
function S.Craft(prof, note) return { kind = "craft", text = Join(D.PROF[prof], note) } end
function S.PvP(zone, standing)
	return { kind = "pvp", text = Join(Place(zone), standing and D.STANDING[standing] or nil) }
end
function S.World() return { kind = "world", text = P("drop do mundo (vinculado ao equipar): leilão", "world drop (binds when equipped): auction house") } end

----------------------------------------------------------------------------------------------------
-- stats. Keys used everywhere:
--   str agi sta int spi ap rap   sp (spell damage, also heals) heal (healing only)
--   shadow fire frost arcane nature holy (one school's damage)   hit crit haste exp (percent)
--   def (Defense points) dodge parry block (percent) blockv mp5 pen (spell piercing) armor
--   mdps (melee weapon damage per second, off hand counts half) rdps (ranged weapon)
-- D.STAT_NAME: short names for the stat changes shown next to an item
D.STAT_NAME = {
	str = P("Força", "Strength"), agi = P("Agilidade", "Agility"), sta = P("Vigor", "Stamina"),
	int = P("Intelecto", "Intellect"), spi = P("Espírito", "Spirit"), ap = P("poder de ataque", "attack power"),
	rap = P("poder de ataque à distância", "ranged attack power"), sp = P("dano mágico", "spell damage"),
	heal = P("cura", "healing"), shadow = P("dano de Sombra", "Shadow damage"), fire = P("dano de Fogo", "Fire damage"),
	frost = P("dano de Gelo", "Frost damage"), arcane = P("dano Arcano", "Arcane damage"),
	nature = P("dano de Natureza", "Nature damage"), holy = P("dano Sagrado", "Holy damage"),
	hit = P("acerto", "hit"), crit = P("crítico", "crit"), haste = P("aceleração", "haste"), exp = P("perícia", "expertise"),
	def = P("Defesa", "Defense"), dodge = P("esquiva", "dodge"), parry = P("aparo", "parry"), block = P("bloqueio", "block"),
	blockv = P("valor de bloqueio", "block value"), mp5 = P("mana a cada 5 s", "mana per 5 s"),
	pen = P("penetração mágica", "spell piercing"), armor = P("armadura", "armor"),
	mdps = P("DPS da arma", "weapon DPS"), rdps = P("DPS à distância", "ranged DPS"),
}
D.PERCENT = { hit = true, crit = true, haste = true, exp = true, dodge = true, parry = true, block = true }

----------------------------------------------------------------------------------------------------
-- specs per class. tree = talent tab (1, 2, 3) that picks this spec automatically (the one with the most
-- points); a spec without tree is only chosen by hand.
-- caps: gear needed for raid bosses, only at level 60: before that no stat has a goal (asked in game), and the
-- weights are D.LEVEL_W's.
-- minArmor: the lightest armor offered (3 = mail; plate too from level 40): no cloth or leather for these specs, but
-- the ones on the spec's own lists. dualWield: fights with two weapons, no two-handers offered (asked in game),
-- unless the character wears one.
-- w = stat weights per point: the ADDON'S ESTIMATE from the spec's stat priority (an order, not numbers). Above the cap a stat is worth w * after.

local function Spec(t) return t end

D.SPECS = {
	WARRIOR = {
		Spec{ key = "arms", tree = 1, minArmor = 3, role = "dps", name = P("Armas", "Arms"), melee = true, spell = false,
			caps = { hit = { cap = 8, base = 8, after = 0.1 } },
			w = { str = 1, agi = 0.6, ap = 0.5, crit = 15, hit = 17, haste = 10, exp = 9, sta = 0.05, mdps = 6 } },
		Spec{ key = "fury", tree = 2, minArmor = 3, dualWield = true, role = "dps", name = P("Fúria", "Fury"), melee = true,
			caps = { hit = { cap = 8, base = 8, after = 0.25 } },
			w = { str = 1, agi = 0.6, ap = 0.5, crit = 15, hit = 17, haste = 10, exp = 9, sta = 0.05, mdps = 5 } },
		Spec{ key = "protwar", tree = 3, minArmor = 3, role = "tank", name = P("Proteção", "Protection"), melee = true,
			caps = { hit = { cap = 8, base = 8, after = 0.2 }, def = { cap = 120, after = 0.3 } },
			w = { def = 1.5, sta = 1, dodge = 12, parry = 10, block = 5, blockv = 0.3, armor = 0.02, str = 0.5, agi = 0.5, hit = 6, exp = 5, ap = 0.2, mdps = 1 } },
	},
	PALADIN = {
		Spec{ key = "holypal", tree = 1, role = "heal", name = P("Sagrado", "Holy"), healer = true,
			w = { heal = 1, int = 0.6, crit = 8, mp5 = 1.2, spi = 0.2, sta = 0.05 } },
		Spec{ key = "protpal", tree = 2, minArmor = 3, role = "tank", name = P("Proteção", "Protection"), melee = true,
			caps = { hit = { cap = 8, base = 8, after = 0.2 }, def = { cap = 120, after = 0.3 } },
			w = { def = 1.5, sta = 1, sp = 0.6, holy = 0.6, hit = 8, exp = 6, dodge = 10, block = 5, blockv = 0.3, armor = 0.02, str = 0.4, int = 0.2, mdps = 1 } },
		Spec{ key = "ret", tree = 3, minArmor = 3, role = "dps", name = P("Retribuição", "Retribution"), melee = true,
			caps = { hit = { cap = 8, base = 8, after = 0.1 } },
			w = { str = 1, sp = 0.5, holy = 0.5, int = 0.4, hit = 16, exp = 10, crit = 12, agi = 0.6, ap = 0.5, haste = 10, mdps = 6 } },
		Spec{ key = "shockadin", role = "dps", name = "Shockadin", melee = true,
			caps = { hit = { cap = 8, base = 8, after = 0.1 } },
			w = { sp = 1, holy = 1, str = 0.6, int = 0.6, hit = 10, crit = 10, ap = 0.3, mdps = 3 } },
	},
	HUNTER = {
		Spec{ key = "bm", tree = 1, role = "dps", name = P("Domínio das Feras", "Beast Mastery"), ranged = true,
			caps = { hit = { cap = 8, base = 8, after = 0.1 } },
			w = { agi = 1, ap = 0.5, rap = 0.5, hit = 16, crit = 14, int = 0.3, haste = 10, sta = 0.05, rdps = 5 } },
		Spec{ key = "mm", tree = 2, role = "dps", name = P("Precisão", "Marksmanship"), ranged = true,
			caps = { hit = { cap = 8, base = 8, after = 0.1 } },
			w = { agi = 1, ap = 0.5, rap = 0.5, hit = 16, crit = 14, int = 0.5, haste = 10, sta = 0.05, rdps = 6 } },
		Spec{ key = "sv", tree = 3, role = "dps", name = P("Sobrevivência", "Survival"), ranged = true, melee = true,
			caps = { hit = { cap = 5, base = 8, after = 0.1 } },
			w = { agi = 1, ap = 0.5, rap = 0.4, hit = 16, crit = 12, int = 0.5, haste = 10, sta = 0.05, rdps = 4, mdps = 2 } },
	},
	ROGUE = {
		Spec{ key = "assa", tree = 1, role = "dps", name = P("Assassinato", "Assassination"), melee = true,
			caps = { hit = { cap = 5, base = 8, after = 0.4 } },
			w = { agi = 1, str = 0.5, ap = 0.5, hit = 16, exp = 10, crit = 12, haste = 9, sta = 0.05, mdps = 5 } },
		Spec{ key = "combat", tree = 2, role = "dps", name = P("Combate", "Combat"), melee = true,
			caps = { hit = { cap = 5, base = 8, after = 0.3 } },
			w = { agi = 1, str = 0.5, ap = 0.5, hit = 16, exp = 11, crit = 12, haste = 10, sta = 0.05, mdps = 6 } },
		Spec{ key = "sub", tree = 3, role = "dps", name = P("Subterfúgio", "Subtlety"), melee = true,
			caps = { hit = { cap = 5, base = 8, after = 0.3 } },
			w = { agi = 1, str = 0.5, ap = 0.55, hit = 16, exp = 10, crit = 12, haste = 9, sta = 0.05, mdps = 5 } },
	},
	PRIEST = {
		Spec{ key = "disc", tree = 1, role = "heal", name = P("Disciplina", "Discipline"), healer = true,
			w = { heal = 1, int = 0.6, spi = 0.4, mp5 = 0.8, crit = 6, sta = 0.05 } },
		Spec{ key = "holypri", tree = 2, role = "heal", name = P("Sagrado", "Holy"), healer = true,
			w = { heal = 1, spi = 0.6, mp5 = 0.8, int = 0.4, crit = 5, sta = 0.05 } },
		Spec{ key = "shadow", tree = 3, role = "dps", name = P("Sombra", "Shadow"), spell = true,
			caps = { hit = { cap = 12, base = 17, after = 0.05 } },
			w = { sp = 1, shadow = 1, hit = 12, crit = 5, int = 0.25, spi = 0.2, haste = 6, pen = 0.4, sta = 0.05 } },
	},
	SHAMAN = {
		Spec{ key = "ele", tree = 1, role = "dps", name = P("Elemental", "Elemental"), spell = true,
			caps = { hit = { cap = 17, base = 17, after = 0.05 } },
			w = { sp = 1, nature = 0.95, hit = 12, crit = 9, int = 0.35, mp5 = 0.6, spi = 0.1, haste = 6, sta = 0.05 } },
		Spec{ key = "enh", tree = 2, role = "dps", name = P("Aperfeiçoamento", "Enhancement"), melee = true,
			caps = { hit = { cap = 8, base = 8, after = 0.1 } },
			w = { str = 1, agi = 0.7, ap = 0.5, int = 0.3, hit = 15, crit = 12, haste = 10, exp = 8, sta = 0.05, mdps = 6 } },
		Spec{ key = "restosha", tree = 3, role = "heal", name = P("Restauração", "Restoration"), healer = true,
			w = { heal = 1, crit = 6, int = 0.5, spi = 0.25, mp5 = 1, sta = 0.05 } },
	},
	MAGE = {
		Spec{ key = "arcane", tree = 1, role = "dps", name = P("Arcano", "Arcane"), spell = true,
			caps = { hit = { cap = 11, base = 17, after = 0.05 } },
			w = { sp = 1, arcane = 1, hit = 12, crit = 8, pen = 0.4, haste = 6, int = 0.5, spi = 0.1, sta = 0.05 } },
		Spec{ key = "fire", tree = 2, role = "dps", name = P("Fogo", "Fire"), spell = true,
			caps = { hit = { cap = 11, base = 17, after = 0.05 } },
			w = { sp = 1, fire = 1, hit = 12, crit = 9, haste = 6, pen = 0.4, int = 0.25, sta = 0.05 } },
		Spec{ key = "frost", tree = 3, role = "dps", name = P("Gelo", "Frost"), spell = true,
			caps = { hit = { cap = 11, base = 17, after = 0.05 } },
			w = { sp = 1, frost = 1, hit = 12, crit = 8, haste = 6, pen = 0.4, int = 0.25, sta = 0.05 } },
	},
	WARLOCK = {
		Spec{ key = "aff", tree = 1, role = "dps", name = P("Suplício", "Affliction"), spell = true,
			caps = { hit = { cap = 12, base = 17, after = 0.05 } },
			w = { sp = 1, shadow = 1, hit = 12, pen = 0.6, crit = 6, int = 0.3, haste = 5, mp5 = 0.2, spi = 0.1, sta = 0.05 } },
		Spec{ key = "demo", tree = 2, role = "dps", name = P("Demonologia", "Demonology"), spell = true,
			caps = { hit = { cap = 16, base = 17, after = 0.05 } },
			w = { sp = 1, shadow = 0.8, fire = 0.5, hit = 12, pen = 0.5, crit = 6, haste = 5, int = 0.25, sta = 0.05 } },
		Spec{ key = "destro", tree = 3, role = "dps", name = P("Destruição", "Destruction"), spell = true,
			caps = { hit = { cap = 12, base = 17, after = 0.05 } },
			w = { sp = 1, fire = 0.95, shadow = 0.6, hit = 12, pen = 0.7, haste = 7, crit = 6, int = 0.25, sta = 0.05 } },
	},
	DRUID = {
		Spec{ key = "balance", tree = 1, role = "dps", name = P("Equilíbrio", "Balance"), spell = true,
			caps = { hit = { cap = 13, base = 17, after = 0.05 } },
			w = { sp = 1, nature = 0.8, arcane = 0.3, hit = 12, crit = 9, int = 0.3, sta = 0.05 } },
		Spec{ key = "cat", tree = 2, role = "dps", name = P("Feral (gato)", "Feral (cat)"), melee = true,
			caps = { hit = { cap = 4, base = 8, after = 0.1 } },
			w = { str = 1, agi = 1, ap = 0.5, hit = 14, crit = 13, exp = 8, sta = 0.05, mdps = 3 } },
		Spec{ key = "bear", role = "tank", name = P("Feral (urso)", "Feral (bear)"), melee = true,
			caps = { hit = { cap = 4, base = 8, after = 0.2 }, def = { cap = 140, after = 0.3 } },
			w = { def = 1, sta = 1.2, armor = 0.05, agi = 0.7, dodge = 12, str = 0.4, hit = 5, exp = 5, ap = 0.2, mdps = 0.5 } },
		Spec{ key = "restodru", tree = 3, role = "heal", name = P("Restauração", "Restoration"), healer = true,
			w = { heal = 1, int = 0.5, spi = 0.6, mp5 = 0.8, crit = 4, sta = 0.05 } },
	},
}

-- the spec used before any talent point (below level 10)
D.DEFAULT_SPEC = {
	WARRIOR = "arms", PALADIN = "ret", HUNTER = "bm", ROGUE = "combat", PRIEST = "shadow",
	SHAMAN = "enh", MAGE = "frost", WARLOCK = "aff", DRUID = "cat",
}

D.ROLE_NAME = { dps = "DPS", heal = P("Cura", "Healing"), tank = P("Tanque", "Tank") }

-- the spec's stat order, shown in the window (short, in both languages)
-- before level 60 (the healers keep their weights and order: neither has hit): the levelling order, checked on
-- 2026-12-23. Hit is worth little, whatever the level: mobs of the character's level are rarely missed.
D.LEVEL_W = {
	arms = { mdps = 7, str = 1, ap = 0.5, sta = 0.4, agi = 0.35, armor = 0.005, crit = 5, haste = 4, exp = 1.5, hit = 1.5 },
	fury = { mdps = 6, str = 1, ap = 0.5, sta = 0.4, agi = 0.35, armor = 0.005, crit = 5, haste = 4, exp = 1.5, hit = 1.5 },
	protwar = { mdps = 3, str = 1, ap = 0.5, sta = 0.8, agi = 0.5, armor = 0.02, def = 0.5, dodge = 5, parry = 4, block = 2, blockv = 0.2, crit = 3, exp = 1, hit = 1 },
	protpal = { sp = 1, holy = 1, sta = 0.8, int = 0.5, str = 0.3, armor = 0.015, def = 0.5, dodge = 5, block = 2, blockv = 0.2, mdps = 1, exp = 1, hit = 1 },
	ret = { mdps = 6, str = 1, ap = 0.5, sta = 0.45, sp = 0.35, holy = 0.35, int = 0.2, agi = 0.2, armor = 0.005, crit = 5, haste = 4, exp = 1.5, hit = 1.5 },
	shockadin = { sp = 1, holy = 1, sta = 0.6, int = 0.45, str = 0.3, ap = 0.15, armor = 0.005, mdps = 2, crit = 4, hit = 1 },
	bm = { rdps = 5, agi = 1, ap = 0.5, rap = 0.5, crit = 5, int = 0.3, spi = 0.25, sta = 0.2, str = 0.1, haste = 4, hit = 1.5 },
	mm = { rdps = 6, agi = 1, ap = 0.5, rap = 0.5, crit = 5, int = 0.3, spi = 0.25, sta = 0.2, str = 0.1, haste = 4, hit = 1.5 },
	sv = { rdps = 4, mdps = 2, agi = 1, ap = 0.5, rap = 0.4, crit = 5, str = 0.4, int = 0.3, spi = 0.25, sta = 0.2, haste = 4, hit = 1.5 },
	assa = { mdps = 5, crit = 6, agi = 1, ap = 0.5, str = 0.5, sta = 0.3, haste = 4, exp = 1.5, hit = 1.5 },
	combat = { mdps = 6, crit = 6, agi = 1, ap = 0.5, str = 0.5, sta = 0.3, haste = 4, exp = 1.5, hit = 1.5 },
	sub = { mdps = 5, crit = 6, agi = 1, ap = 0.5, str = 0.5, sta = 0.3, haste = 4, exp = 1.5, hit = 1.5 },
	shadow = { sp = 1, shadow = 1, int = 0.8, sta = 0.4, spi = 0.4, mp5 = 0.6, crit = 3, haste = 3, hit = 1 },
	ele = { sp = 1, nature = 0.95, crit = 4, int = 0.5, spi = 0.35, sta = 0.3, mp5 = 0.6, haste = 3, hit = 1 },
	enh = { mdps = 6, str = 1, ap = 0.5, int = 0.5, crit = 5, sp = 0.4, agi = 0.35, sta = 0.3, haste = 4, exp = 1.5, hit = 1.5 },
	arcane = { sp = 1, arcane = 1, int = 1, spi = 0.5, mp5 = 0.8, sta = 0.3, crit = 3, haste = 3, hit = 1 },
	fire = { sp = 1, fire = 1, int = 0.6, mp5 = 0.5, sta = 0.35, spi = 0.25, crit = 4, haste = 3, hit = 1 },
	frost = { sp = 1, frost = 1, int = 0.6, mp5 = 0.5, sta = 0.35, spi = 0.25, crit = 4, haste = 3, hit = 1 },
	aff = { sp = 1, shadow = 1, int = 0.5, spi = 0.5, sta = 0.35, mp5 = 0.5, crit = 3, haste = 3, hit = 1 },
	demo = { sp = 1, shadow = 0.9, fire = 0.5, int = 0.5, spi = 0.5, sta = 0.35, mp5 = 0.5, crit = 3, haste = 3, hit = 1 },
	destro = { sp = 1, fire = 0.95, shadow = 0.8, int = 0.6, spi = 0.4, sta = 0.35, mp5 = 0.5, crit = 4, haste = 3, hit = 1 },
	balance = { sp = 1, nature = 0.8, arcane = 0.5, int = 0.6, sta = 0.35, spi = 0.35, mp5 = 0.5, crit = 4, haste = 3, hit = 1 },
	cat = { mdps = 3, str = 1, agi = 1, ap = 0.5, sta = 0.4, int = 0.2, spi = 0.2, armor = 0.005, crit = 5, exp = 1.5, hit = 1.5 },
	bear = { mdps = 0.5, str = 1, agi = 1, ap = 0.5, sta = 0.9, armor = 0.03, dodge = 5, def = 0.3, int = 0.1, spi = 0.1, crit = 3, exp = 1, hit = 1 },
}
do
	local WARRIOR = P("dano da arma > Força e poder de ataque > Vigor > Agilidade > armadura", "weapon damage > Strength and attack power > Stamina > Agility > armor")
	local HUNTER = P("Agilidade > poder de ataque > crítico > Intelecto > Espírito > Vigor", "Agility > attack power > crit > Intellect > Spirit > Stamina")
	local ROGUE = P("crítico > Agilidade > poder de ataque > Força > Vigor", "crit > Agility > attack power > Strength > Stamina")
	local MAGE = P("dano mágico > Intelecto > mana a cada 5 s > Vigor > Espírito", "spell damage > Intellect > mp5 > Stamina > Spirit")
	local WARLOCK = P("dano mágico e de Sombra > Espírito e Intelecto > Vigor", "spell and Shadow damage > Spirit and Intellect > Stamina")
	local FERAL = P("Força, Agilidade e poder de ataque > Vigor > Intelecto e Espírito > armadura", "Strength, Agility and attack power > Stamina > Intellect and Spirit > armor")
	D.LEVEL_ORDER = {
		arms = WARRIOR, fury = WARRIOR, protwar = WARRIOR, bm = HUNTER, mm = HUNTER, assa = ROGUE, combat = ROGUE, sub = ROGUE,
		fire = MAGE, frost = MAGE, aff = WARLOCK, demo = WARLOCK, cat = FERAL, bear = FERAL,
		sv = P("Agilidade > poder de ataque > crítico > Força > Intelecto > Espírito > Vigor", "Agility > attack power > crit > Strength > Intellect > Spirit > Stamina"),
		ret = P("Força e poder de ataque > Vigor > dano mágico > Intelecto > armadura", "Strength and attack power > Stamina > spell damage > Intellect > armor"),
		protpal = P("dano mágico > Vigor > Intelecto > Força > armadura", "spell damage > Stamina > Intellect > Strength > armor"),
		shockadin = P("dano mágico > Vigor > Intelecto > Força > armadura", "spell damage > Stamina > Intellect > Strength > armor"),
		shadow = P("dano mágico e de Sombra, Intelecto > Vigor e Espírito", "spell and Shadow damage, Intellect > Stamina and Spirit"),
		ele = P("dano mágico > crítico > Intelecto > Espírito > Vigor", "spell damage > crit > Intellect > Spirit > Stamina"),
		enh = P("Força > Intelecto > crítico > dano mágico > Agilidade", "Strength > Intellect > crit > spell damage > Agility"),
		arcane = P("Intelecto e dano mágico > Espírito > mana a cada 5 s > Vigor", "Intellect and spell damage > Spirit > mp5 > Stamina"),
		destro = P("dano mágico > Intelecto > Espírito > Vigor", "spell damage > Intellect > Spirit > Stamina"),
		balance = P("dano mágico > Intelecto > Vigor e Espírito", "spell damage > Intellect > Stamina and Spirit"),
	}
end

D.STAT_ORDER = {
	arms = P("Acerto até 8% > Força > crítico > Agilidade", "Hit to 8% > Strength > crit > Agility"),
	fury = P("Acerto até 8% > crítico > Força > Agilidade", "Hit to 8% > crit > Strength > Agility"),
	protwar = P("Defesa 440 > Vigor > acerto", "Defense 440 > Stamina > hit"),
	holypal = P("cura > Intelecto e crítico > mana a cada 5 s e Espírito", "healing > Intellect and crit > mp5 and Spirit"),
	protpal = P("Defesa 440 > Vigor e dano mágico > acerto 8% e perícia 6,5%", "Defense 440 > Stamina and spell power > hit 8% and expertise 6.5%"),
	ret = P("acerto 8% e perícia 6,5% > Força e dano mágico > Intelecto e crítico", "hit 8% and expertise 6.5% > Strength and spell damage > Intellect and crit"),
	shockadin = P("dano mágico, Intelecto, Força e acerto (sem ordem definida)", "spell damage, Intellect, Strength and hit (no set order)"),
	bm = P("arma à distância > acerto até 8% > Agilidade > crítico > Intelecto", "ranged weapon > hit to 8% > Agility > crit > Intellect"),
	mm = P("arma > acerto até 8% > Agilidade e crítico > Intelecto", "weapon > hit to 8% > Agility and crit > Intellect"),
	sv = P("acerto até 8% (5% do equipamento) > Agilidade > Intelecto e crítico", "hit to 8% (5% from gear) > Agility > Intellect and crit"),
	assa = P("acerto 8% (5% do equipamento) > perícia > Agilidade e crítico", "hit 8% (5% from gear) > expertise > Agility and crit"),
	combat = P("acerto 8% > perícia > Agilidade e crítico > Força > poder de ataque", "hit 8% > expertise > Agility and crit > Strength > attack power"),
	sub = P("acerto 8% > perícia > Agilidade e crítico > Força > poder de ataque", "hit 8% > expertise > Agility and crit > Strength > attack power"),
	disc = P("cura > Intelecto > Espírito e mana a cada 5 s > crítico", "healing > Intellect > Spirit and mp5 > crit"),
	holypri = P("cura > Espírito > mana a cada 5 s e Intelecto > crítico", "healing > Spirit > mp5 and Intellect > crit"),
	shadow = P("acerto até 17% (12% do equipamento) > dano de Sombra > crítico > Intelecto", "hit to 17% (12% from gear) > Shadow damage > crit > Intellect"),
	ele = P("acerto > dano mágico > crítico > mana", "hit > spell damage > crit > mana"),
	enh = P("acerto > Força e Agilidade > crítico > mana", "hit > Strength and Agility > crit > mana"),
	restosha = P("cura > crítico > Intelecto, Espírito e mana a cada 5 s", "healing > crit > Intellect, Spirit and mp5"),
	arcane = P("acerto até 17% > dano mágico > crítico > penetração > aceleração > Intelecto", "hit to 17% > spell damage > crit > piercing > haste > Intellect"),
	fire = P("acerto até 17% > dano mágico > crítico > aceleração > penetração > Intelecto", "hit to 17% > spell damage > crit > haste > piercing > Intellect"),
	frost = P("acerto até 17% > dano mágico > crítico > aceleração > penetração > Intelecto", "hit to 17% > spell damage > crit > haste > piercing > Intellect"),
	aff = P("acerto até 17% > dano de Sombra > penetração > crítico > Intelecto", "hit to 17% > Shadow damage > piercing > crit > Intellect"),
	demo = P("acerto até 17% > dano mágico > Sombra ou Fogo > penetração > crítico", "hit to 17% > spell damage > Shadow or Fire > piercing > crit"),
	destro = P("acerto até 17% > penetração > dano mágico > aceleração > Fogo > crítico", "hit to 17% > piercing > spell damage > haste > Fire > crit"),
	balance = P("acerto até 17% > dano mágico > crítico", "hit to 17% > spell damage > crit"),
	cat = P("acerto até 8% > crítico e atributos de dano", "hit to 8% > crit and damage stats"),
	bear = P("Defesa 440 > Vigor > armadura e esquiva", "Defense 440 > Stamina > armor and dodge"),
	restodru = P("cura e Intelecto > Espírito", "healing and Intellect > Spirit"),
}

----------------------------------------------------------------------------------------------------
-- what each class can wear (game rules). armor: item subclass -> level it opens at (0 = always).
-- weapons: item subclass ids (0 1h axe, 1 2h axe, 2 bow, 3 gun, 4 1h mace, 5 2h mace, 6 polearm, 7 1h sword,
-- 8 2h sword, 10 staff, 13 fist, 15 dagger, 16 thrown, 18 crossbow, 19 wand). relic = libram/idol/totem subclass.
-- Owned items are also checked with the game's own answer when the client has one.

D.PROFICIENCY = {
	WARRIOR = { armor = { [1] = 0, [2] = 0, [3] = 0, [4] = 40 }, shield = true, dualWield = true,
		weapons = { [0] = true, [1] = true, [2] = true, [3] = true, [4] = true, [5] = true, [6] = true, [7] = true, [8] = true, [10] = true, [13] = true, [15] = true, [16] = true, [18] = true } },
	PALADIN = { armor = { [1] = 0, [2] = 0, [3] = 0, [4] = 40 }, shield = true, relic = 7,
		weapons = { [0] = true, [1] = true, [4] = true, [5] = true, [6] = true, [7] = true, [8] = true } },
	HUNTER = { armor = { [1] = 0, [2] = 0, [3] = 40 }, dualWield = true,
		weapons = { [0] = true, [1] = true, [2] = true, [3] = true, [6] = true, [7] = true, [8] = true, [10] = true, [13] = true, [15] = true, [16] = true, [18] = true } },
	ROGUE = { armor = { [1] = 0, [2] = 0 }, dualWield = true,
		weapons = { [2] = true, [3] = true, [4] = true, [7] = true, [13] = true, [15] = true, [16] = true, [18] = true } },
	PRIEST = { armor = { [1] = 0 }, weapons = { [4] = true, [10] = true, [15] = true, [19] = true } },
	SHAMAN = { armor = { [1] = 0, [2] = 0, [3] = 40 }, shield = true, relic = 9,
		weapons = { [0] = true, [1] = true, [4] = true, [5] = true, [10] = true, [13] = true, [15] = true } },
	MAGE = { armor = { [1] = 0 }, weapons = { [7] = true, [10] = true, [15] = true, [19] = true } },
	WARLOCK = { armor = { [1] = 0 }, weapons = { [7] = true, [10] = true, [15] = true, [19] = true } },
	DRUID = { armor = { [1] = 0, [2] = 0 }, relic = 8, weapons = { [4] = true, [5] = true, [10] = true, [13] = true, [15] = true } },
}

----------------------------------------------------------------------------------------------------
-- enchants. Each: [id] = { spell = true (an enchanting spell) | item = true (arcanum, armor kit, scope),
--   en = "English name" (the game's own name is shown when it knows it), fx = effect, how = how to get (optional),
--   level = the character's level it needs, ilvl = the lowest item level it goes on (armor kits) }

local LYDROS = P("Lorekeeper Lydros (Gládio Cruel) troca pelo Libram + reagentes", "Lorekeeper Lydros (Dire Maul) trades it for the Libram + reagents")
local FIRESTAR = P("Mathredis Firestar (Estepes Ardentes) troca por um libram do mundo", "Mathredis Firestar (Burning Steppes) trades it for a world libram")
local KIT = P("Couraria; qualquer um aplica", "Leatherworking; anyone can apply it")
D.ENCH = {
	[20034] = { spell = true, en = "Enchant Weapon - Crusader", fx = P("chance de +100 Força por 15 s", "chance of +100 Strength for 15 s"), how = P("fórmula: Scarlet Spellbinder (Terras Pestilentas Ocidentais), Encantamento 300", "formula: Scarlet Spellbinder (Western Plaguelands), Enchanting 300") },
	[1248668] = { spell = true, en = "Enchant 2H Weapon - Strength", fx = P("+25 Força", "+25 Strength") },
	[20030] = { spell = true, en = "Enchant 2H Weapon - Superior Impact", fx = P("+9 de dano", "+9 damage") },
	[1248511] = { spell = true, en = "Enchant 2H Weapon - Lesser Strength", fx = P("+15 Força", "+15 Strength") },
	[23799] = { spell = true, en = "Enchant Weapon - Strength", fx = P("+15 Força", "+15 Strength") },
	[23800] = { spell = true, en = "Enchant Weapon - Agility", fx = P("+15 Agilidade", "+15 Agility") },
	[27837] = { spell = true, en = "Enchant 2H Weapon - Agility", fx = P("+25 Agilidade", "+25 Agility") },
	[1248510] = { spell = true, en = "Enchant 2H Weapon - Lesser Agility", fx = P("+15 Agilidade", "+15 Agility") },
	[20031] = { spell = true, en = "Enchant Weapon - Superior Striking", fx = P("+5 de dano", "+5 damage") },
	[1248805] = { spell = true, en = "Enchant Weapon - Revelation", fx = P("chance: o próximo feitiço direto com 100% a mais de crítico", "chance: next direct spell gets 100% more crit"), how = P("fórmula por 45 Merchant's Favor, sem reputação", "formula for 45 Merchant's Favor, no reputation") },
	[1248757] = { spell = true, en = "Enchant Weapon - Insight", fx = P("chance: dobra o Espírito por 10 s", "chance: doubles Spirit for 10 s") },
	[23804] = { spell = true, en = "Enchant Weapon - Mighty Intellect", fx = P("+22 Intelecto", "+22 Intellect"), how = P("fórmula: Thorium Brotherhood Reverenciado", "formula: Thorium Brotherhood Revered") },
	[23803] = { spell = true, en = "Enchant Weapon - Mighty Spirit", fx = P("+22 Espírito", "+22 Spirit"), how = P("fórmula: Thorium Brotherhood Honrado", "formula: Thorium Brotherhood Honored") },
	[1219580] = { spell = true, en = "Enchant 2H Weapon - Spellblasting", fx = P("+65 poder mágico", "+65 spell power") },
	[1248607] = { spell = true, en = "Enchant 2H Weapon - Mighty Spell Power", fx = P("+55 dano mágico", "+55 spell damage") },
	[1248636] = { spell = true, en = "Enchant 2H Weapon - Mighty Healing Power", fx = P("+100 cura", "+100 healing") },
	[20036] = { spell = true, en = "Enchant 2H Weapon - Major Intellect", fx = P("+9 Intelecto", "+9 Intellect") },
	[22749] = { spell = true, en = "Enchant Weapon - Spell Power", fx = P("+30 dano mágico", "+30 spell damage"), how = P("fórmula das raides (ainda fechadas)", "formula from raids (not open yet)") },
	[1219579] = { spell = true, en = "Enchant Off-Hand - Wisdom", fx = P("+6 Intelecto, +5 Espírito", "+6 Intellect, +5 Spirit") },
	[1219577] = { spell = true, en = "Enchant Off-Hand - Superior Intellect", fx = P("+9 Intelecto", "+9 Intellect") },
	[1219578] = { spell = true, en = "Enchant Off-Hand - Excellent Spirit", fx = P("+12 Espírito", "+12 Spirit") },
	[1249019] = { spell = true, en = "Enchant Necklace - Strength", fx = P("+5 Força", "+5 Strength") },
	[1249059] = { spell = true, en = "Enchant Necklace - Agility", fx = P("+5 Agilidade", "+5 Agility") },
	[1249057] = { spell = true, en = "Enchant Necklace - Spell Power", fx = P("+6 dano e cura mágicos", "+6 spell damage and healing") },
	[1249058] = { spell = true, en = "Enchant Necklace - Healing Power", fx = P("+11 cura, +4 dano mágico", "+11 healing, +4 spell damage") },
	[1249060] = { spell = true, en = "Enchant Necklace - Deflection", fx = P("+5 Defesa", "+5 Defense") },
	[1219587] = { spell = true, en = "Enchant Cloak - Agility", fx = P("+5 Agilidade", "+5 Agility") },
	[13882] = { spell = true, en = "Enchant Cloak - Lesser Agility", fx = P("+3 Agilidade", "+3 Agility") },
	[25084] = { spell = true, en = "Enchant Cloak - Subtlety", fx = P("2% menos ameaça", "2% less threat") },
	[20014] = { spell = true, en = "Enchant Cloak - Greater Resistance", fx = P("+5 em todas as resistências", "+5 all resistances") },
	[13794] = { spell = true, en = "Enchant Cloak - Resistance", fx = P("+3 em todas as resistências", "+3 all resistances") },
	[20025] = { spell = true, en = "Enchant Chest - Greater Stats", fx = P("+4 em todos os atributos", "+4 all stats") },
	[13941] = { spell = true, en = "Enchant Chest - Stats", fx = P("+3 em todos os atributos", "+3 all stats") },
	[20026] = { spell = true, en = "Enchant Chest - Major Stamina", fx = P("+10 Vigor", "+10 Stamina") },
	[20028] = { spell = true, en = "Enchant Chest - Major Intellect", fx = P("+10 Intelecto", "+10 Intellect") },
	[20010] = { spell = true, en = "Enchant Bracer - Superior Strength", fx = P("+9 Força", "+9 Strength") },
	[13939] = { spell = true, en = "Enchant Bracer - Greater Strength", fx = P("+7 Força", "+7 Strength") },
	[20011] = { spell = true, en = "Enchant Bracer - Superior Stamina", fx = P("+9 Vigor", "+9 Stamina") },
	[1248665] = { spell = true, en = "Enchant Bracer - Superior Deflection", fx = P("+9 Defesa", "+9 Defense") },
	[1248599] = { spell = true, en = "Enchant Bracer - Superior Agility", fx = P("+9 Agilidade", "+9 Agility") },
	[1248500] = { spell = true, en = "Enchant Bracer - Greater Agility", fx = P("+7 Agilidade", "+7 Agility") },
	[1220624] = { spell = true, en = "Enchant Bracer - Greater Spellpower", fx = P("+16 poder mágico", "+16 spell power") },
	[1248661] = { spell = true, en = "Enchant Bracer - Superior Intellect", fx = P("+9 Intelecto", "+9 Intellect") },
	[23802] = { spell = true, en = "Enchant Bracer - Healing Power", fx = P("+24 cura, +8 dano mágico", "+24 healing, +8 spell damage") },
	[1248498] = { spell = true, en = "Enchant Bracer - Lesser Healing Power", fx = P("+16 cura", "+16 healing") },
	[23801] = { spell = true, en = "Enchant Bracer - Mana Regeneration", fx = P("+4 mana a cada 5 s", "+4 mana per 5 s") },
	[1248640] = { spell = true, en = "Enchant Gloves - Superior Strength", fx = P("+15 Força", "+15 Strength") },
	[20013] = { spell = true, en = "Enchant Gloves - Greater Strength", fx = P("+10 Força", "+10 Strength") },
	[20012] = { spell = true, en = "Enchant Gloves - Greater Agility", fx = P("+10 Agilidade", "+10 Agility") },
	[13815] = { spell = true, en = "Enchant Gloves - Agility", fx = P("+7 Agilidade", "+7 Agility") },
	[13948] = { spell = true, en = "Enchant Gloves - Minor Haste", fx = P("+1% de velocidade de ataque e de lançamento", "+1% attack and casting speed") },
	[1213622] = { spell = true, en = "Enchant Gloves - Holy Power", fx = P("+20 dano Sagrado", "+20 Holy damage"), how = P("fórmula por 240 Merchant's Favor (Honrado com a facção de suprimentos)", "formula for 240 Merchant's Favor (Honored with the supply faction)") },
	[1213626] = { spell = true, en = "Enchant Gloves - Arcane Power", fx = P("+20 dano Arcano", "+20 Arcane damage"), how = P("fórmula por 240 Merchant's Favor (Honrado com a facção de suprimentos)", "formula for 240 Merchant's Favor (Honored with the supply faction)") },
	[1248645] = { spell = true, en = "Enchant Gloves - Natural Power", fx = P("+20 dano de Natureza", "+20 Nature damage") },
	[20023] = { spell = true, en = "Enchant Boots - Greater Agility", fx = P("+7 Agilidade", "+7 Agility") },
	[13935] = { spell = true, en = "Enchant Boots - Agility", fx = P("+5 Agilidade", "+5 Agility") },
	[20020] = { spell = true, en = "Enchant Boots - Greater Stamina", fx = P("+7 Vigor", "+7 Stamina") },
	[20024] = { spell = true, en = "Enchant Boots - Spirit", fx = P("+5 Espírito", "+5 Spirit") },
	[13687] = { spell = true, en = "Enchant Boots - Lesser Spirit", fx = P("+4 Espírito", "+4 Spirit") },
	[1328948] = { spell = true, en = "Enchant Boots - Speed", fx = P("+8% de velocidade de movimento", "+8% movement speed") },
	[13890] = { spell = true, en = "Enchant Boots - Minor Speed", fx = P("+4% de velocidade de movimento", "+4% movement speed") },
	[20017] = { spell = true, en = "Enchant Shield - Greater Stamina", fx = P("+9 Vigor", "+9 Stamina") },
	[18330] = { item = true, en = "Arcanum of Focus", fx = P("+8 dano e cura mágicos", "+8 spell damage and healing"), how = LYDROS },
	[18329] = { item = true, en = "Arcanum of Rapidity", fx = P("+1% de aceleração", "+1% haste"), how = LYDROS },
	[18331] = { item = true, en = "Arcanum of Protection", fx = P("+1% de esquiva", "+1% dodge"), how = LYDROS },
	[11645] = { item = true, en = "Lesser Arcanum of Voracity", fx = P("+8 Força", "+8 Strength"), how = FIRESTAR },
	[11647] = { item = true, en = "Lesser Arcanum of Voracity", fx = P("+8 Agilidade", "+8 Agility"), how = FIRESTAR },
	[11649] = { item = true, en = "Lesser Arcanum of Voracity", fx = P("+8 Espírito", "+8 Spirit"), how = FIRESTAR },
	[11642] = { item = true, en = "Lesser Arcanum of Constitution", fx = P("+100 de vida", "+100 health"), how = FIRESTAR },
	[252487] = { item = true, en = "Mystic Rugged Armor Kit", fx = P("+6 poder mágico, +40 armadura", "+6 spell power, +40 armor"), how = KIT, level = 50, ilvl = 35 },
	[252488] = { item = true, en = "Forceful Rugged Armor Kit", fx = P("+10 poder de ataque, +40 armadura", "+10 attack power, +40 armor"), how = KIT, level = 50, ilvl = 35 },
	[10548] = { item = true, en = "Sniper Scope", fx = P("+7 de dano à distância", "+7 ranged damage"), how = P("Engenharia", "Engineering") },
	[10546] = { item = true, en = "Deadly Scope", fx = P("+5 de dano à distância", "+5 ranged damage"), how = P("Engenharia", "Engineering"), level = 30 },
	-- the low-cost ones (D.ENCH_LOW)
	[13746] = { spell = true, en = "Enchant Cloak - Greater Defense", fx = P("+60 armadura", "+60 armor") },
	[13858] = { spell = true, en = "Enchant Chest - Superior Stamina", fx = P("+8 Vigor", "+8 Stamina") },
	[13640] = { spell = true, en = "Enchant Chest - Greater Stamina", fx = P("+6 Vigor", "+6 Stamina") },
	[13917] = { spell = true, en = "Enchant Chest - Superior Intellect", fx = P("+8 Intelecto", "+8 Intellect") },
	[13663] = { spell = true, en = "Enchant Chest - Greater Intellect", fx = P("+6 Intelecto", "+6 Intellect") },
	[13945] = { spell = true, en = "Enchant Bracer - Greater Stamina", fx = P("+7 Vigor", "+7 Stamina") },
	[13648] = { spell = true, en = "Enchant Bracer - Stamina", fx = P("+5 Vigor", "+5 Stamina") },
	[13661] = { spell = true, en = "Enchant Bracer - Strength", fx = P("+5 Força", "+5 Strength") },
	[13822] = { spell = true, en = "Enchant Bracer - Intellect", fx = P("+5 Intelecto", "+5 Intellect") },
	[13846] = { spell = true, en = "Enchant Bracer - Greater Spirit", fx = P("+7 Espírito", "+7 Spirit") },
	[13642] = { spell = true, en = "Enchant Bracer - Spirit", fx = P("+5 Espírito", "+5 Spirit") },
	[13887] = { spell = true, en = "Enchant Gloves - Strength", fx = P("+7 Força", "+7 Strength") },
	[13836] = { spell = true, en = "Enchant Boots - Stamina", fx = P("+5 Vigor", "+5 Stamina") },
	[13644] = { spell = true, en = "Enchant Boots - Lesser Stamina", fx = P("+4 Vigor", "+4 Stamina") },
	[13637] = { spell = true, en = "Enchant Boots - Lesser Agility", fx = P("+4 Agilidade", "+4 Agility") },
	[13817] = { spell = true, en = "Enchant Shield - Stamina", fx = P("+7 Vigor", "+7 Stamina") },
	[13631] = { spell = true, en = "Enchant Shield - Lesser Stamina", fx = P("+5 Vigor", "+5 Stamina") },
	[13943] = { spell = true, en = "Enchant Weapon - Greater Striking", fx = P("+4 de dano", "+4 damage") },
	[13693] = { spell = true, en = "Enchant Weapon - Striking", fx = P("+3 de dano", "+3 damage") },
	[13937] = { spell = true, en = "Enchant 2H Weapon - Greater Impact", fx = P("+7 de dano", "+7 damage") },
	[13695] = { spell = true, en = "Enchant 2H Weapon - Impact", fx = P("+6 de dano", "+6 damage") },
	[7793] = { spell = true, en = "Enchant 2H Weapon - Lesser Intellect", fx = P("+5 Intelecto", "+5 Intellect") },
	[252462] = { item = true, en = "Mystic Thick Armor Kit", fx = P("+5 poder mágico, +32 armadura", "+5 spell power, +32 armor"), how = KIT, level = 40, ilvl = 25 },
	[252463] = { item = true, en = "Forceful Thick Armor Kit", fx = P("+8 poder de ataque, +32 armadura", "+8 attack power, +32 armor"), how = KIT, level = 40, ilvl = 25 },
	[15564] = { item = true, en = "Rugged Armor Kit", fx = P("+5 Vigor, +40 armadura", "+5 Stamina, +40 armor"), how = KIT, level = 40, ilvl = 35 },
	[8173] = { item = true, en = "Thick Armor Kit", fx = P("+4 Vigor, +32 armadura", "+4 Stamina, +32 armor"), how = KIT, level = 30, ilvl = 25 },
	[4265] = { item = true, en = "Heavy Armor Kit", fx = P("+3 Vigor, +24 armadura", "+3 Stamina, +24 armor"), how = KIT, level = 20, ilvl = 15 },
	[2313] = { item = true, en = "Medium Armor Kit", fx = P("+2 Vigor, +16 armadura", "+2 Stamina, +16 armor"), how = KIT, level = 5 },
	[4407] = { item = true, en = "Accurate Scope", fx = P("+3 de dano à distância", "+3 ranged damage"), how = P("Engenharia", "Engineering"), level = 20 },
	[18182] = { item = true, en = "Chromatic Mantle of the Dawn", fx = P("+5 em todas as resistências", "+5 all resistances"), how = P("Argent Dawn", "Argent Dawn") },
}

-- slots of the enchant tables: equipment slot id and name key
D.ENCH_SLOT = {
	head = 1, neck = 2, shoulder = 3, back = 15, chest = 5, wrist = 9, hands = 10, legs = 7, feet = 8,
	weapon = 16, twohand = 16, offhand = 17, shield = 17, ranged = 18,
}

-- per spec: { slot, best, alt } (alt = the list's other option: often as dear as the best, so the window only uses it
-- to recognize it on the item; the low-cost suggestion is D.ENCH_LOW)
local CASTER = {
	{ "head", 18330 }, { "neck", 1249057 }, { "back", 25084, 20014 }, { "chest", 252487, 20025 },
	{ "wrist", 1220624, 1248661 }, { "hands", 252487, 13948 }, { "legs", 18330, 252487 }, { "feet", 252487, 1328948 },
	{ "weapon", 1248805, 23804 }, { "twohand", 1219580, 1248607 }, { "offhand", 1219577 },
}
local function Copy(list, changes)
	local out = {}
	for _, e in ipairs(list) do
		local c = changes and changes[e[1]]
		if c ~= false then out[#out + 1] = c or e end
	end
	if changes then
		for slot, c in pairs(changes) do
			local found = false
			for _, e in ipairs(list) do if e[1] == slot then found = true end end
			if not found and c then out[#out + 1] = c end
		end
	end
	return out
end
local HEALER = {
	{ "head", 18330, 11649 }, { "neck", 1249058, 1249057 }, { "back", 20014, 13794 }, { "chest", 20028, 20025 },
	{ "wrist", 23802, 1248498 }, { "hands", 13948, 252487 }, { "legs", 18330, 11649 }, { "feet", 20024, 13687 },
	{ "weapon", 23803, 1248757 }, { "twohand", 1248636, 20036 }, { "offhand", 1219578, 1219579 },
}
local STRENGTH = {
	{ "head", 11645, 18329 }, { "neck", 1249019 }, { "back", 1219587, 13882 }, { "chest", 20025, 252488 },
	{ "wrist", 20010, 13939 }, { "hands", 1248640, 20013 }, { "legs", 11645, 252488 }, { "feet", 20023, 1328948 },
	{ "twohand", 20034, 1248668 }, { "weapon", 20034, 23799 },
}
local AGILITY = {
	{ "head", 18329, 11647 }, { "neck", 1249059 }, { "back", 1219587, 13882 }, { "chest", 20025, 13941 },
	{ "wrist", 1248599, 1248500 }, { "hands", 20012, 13815 }, { "legs", 18329, 11647 }, { "feet", 20023, 13935 },
	{ "weapon", 20034, 20031 }, { "offhand", 23800, 20031 }, { "twohand", 27837, 1248510 }, { "ranged", 10548, 10546 },
}
local TANK = {
	{ "head", 11642, 18331 }, { "neck", 1249060, 1249019 }, { "shoulder", 18182 }, { "back", 1219587 },
	{ "chest", 20026, 20025 }, { "wrist", 20011, 1248665 }, { "hands", 1248640, 20012 }, { "legs", 11642, 18331 },
	{ "feet", 20020, 1328948 }, { "shield", 20017 }, { "weapon", 20034, 23799 },
}

D.ENCHANTS = {
	arms = Copy(STRENGTH, { twohand = { "twohand", 20034, 1248668 } }),
	-- (the second weapon isn't on the list: the main hand's, and the window says so)
	fury = Copy(STRENGTH, { offhand = { "offhand", 20034, 23799, true } }),
	protwar = TANK,
	ret = Copy(STRENGTH, { twohand = { "twohand", 20034, 1219580 }, hands = { "hands", 1248640, 1213622 }, head = { "head", 11645 }, legs = { "legs", 11645 } }),
	shockadin = Copy(STRENGTH, { twohand = { "twohand", 1219580, 20034 } }),
	protpal = { { "head", 18331 }, { "neck", 1249060 }, { "chest", 20026 }, { "wrist", 20011 }, { "feet", 20020 },
		{ "legs", 18331 }, { "shield", 20017 }, { "weapon", 22749, 20034 } },
	holypal = Copy(HEALER, { feet = { "feet", 20024 }, offhand = { "offhand", 1219579 }, head = { "head", 18330 }, legs = { "legs", 18330 }, back = false, chest = { "chest", 20028 }, wrist = { "wrist", 23802 } }),
	bm = Copy(AGILITY, { head = { "head", 11647 }, legs = { "legs", 11647 }, weapon = false, offhand = false }),
	mm = Copy(AGILITY, { head = { "head", 11647 }, legs = { "legs", 11647 }, weapon = false, offhand = false }),
	sv = Copy(AGILITY, { head = { "head", 11647 }, legs = { "legs", 11647 }, weapon = { "weapon", 23800 }, offhand = { "offhand", 23800 } }),
	assa = Copy(AGILITY, { twohand = false, ranged = false }),
	combat = Copy(AGILITY, { twohand = false, ranged = false, offhand = { "offhand", 23800, 20034 }, feet = { "feet", 20023, 13890 } }),
	sub = Copy(AGILITY, { twohand = false, ranged = false, offhand = { "offhand", 23800, 20034 }, feet = { "feet", 20023, 13890 } }),
	disc = Copy(HEALER, { head = { "head", 18330, 11645 }, chest = { "chest", 20028, 20025 }, wrist = { "wrist", 23802, 23801 }, offhand = { "offhand", 1219579 } }),
	holypri = Copy(HEALER, { chest = { "chest", 20025, 20028 }, wrist = { "wrist", 23802, 23801 } }),
	shadow = Copy(CASTER, { back = { "back", 20014, 13794 }, hands = { "hands", 252487, 13948 }, feet = { "feet", 252487, 20020 }, weapon = { "weapon", 23804, 1248805 }, head = { "head", 18330, 11649 } }),
	ele = Copy(CASTER, { head = { "head", 18330, 11649 }, hands = { "hands", 1248645, 252487 }, feet = { "feet", 252487, 20020 }, weapon = { "weapon", 1248805, 23804 }, offhand = false, twohand = { "twohand", 1219580 } }),
	enh = Copy(STRENGTH, { head = { "head", 18329, 11645 }, legs = { "legs", 18329, 252488 }, back = { "back", 1219587, 25084 }, hands = { "hands", 1248640, 13948 }, feet = { "feet", 20023, 252488 }, twohand = { "twohand", 1248805, 20034 }, weapon = false }),
	restosha = Copy(HEALER, { back = { "back", 25084, 20014 }, chest = { "chest", 20028, 252487 }, feet = { "feet", 20024, 13890 }, weapon = { "weapon", 23803, 1248757 }, offhand = { "offhand", 1219579 } }),
	arcane = Copy(CASTER, { feet = { "feet", 252487, 20020 } }),
	fire = Copy(CASTER),
	frost = Copy(CASTER),
	aff = Copy(CASTER, { weapon = { "weapon", 23804, 1248805 } }),
	demo = Copy(CASTER, { hands = { "hands", 13948, 252487 } }),
	destro = Copy(CASTER, { hands = { "hands", 13948, 252487 } }),
	balance = Copy(CASTER, { hands = { "hands", 1213626, 252487 }, offhand = { "offhand", 1219577, 1219579 } }),
	cat = Copy(STRENGTH, { head = { "head", 11645, 11647 }, neck = { "neck", 1249019, 1249059 }, legs = { "legs", 11645, 252488 }, feet = { "feet", 20023, 252488 }, hands = { "hands", 1248640, 20012 }, wrist = { "wrist", 20010, 1248599 }, twohand = { "twohand", 20034, 1248668 }, weapon = false }),
	-- the Feral tank has no enchant table of its own: the Protection Warrior one without the shield, said in the window
	bear = Copy(TANK, { shield = false, weapon = false, twohand = { "twohand", 20034, 1248668 } }),
	restodru = Copy(HEALER, { back = { "back", 20014, 25084 }, feet = { "feet", 20024, 1328948 }, weapon = { "weapon", 1248757, 23803 } }),
}
-- a slot the spec's list leaves out gets the best of the role's table (4th field true: the window says
-- it's not on the spec's list). Those rows only show when something is worn there.
-- low cost, per kind of spec and slot: small enchants made with a few cheap reagents and plain armor kits, the most
-- useful first. The window offers the first one for sale on the auction house, else the first of the list
-- (ns.Enchants). Head, neck, shoulder and off-hand items have no small enchant.
local LOW = {}
LOW[TANK] = {
	back = { 13882, 13746 }, chest = { 13858, 13640, 15564, 8173, 4265, 2313 }, wrist = { 13945, 13648 },
	hands = { 13887, 15564, 8173, 4265, 2313 }, legs = { 15564, 8173, 4265, 2313 }, feet = { 13836, 13644, 15564, 8173, 4265, 2313 },
	shield = { 13817, 13631 }, weapon = { 13943, 13693 }, twohand = { 1248511, 13937, 13695 },
}
LOW[STRENGTH] = {
	back = { 13882 }, chest = { 13941, 252463, 13858, 13640, 8173, 4265, 2313 }, wrist = { 13939, 13661 },
	hands = { 13887, 252463, 8173, 4265, 2313 }, legs = { 252463, 8173, 4265, 2313 }, feet = { 13935, 13637 },
	weapon = { 13943, 13693 }, offhand = { 13943, 13693 }, twohand = { 1248511, 13937, 13695 },
}
LOW[AGILITY] = {
	back = { 13882 }, chest = { 13941, 252463, 13858, 13640, 8173, 4265, 2313 }, wrist = { 1248500 },
	hands = { 13815, 252463, 8173, 4265, 2313 }, legs = { 252463, 8173, 4265, 2313 }, feet = { 13935, 13637 },
	weapon = { 13943, 13693 }, offhand = { 13943, 13693 }, twohand = { 1248510, 13937, 13695 }, ranged = { 10546, 4407 },
}
LOW[CASTER] = {
	back = { 13794 }, chest = { 252462, 13917, 13663, 8173, 4265, 2313 }, wrist = { 13822 },
	hands = { 252462, 8173, 4265, 2313 }, legs = { 252462, 8173, 4265, 2313 }, feet = { 252462, 13836, 13644 },
	weapon = { 1248805 }, twohand = { 1248805, 7793 },
}
LOW[HEALER] = {
	back = { 13794 }, chest = { 13917, 13663, 8173, 4265, 2313 }, wrist = { 1248498, 13846, 13642 },
	hands = { 252462, 8173, 4265, 2313 }, legs = { 252462, 8173, 4265, 2313 }, feet = { 13687, 13644 },
	weapon = { 1248757 }, twohand = { 1248757, 7793 },
}
D.ENCH_LOW = {} -- [spec key] = { [slot] = ids }
for class, specs in pairs(D.SPECS) do
	for _, s in ipairs(specs) do
		local role = (s.role == "heal" and HEALER) or (s.role == "tank" and TANK) or (s.spell and CASTER)
			or ((class == "ROGUE" or class == "HUNTER" or s.key == "cat") and AGILITY) or STRENGTH
		D.ENCH_LOW[s.key] = LOW[role]
		local list = D.ENCHANTS[s.key] or {}
		local have = {}
		for _, e in ipairs(list) do have[e[1]] = true end
		for _, e in ipairs(role) do
			if not have[e[1]] then list[#list + 1] = { e[1], e[2], e[3], true } end
		end
		D.ENCHANTS[s.key] = list
	end
end

D.ENCHANTS_NOTE = {
	bear = P("O Druida tanque usa os encantamentos do Guerreiro Proteção.", "The Feral tank uses the Protection Warrior's enchants."),
	shockadin = P("O Shockadin usa os encantamentos de Retribuição.", "Shockadin uses the Retribution enchants."),
}

----------------------------------------------------------------------------------------------------
-- consumables. [id] = { cat, fx }. cat: flask elixir food drink potion weapon scroll rune other

D.CONS = {
	[13510] = { "flask", P("+1200 de vida máxima, 2 h", "+1,200 max health, 2 hr") },
	[13512] = { "flask", P("+150 dano mágico, 2 h", "+150 spell damage, 2 hr") },
	[13511] = { "flask", P("+2000 de mana máxima, 2 h", "+2,000 max mana, 2 hr") },
	[274274] = { "flask", P("30 Vigor; 2% crítico só em Mount Hyjal, Hyjal Summit e Barrow Deeps", "30 Stamina; 2% crit only in Mount Hyjal, Hyjal Summit and Barrow Deeps") },
	[274273] = { "flask", P("30 Vigor; 2% acerto só nas zonas de Hyjal e Barrow Deeps", "30 Stamina; 2% hit only in the Hyjal zones and Barrow Deeps") },
	[274275] = { "flask", P("30 Vigor; 2% menos esquiva e aparo do alvo (Hyjal, Barrow Deeps)", "30 Stamina; 2% less dodge and parry (Hyjal, Barrow Deeps)") },
	[250351] = { "elixir", P("25 Força, 2% crítico, 30 min", "25 Strength, 2% crit, 30 min") },
	[13452] = { "elixir", P("25 Agilidade, 2% crítico, 30 min", "25 Agility, 2% crit, 30 min") },
	[9206] = { "elixir", P("25 Força, 1 h", "25 Strength, 1 hr") },
	[9187] = { "elixir", P("25 Agilidade, 1 h", "25 Agility, 1 hr") },
	[250350] = { "elixir", P("18 Força e 18 Agilidade, 30 min", "18 Strength and 18 Agility, 30 min") },
	[250328] = { "elixir", P("25 Agilidade e Intelecto, 30 min", "25 Agility and Intellect, 30 min") },
	[13454] = { "elixir", P("35 dano mágico, 1 h", "35 spell damage, 1 hr") },
	[9264] = { "elixir", P("40 dano de Sombra, 30 min", "40 Shadow damage, 30 min") },
	[250343] = { "elixir", P("40 dano de Natureza, 30 min", "40 Nature damage, 30 min") },
	[6373] = { "elixir", P("10 dano de Fogo", "10 Fire damage") },
	[17708] = { "elixir", P("15 dano de Gelo, 30 min", "15 Frost damage, 30 min") },
	[250337] = { "elixir", P("25 Intelecto, 2% crítico, 30 min", "25 Intellect, 2% crit, 30 min") },
	[250338] = { "elixir", P("25 Espírito, 2% crítico, 30 min", "25 Spirit, 2% crit, 30 min") },
	[250333] = { "elixir", P("40 cura, 30 min", "40 healing, 30 min") },
	[250341] = { "elixir", P("20 mana a cada 5 s, 30 min", "20 mana every 5 s, 30 min") },
	[250329] = { "elixir", P("400 vida e 500 armadura, 30 min", "400 health and 500 armor, 30 min") },
	[250335] = { "elixir", P("400 de vida máxima, 30 min", "400 max health, 30 min") },
	[13445] = { "elixir", P("450 armadura, 1 h", "450 armor, 1 hr") },
	[13453] = { "elixir", P("18 Força e 18 Vigor, 1 h", "18 Strength and 18 Stamina, 1 hr") },
	[20004] = { "elixir", P("20 vida a cada 5 s, 1 h", "20 health every 5 s, 1 hr") },
	[9088] = { "elixir", P("10 resist. a Sombra; doença em quem bate", "10 Shadow resistance; disease on attackers") },
	[8410] = { "other", P("25 Força ou Agilidade, 1 h (Barreira do Inferno)", "25 Strength or Agility, 1 hr (Blasted Lands)") },
	[12820] = { "other", P("35 poder de ataque corpo a corpo, 20 min", "35 melee attack power, 20 min") },
	[246948] = { "other", P("35 poder de ataque corpo a corpo, 20 min", "35 melee attack power, 20 min") },
	[12451] = { "other", P("30 Força, 30 min (Hibérnia, não se vende)", "30 Strength, 30 min (Winterspring, can't be sold)") },
	[12460] = { "other", P("40 poder de ataque, 10 min (Hibérnia)", "40 attack power, 10 min (Winterspring)") },
	[250071] = { "food", P("20 Força", "20 Strength") },
	[20452] = { "food", P("20 Força", "20 Strength") },
	[250070] = { "food", P("20 Força (muitas vezes mais barato)", "20 Strength (often cheaper)") },
	[250072] = { "food", P("20 Agilidade", "20 Agility") },
	[13934] = { "food", P("40 poder de ataque", "40 attack power") },
	[13928] = { "food", P("1% crítico", "1% crit") },
	[13935] = { "food", P("28 dano mágico", "28 spell damage") },
	[13933] = { "food", P("28 dano mágico", "28 spell damage") },
	[13931] = { "food", P("22 dano mágico", "22 spell damage") },
	[249870] = { "food", P("3525 de mana em 30 s, depois 44 cura", "3,525 mana over 30 s, then 44 healing") },
	[250066] = { "food", P("20 Intelecto", "20 Intellect") },
	[250067] = { "food", P("20 Intelecto", "20 Intellect") },
	[21023] = { "food", P("25 Vigor", "25 Stamina") },
	[250068] = { "food", P("20 Vigor", "20 Stamina") },
	[286152] = { "food", P("150 armadura", "150 armor") },
	[13932] = { "food", P("40 poder de ataque", "40 attack power") },
	[18045] = { "food", P("15 Agilidade (o mais barato)", "15 Agility (the cheapest)") },
	[12217] = { "food", P("sopro de fogo ao acertar; soma com outra comida", "fire breath on hit; stacks with other food") },
	[21151] = { "drink", P("15 Vigor, 15 min", "15 Stamina, 15 min") },
	[18284] = { "drink", P("25 Espírito, 15 min", "25 Spirit, 15 min") },
	[13810] = { "food", P("10 Força, sem 'Bem alimentado' (Argent Dawn Reverenciado)", "10 Strength, no Well Fed (Argent Dawn Revered)") },
	[18262] = { "weapon", P("2% crítico na arma, 30 min", "2% crit on the weapon, 30 min") },
	[12404] = { "weapon", P("+8 dano por golpe (lâminas)", "+8 damage per hit (blades)") },
	[12643] = { "weapon", P("+8 dano por golpe (maças e bastões)", "+8 damage per hit (maces and staves)") },
	[20750] = { "weapon", P("24 dano e cura mágicos, 30 min", "24 spell damage and healing, 30 min") },
	[20747] = { "weapon", P("10 mana a cada 5 s e 20 cura, 30 min", "10 mana every 5 s and 20 healing, 30 min") },
	[277502] = { "scroll", P("1% crítico (bastão)", "1% crit (staff)") },
	[277494] = { "scroll", P("0,5% acerto (bastão)", "0.5% hit (staff)") },
	[277500] = { "scroll", P("20 dano de Fogo", "20 Fire damage") },
	[277501] = { "scroll", P("20 dano de Gelo", "20 Frost damage") },
	[13442] = { "potion", P("45 a 75 de Raiva e 60 Força, 20 s", "45 to 75 Rage and 60 Strength, 20 s") },
	[250943] = { "potion", P("80 poder de ataque, 30 s", "80 attack power, 30 s") },
	[250937] = { "potion", P("47 dano mágico, 30 s", "47 spell damage, 30 s") },
	[250949] = { "potion", P("88 cura, 30 s", "88 healing, 30 s") },
	[13444] = { "potion", P("1350 a 2250 de mana", "1,350 to 2,250 mana") },
	[13446] = { "potion", P("1313 a 2188 de vida", "1,313 to 2,188 health") },
	[13455] = { "potion", P("2000 armadura, 2 min", "2,000 armor, 2 min") },
	[5634] = { "potion", P("imune a atordoar e lentidão, 30 s", "immune to stuns and slows, 30 s") },
	[18253] = { "potion", P("mana e vida", "mana and health") },
	[20520] = { "rune", P("900 a 1500 de mana (custa vida)", "900 to 1,500 mana (costs health)") },
	[12662] = { "rune", P("900 a 1500 de mana (custa vida)", "900 to 1,500 mana (costs health)") },
	[7676] = { "rune", P("100 de Energia", "100 Energy") },
	[20844] = { "weapon", P("veneno numa adaga (normalmente a principal)", "poison on one dagger (usually the main hand)") },
	[8928] = { "weapon", P("veneno na outra adaga", "poison on the other dagger") },
}
D.CONS_CAT = {
	flask = P("Frasco", "Flask"), elixir = P("Elixir", "Elixir"), food = P("Comida", "Food"), drink = P("Bebida", "Drink"),
	potion = P("Poção", "Potion"), weapon = P("Arma", "Weapon"), scroll = P("Pergaminho", "Scroll"),
	rune = P("Runa / outro", "Rune / other"), other = P("Bônus", "Buff"),
}

-- per spec: best = the strongest options, low = the cheaper ones
-- ("cheaper", "budget", "when X is too expensive") plus potions and runes
local STR_BEST = { 250351, 274274, 13510, 246948, 12451, 20452, 18262, 13442 }
local STR_LOW = { 9206, 250350, 12820, 250070, 13934, 12404, 12643, 250943 }
local CASTER_LOW = { 13931, 250066, 13444, 12662, 20520 }
D.CONSUMABLES = {
	arms = { best = STR_BEST, low = STR_LOW },
	fury = { best = STR_BEST, low = STR_LOW },
	protwar = { best = { 13510, 13445, 250335, 13453, 13455, 21023, 274275, 21151 }, low = { 20004, 250068, 286152, 12404, 12643, 13446, 5634 } },
	holypal = { best = { 13511, 250333, 250341, 249870, 20747, 250949 }, low = { 250066, 250067, 13444, 20520, 12662 } },
	protpal = { best = { 13510, 13512, 13454, 13445, 20750, 13935, 13455 }, low = { 9088, 21151, 12217, 13444, 20520, 5634 } },
	ret = { best = { 13512, 250351, 13454, 20750, 274275, 250937 }, low = { 12460, 12820, 12217, 250943, 13444, 20520 } },
	shockadin = { best = { 13512, 13454, 20750, 250937 }, low = { 13931, 13444, 20520 } },
	bm = { best = { 13452, 274274, 13928, 250943 }, low = { 9187, 250328, 250072, 13444, 20520 } },
	mm = { best = { 13452, 274274, 13928, 250943 }, low = { 9187, 250328, 250072, 13444, 20520 } },
	sv = { best = { 13452, 12460, 274275, 18262, 13928, 250943 }, low = { 12820, 12404, 13444, 12662 } },
	assa = { best = { 13452, 274274, 18262, 250072, 20844, 8928 }, low = { 9187, 12404, 13928, 250943, 7676 } },
	combat = { best = { 13452, 274274, 18262, 250072, 7676 }, low = { 9187, 12404, 13928, 250943 } },
	sub = { best = { 13452, 274274, 18262, 250072 }, low = { 9187, 12404, 13928, 250943 } },
	disc = { best = { 13511, 250333, 250341, 249870, 250949 }, low = { 20747, 250066, 250067, 13444, 12662, 20520 } },
	holypri = { best = { 13511, 250333, 250341, 249870, 250949, 250338 }, low = { 20747, 250066, 18284, 13444, 12662, 20520 } },
	shadow = { best = { 13512, 9264, 13454, 250337, 20750, 13935, 250937 }, low = CASTER_LOW },
	ele = { best = { 13512, 250343, 13454, 250337, 20750, 13935, 250937 }, low = { 250341, 13931, 13444, 12662, 20520 } },
	enh = { best = { 250351, 13452, 13512, 18262, 12451, 20452, 250943 }, low = { 250350, 12643, 12404, 13934, 13928, 13444, 20520 } },
	restosha = { best = { 13511, 250333, 250341, 250337, 249870, 20747, 250949 }, low = { 250338, 250066, 250067, 13444, 12662, 20520 } },
	arcane = { best = { 13512, 13454, 250337, 20750, 277502, 13935, 250937 }, low = { 250341, 277494, 13931, 250066, 13444, 12662 } },
	fire = { best = { 13512, 13454, 250337, 20750, 277500, 13935, 250937 }, low = { 6373, 277502, 13931, 250066, 13444, 12662 } },
	frost = { best = { 13512, 13454, 20750, 277501, 13935, 250937 }, low = { 17708, 277502, 250341, 13931, 13444, 12662 } },
	aff = { best = { 13512, 9264, 13454, 250337, 20750, 13935, 250937 }, low = CASTER_LOW },
	demo = { best = { 13512, 13454, 9264, 250337, 20750, 13935, 250937 }, low = { 6373, 13931, 250066, 13444, 12662 } },
	destro = { best = { 13512, 13454, 250337, 20750, 13935, 250937 }, low = { 6373, 13931, 250066, 13444, 12662 } },
	balance = { best = { 13512, 13454, 250337, 250343, 250341, 20750, 13935, 250937 }, low = CASTER_LOW },
	cat = { best = { 13510, 274274, 13452, 12460, 12451, 250072, 13442, 7676 }, low = { 250351, 250328, 12820, 13932, 18045, 12643, 250943 } },
	bear = { best = { 13510, 274274, 13452, 12451, 250072 }, low = { 250351, 12820, 13932, 12643, 13444 } },
	restodru = { best = { 13511, 250333, 250338, 249870, 20747, 250949 }, low = { 250341, 250337, 250066, 250067, 13444, 12662, 18253 } },
}
D.CONS_NOTE = P("Só um frasco; elixires: um por atributo; comida: só um 'Bem alimentado' (o Chili soma). Poções dividem uma recarga de 2 min; runas e pedras de vida têm outra. Bônus de mundo não valem dentro das raides.",
	"One flask; elixirs: one per stat; food: one Well Fed (Dragonbreath Chili stacks). Potions share a 2 min cooldown; runes and healthstones have another. World buffs don't work inside the raids.")

----------------------------------------------------------------------------------------------------
-- where to look while levelling. Shown by level. set: the
-- dungeon's set, added only for the classes (or the role) it is for

D.WHERE = {
	{ from = 13, to = 18, text = P("Masmorra nova Hall of Thanes (13 a 18)", "New dungeon Hall of Thanes (13 to 18)") },
	{ from = 15, to = 20, text = P("Masmorra nova Ruins of Lordaeron (15 a 20)", "New dungeon Ruins of Lordaeron (15 to 20)"),
		set = { role = "heal", text = P("conjunto Rotmender's Raiment (pano, cura)", "Rotmender's Raiment set (cloth, healing)") } },
	{ from = 18, to = 60, pvp = true, text = P("Ravina Brado Guerreiro: os itens de reputação vêm em versões de nível 18, 28, 38, 48 e 58", "Warsong Gulch: reputation items come in level 18, 28, 38, 48 and 58 versions") },
	{ from = 20, to = 29, text = P("Steamwheedle em Vila Catraca (Winklespark): itens de nível 20 por ouro", "Steamwheedle in Ratchet (Winklespark): level 20 items for gold") },
	{ from = 24, to = 29, text = P("Masmorra nova Excavation Site: Wetlands (24 a 29)", "New dungeon Excavation Site: Wetlands (24 to 29)") },
	{ from = 28, to = 33, text = P("Masmorra nova City of Dalaran (28 a 33)", "New dungeon City of Dalaran (28 to 33)"),
		set = { classes = { MAGE = true, WARLOCK = true }, text = P("conjunto Violet Sorcerer's Vestments (mago e bruxo)", "Violet Sorcerer's Vestments (mage and warlock)") } },
	{ from = 28, to = 60, pvp = true, text = P("Bacia Arathi: cintos, botas e ombros por faixa de nível (28, 38, 48, 58)", "Arathi Basin: belts, boots and shoulders per level bracket (28, 38, 48, 58)") },
	{ from = 30, to = 39, text = P("Steamwheedle em Angra do Butim (Gezzy Gunkgear): itens de nível 30", "Steamwheedle in Booty Bay (Gezzy Gunkgear): level 30 items") },
	{ from = 30, to = 40, text = P("Kirin Tor e Earthen Ring (Horda): receitas Azure / Cloudy de nível 30 (Amistoso)", "Kirin Tor and Earthen Ring (Horde): level 30 Azure / Cloudy recipes (Friendly)") },
	{ from = 35, to = 40, text = P("Masmorra nova The Drowned City (35 a 40)", "New dungeon The Drowned City (35 to 40)") },
	{ from = 40, to = 49, text = P("Steamwheedle em Geringontzan (Rettrick) e Powderfuse (Friz Frazzlespark): itens de nível 40", "Steamwheedle in Gadgetzan (Rettrick) and Powderfuse (Friz Frazzlespark): level 40 items") },
	{ from = 40, to = 55, text = P("Masmorra nova Krol'dok Stronghold (40 a 55)", "New dungeon Krol'dok Stronghold (40 to 55)"),
		set = { classes = { WARRIOR = true, PALADIN = true }, text = P("conjunto Krol'dok Battlegear (guerreiro e paladino)", "Krol'dok Battlegear (warrior and paladin)") } },
	{ from = 48, to = 53, text = P("Masmorra nova Alcaz Island Prison (48 a 53)", "New dungeon Alcaz Island Prison (48 to 53)"),
		set = { classes = { ROGUE = true, DRUID = true }, specs = { cat = true, bear = true, rogue = true }, text = P("conjunto Defias Enforcer's Garb (ladino e druida feral)", "Defias Enforcer's Garb (rogue and feral druid)") } },
	{ from = 48, to = 60, text = P("Darkspear Raiders / Theramore: anéis e colares de nível 48 e 58 (Amistoso, Honrado), armas (Reverenciado), ombros e luvas épicos (Exaltado)", "Darkspear Raiders / Theramore: level 48 and 58 rings and necks (Friendly, Honored), weapons (Revered), epic shoulders and gloves (Exalted)") },
	{ from = 50, to = 60, text = P("Steamwheedle em Visteterna (Zippie Fizzbolt): itens de nível 50 e berloques", "Steamwheedle in Everlook (Zippie Fizzbolt): level 50 items and trinkets") },
	{ from = 54, to = 60, text = P("Mount Hyjal: missão Work Well Done (nível 54) dá colar, anéis, ombros, braçadeiras ou cinto", "Mount Hyjal: the quest Work Well Done (level 54) gives a neck, rings, shoulders, bracers or belt") },
	{ from = 55, to = 60, text = P("Masmorras novas Blackmaw Hold (55 a 60) e The Shaper's Terrace (58 a 60)", "New dungeons Blackmaw Hold (55 to 60) and The Shaper's Terrace (58 to 60)") },
	{ from = 60, to = 60, text = P("Pix Xizzix (Angra do Butim) troca Tarnished Undermine Real por cintos, anéis, capas, berloques e relíquias de cada especialização", "Pix Xizzix (Booty Bay) trades Tarnished Undermine Real for each spec's belts, rings, cloaks, trinkets and relics") },
	{ from = 60, to = 60, text = P("The Watchers (Nelanna Keeneye, Hibérnia): um anel a cada nível de reputação (corpo a corpo, magia, cura, tanque)", "The Watchers (Nelanna Keeneye, Winterspring): a ring at every standing (melee, caster, healer, tank)") },
}
