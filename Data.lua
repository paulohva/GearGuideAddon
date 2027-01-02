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
	thanes = "Hall of Thanes",
	excav = "Excavation Site: Wetlands",
	drowned = "The Drowned City",
	rfc = P("Cavernas Ígneas", "Ragefire Chasm"),
	stock = P("O Cárcere", "The Stockade"),
	gnomer = "Gnomeregan",
	rfk = P("Urzal dos Tuscos", "Razorfen Kraul"),
	rfd = P("Urzal dos Mortos", "Razorfen Downs"),
	ulda = "Uldaman",
	smgy = P("Monastério Escarlate (Cemitério)", "Scarlet Monastery (Graveyard)"),
	smlib = P("Monastério Escarlate (Biblioteca)", "Scarlet Monastery (Library)"),
	smarm = P("Monastério Escarlate (Arsenal)", "Scarlet Monastery (Armory)"),
	smcath = P("Monastério Escarlate (Catedral)", "Scarlet Monastery (Cathedral)"),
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
-- weights are D.LEVEL_W's. exp: a raid boss dodges 6.5%; past that, expertise only takes from its parries, which
-- only tanks face. def.talents = the points of Defense the cap already takes for granted from talents.
-- minArmor: the lightest armor offered (3 = mail; plate too from level 40): no cloth or leather for these specs, but
-- the ones on the spec's own lists. dualWield: fights with two weapons, no two-handers offered (asked in game),
-- unless the character wears one.
-- w = stat weights per point: the ADDON'S ESTIMATE from the spec's stat priority (an order, not numbers). Above the cap a stat is worth w * after.

local function Spec(t) return t end

D.SPECS = {
	WARRIOR = {
		Spec{ key = "arms", tree = 1, minArmor = 3, role = "dps", name = P("Armas", "Arms"), melee = true, spell = false,
			caps = { hit = { cap = 8, base = 8, after = 0.1 }, exp = { cap = 6.5, after = 0 } },
			w = { str = 1, agi = 0.7, ap = 0.5, crit = 14, hit = 17, haste = 10, exp = 9, sta = 0.05, mdps = 7 } },
		Spec{ key = "fury", tree = 2, minArmor = 3, dualWield = true, role = "dps", name = P("Fúria", "Fury"), melee = true,
			caps = { hit = { cap = 8, base = 8, after = 0.25 }, exp = { cap = 6.5, after = 0 } },
			w = { str = 1, agi = 0.65, ap = 0.5, crit = 13.5, hit = 17, haste = 10, exp = 9, sta = 0.05, mdps = 5 } },
		Spec{ key = "protwar", tree = 3, minArmor = 3, shield = true, role = "tank", name = P("Proteção", "Protection"), melee = true,
			caps = { hit = { cap = 8, base = 8, after = 0.2 }, def = { cap = 120, after = 0.3, talents = 20 }, exp = { cap = 6.5, after = 0.4 } },
			w = { def = 1.5, sta = 1, dodge = 12, parry = 10, block = 5, blockv = 0.3, armor = 0.02, str = 0.5, agi = 0.5, crit = 5, hit = 6, exp = 18, ap = 0.2, mdps = 1 } },
	},
	PALADIN = {
		Spec{ key = "holypal", tree = 1, role = "heal", name = P("Sagrado", "Holy"), healer = true,
			w = { heal = 1, int = 0.6, crit = 8, mp5 = 1.2, spi = 0.2, sta = 0.05 } },
		Spec{ key = "protpal", tree = 2, minArmor = 3, shield = true, role = "tank", name = P("Proteção", "Protection"), melee = true,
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
		-- hit: Tidal Focus gives 5% to the usual Elemental build and 1% to the Enhancement one (D.HIT_TALENTS)
		Spec{ key = "ele", tree = 1, role = "dps", name = P("Elemental", "Elemental"), spell = true,
			caps = { hit = { cap = 12, base = 17, after = 0.05 } },
			w = { sp = 1, nature = 0.7, fire = 0.15, hit = 12, crit = 9, haste = 9, pen = 1.8, int = 0.25, mp5 = 0.2, spi = 0.1, sta = 0.05 } },
		Spec{ key = "enh", tree = 2, role = "dps", name = P("Aperfeiçoamento", "Enhancement"), melee = true,
			caps = { hit = { cap = 7, base = 8, after = 0.1 }, exp = { cap = 6.5, after = 0 } },
			w = { str = 1, agi = 0.7, ap = 0.5, int = 0.8, sp = 0.5, nature = 0.35, fire = 0.15, hit = 23, exp = 20, crit = 15, haste = 10, pen = 1.4, mp5 = 0.2, sta = 0.05, mdps = 6 } },
		Spec{ key = "restosha", tree = 3, role = "heal", name = P("Restauração", "Restoration"), healer = true,
			w = { heal = 1, crit = 8, haste = 4, int = 0.5, spi = 0.3, mp5 = 1, sta = 0.05 } },
	},
	MAGE = {
		-- the raid build has 16 points in Fire and casts both schools: one school's damage is worth less than spell damage
		Spec{ key = "arcane", tree = 1, role = "dps", name = P("Arcano", "Arcane"), spell = true,
			caps = { hit = { cap = 11, base = 17, after = 0.05 } },
			w = { sp = 1, arcane = 0.6, fire = 0.4, hit = 12, crit = 10, pen = 2.7, haste = 11, int = 0.8, spi = 0.1, sta = 0.05 } },
		Spec{ key = "fire", tree = 2, role = "dps", name = P("Fogo", "Fire"), spell = true,
			caps = { hit = { cap = 11, base = 17, after = 0.05 } },
			w = { sp = 1, fire = 1, hit = 12, crit = 11, haste = 6, pen = 2, int = 0.37, sta = 0.05 } },
		Spec{ key = "frost", tree = 3, role = "dps", name = P("Gelo", "Frost"), spell = true,
			caps = { hit = { cap = 11, base = 17, after = 0.05 } },
			w = { sp = 1, frost = 1, hit = 12, crit = 9.5, haste = 10, pen = 2, int = 0.25, sta = 0.05 } },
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

-- talents that give hit, percent per point: with them the hit a character needs from gear is its own, not the usual
-- build's (caps.hit.cap). spec = only that spec. The warrior has none for the main hand: off = by rank, hit for the
-- off hand only, shown in the header, the goal stays the same; def = Defense per point, for the Defense goal.
D.HIT_TALENTS = {
	WARRIOR = { [1323963] = { off = { 4, 7, 10 }, spec = "fury" }, [12297] = { def = 4, spec = "protwar" } }, -- Furious Precision, Anticipation
	MAGE = { [29438] = { per = 2 }, [11222] = { per = 1, spec = "arcane" } }, -- Precision, Arcane Focus
	SHAMAN = { [16179] = { per = 1 } }, -- Tidal Focus: melee and spells
}

-- level 60 outside raids (a box in the window, asked in game): dungeon bosses go up to level 62, two above the
-- character, so 6% hit is enough for spells and for melee abilities, and 435 Defense (115 from gear) stops their
-- crits. The weights are the raid ones: without the need for hit, the rest of the order decides. Only these
-- classes so far.
D.OUTSIDE = {
	classes = { MAGE = true, WARRIOR = true, SHAMAN = true },
	hit = 6, def = 115,
	order = {
		arms = P("acerto até 6% > Força > crítico > Agilidade", "hit to 6% > Strength > crit > Agility"),
		fury = P("acerto até 6% > crítico > Força > Agilidade", "hit to 6% > crit > Strength > Agility"),
		protwar = P("Defesa 435 > perícia até 6,5% > Vigor > acerto", "Defense 435 > expertise to 6.5% > Stamina > hit"),
		ele = P("acerto até 6% > dano mágico > aceleração e crítico > penetração > Intelecto", "hit to 6% > spell damage > haste and crit > piercing > Intellect"),
		enh = P("acerto até 6% > perícia até 6,5% > crítico > Força > Intelecto > Agilidade", "hit to 6% > expertise to 6.5% > crit > Strength > Intellect > Agility"),
		restosha = P("cura > crítico > aceleração > Intelecto, Espírito e mana a cada 5 s", "healing > crit > haste > Intellect, Spirit and mp5"),
		arcane = P("acerto até 6% > dano mágico > crítico e aceleração > penetração > Intelecto", "hit to 6% > spell damage > crit and haste > piercing > Intellect"),
		fire = P("acerto até 6% > dano mágico > crítico > aceleração > penetração > Intelecto", "hit to 6% > spell damage > crit > haste > piercing > Intellect"),
		frost = P("acerto até 6% > dano mágico > crítico e aceleração > penetração > Intelecto", "hit to 6% > spell damage > crit and haste > piercing > Intellect"),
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
-- The shaman's has none at all (asked in game).
D.LEVEL_W = {
	-- Arms and Fury: Agility (crit) before Stamina (asked in game)
	arms = { mdps = 7, str = 1, ap = 0.5, agi = 0.5, sta = 0.3, armor = 0.005, crit = 5, haste = 4, exp = 1.5, hit = 1.5 },
	fury = { mdps = 6, str = 1, ap = 0.5, agi = 0.5, sta = 0.3, armor = 0.005, crit = 5, haste = 4, exp = 1.5, hit = 1.5 },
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
	ele = { sp = 1, nature = 0.95, crit = 4, int = 0.5, spi = 0.35, sta = 0.3, mp5 = 0.6, haste = 3 },
	enh = { mdps = 6, str = 1, ap = 0.5, int = 0.5, crit = 5, sp = 0.4, agi = 0.35, sta = 0.3, haste = 4, exp = 1.5 },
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
	local WARRIOR = P("dano da arma > Força e poder de ataque > Vigor > Agilidade e Defesa > armadura", "weapon damage > Strength and attack power > Stamina > Agility and Defense > armor")
	local WARRIOR_DPS = P("dano da arma > Força e poder de ataque > Agilidade > Vigor > armadura", "weapon damage > Strength and attack power > Agility > Stamina > armor")
	local HUNTER = P("Agilidade > poder de ataque > crítico > Intelecto > Espírito > Vigor", "Agility > attack power > crit > Intellect > Spirit > Stamina")
	local ROGUE = P("crítico > Agilidade > poder de ataque > Força > Vigor", "crit > Agility > attack power > Strength > Stamina")
	local MAGE = P("dano mágico > Intelecto > mana a cada 5 s > Vigor > Espírito", "spell damage > Intellect > mp5 > Stamina > Spirit")
	local WARLOCK = P("dano mágico e de Sombra > Espírito e Intelecto > Vigor", "spell and Shadow damage > Spirit and Intellect > Stamina")
	local FERAL = P("Força, Agilidade e poder de ataque > Vigor > Intelecto e Espírito > armadura", "Strength, Agility and attack power > Stamina > Intellect and Spirit > armor")
	local BEAR = P("Força, Agilidade e poder de ataque > Vigor > armadura, esquiva e Defesa", "Strength, Agility and attack power > Stamina > armor, dodge and Defense")
	D.LEVEL_ORDER = {
		arms = WARRIOR_DPS, fury = WARRIOR_DPS, protwar = WARRIOR, bm = HUNTER, mm = HUNTER, assa = ROGUE, combat = ROGUE, sub = ROGUE,
		fire = MAGE, frost = MAGE, aff = WARLOCK, demo = WARLOCK, cat = FERAL, bear = BEAR,
		sv = P("Agilidade > poder de ataque > crítico > Força > Intelecto > Espírito > Vigor", "Agility > attack power > crit > Strength > Intellect > Spirit > Stamina"),
		ret = P("Força e poder de ataque > Vigor > dano mágico > Intelecto > armadura", "Strength and attack power > Stamina > spell damage > Intellect > armor"),
		protpal = P("dano mágico > Vigor > Intelecto e Defesa > Força > armadura", "spell damage > Stamina > Intellect and Defense > Strength > armor"),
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
	protwar = P("Defesa 440 > perícia até 6,5% > Vigor > acerto", "Defense 440 > expertise to 6.5% > Stamina > hit"),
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
	ele = P("acerto até 17% > dano mágico > aceleração e crítico > penetração > Intelecto", "hit to 17% > spell damage > haste and crit > piercing > Intellect"),
	enh = P("acerto até 8% > perícia até 6,5% > crítico > Força > Intelecto > Agilidade", "hit to 8% > expertise to 6.5% > crit > Strength > Intellect > Agility"),
	restosha = P("cura > crítico > aceleração > Intelecto, Espírito e mana a cada 5 s", "healing > crit > haste > Intellect, Spirit and mp5"),
	arcane = P("acerto até 17% > dano mágico > crítico e aceleração > penetração > Intelecto", "hit to 17% > spell damage > crit and haste > piercing > Intellect"),
	fire = P("acerto até 17% > dano mágico > crítico > aceleração > penetração > Intelecto", "hit to 17% > spell damage > crit > haste > piercing > Intellect"),
	frost = P("acerto até 17% > dano mágico > crítico e aceleração > penetração > Intelecto", "hit to 17% > spell damage > crit and haste > piercing > Intellect"),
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
-- what the enchanted item says for the 1% haste ones, when it isn't the text of their effect
local HASTE_LINE = { "haste", "attack speed", "aceleração", "velocidade de ataque" }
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
	[13948] = { spell = true, en = "Enchant Gloves - Minor Haste", fx = P("+1% de velocidade de ataque e de lançamento", "+1% attack and casting speed"), line = HASTE_LINE },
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
	[18329] = { item = true, en = "Arcanum of Rapidity", fx = P("+1% de aceleração", "+1% haste"), how = LYDROS, line = HASTE_LINE },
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
	[252452] = { item = true, en = "Mystic Heavy Armor Kit", fx = P("+4 poder mágico, +24 armadura", "+4 spell power, +24 armor"), how = KIT, level = 30, ilvl = 15 },
	[252453] = { item = true, en = "Forceful Heavy Armor Kit", fx = P("+6 poder de ataque, +24 armadura", "+6 attack power, +24 armor"), how = KIT, level = 30, ilvl = 15 },
	[252436] = { item = true, en = "Mystic Medium Armor Kit", fx = P("+2 poder mágico, +16 armadura", "+2 spell power, +16 armor"), how = KIT, level = 15 },
	[252437] = { item = true, en = "Forceful Medium Armor Kit", fx = P("+4 poder de ataque, +16 armadura", "+4 attack power, +16 armor"), how = KIT, level = 15 },
	[15564] = { item = true, en = "Rugged Armor Kit", fx = P("+5 Vigor, +40 armadura", "+5 Stamina, +40 armor"), how = KIT, level = 40, ilvl = 35 },
	[8173] = { item = true, en = "Thick Armor Kit", fx = P("+4 Vigor, +32 armadura", "+4 Stamina, +32 armor"), how = KIT, level = 30, ilvl = 25 },
	[4265] = { item = true, en = "Heavy Armor Kit", fx = P("+3 Vigor, +24 armadura", "+3 Stamina, +24 armor"), how = KIT, level = 20, ilvl = 15 },
	[2313] = { item = true, en = "Medium Armor Kit", fx = P("+2 Vigor, +16 armadura", "+2 Stamina, +16 armor"), how = KIT, level = 5 },
	[4407] = { item = true, en = "Accurate Scope", fx = P("+3 de dano à distância", "+3 ranged damage"), how = P("Engenharia", "Engineering"), level = 20 },
	[18182] = { item = true, en = "Chromatic Mantle of the Dawn", fx = P("+5 em todas as resistências", "+5 all resistances"), how = P("Argent Dawn", "Argent Dawn") },
}

-- reagents that bind when picked up: they can't be bought, so an enchant that takes one gets a second option next to
-- it, without them (ns.Enchants, asked in game)
D.BOUND_REAGENT = {
	[12735] = true, [12753] = true, [12938] = true, [13180] = true, -- Frayed Abomination Stitching, Skin of Shadow, Blood of Heroes, Stratholme Holy Water
}

-- slots of the enchant tables: equipment slot id and name key
D.ENCH_SLOT = {
	head = 1, neck = 2, shoulder = 3, back = 15, chest = 5, wrist = 9, hands = 10, legs = 7, feet = 8,
	weapon = 16, twohand = 16, offhand = 17, shield = 17, ranged = 18,
}

-- per spec: { slot, best, alt } (alt, an id or a list of them, the better first = the list's other option: often as dear as the best, so the window only uses it
-- to recognize it on the item, and in place of a best one that takes a bound reagent; the low-cost suggestion is D.ENCH_LOW)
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
	ele = Copy(CASTER, { head = { "head", 18329, 18330 }, legs = { "legs", 18329, { 18330, 252487 } }, hands = { "hands", 1248645, 252487 }, feet = { "feet", 252487, 20020 }, weapon = { "weapon", 1248805, 23804 }, offhand = { "offhand", 1219579 } }),
	enh = Copy(STRENGTH, { head = { "head", 18329, 11645 }, legs = { "legs", 18329, 252488 }, back = { "back", 1219587, 25084 }, hands = { "hands", 1248640, 13948 }, feet = { "feet", 20023, 252488 }, twohand = { "twohand", 20034, 1248805 }, weapon = false }),
	restosha = Copy(HEALER, { back = { "back", 25084, 20014 }, chest = { "chest", 20028, 252487 }, hands = { "hands", 252487, 13948 }, feet = { "feet", 252487, { 20024, 13890 } }, weapon = { "weapon", 23803, 1248757 }, offhand = { "offhand", 1219579 } }),
	-- Intellect is worth more here than for the others (Arcane Blast, Arcane Mind)
	arcane = Copy(CASTER, { chest = { "chest", 20028, 252487 }, hands = { "hands", 1213626, { 13948, 252487 } }, head = { "head", 18329, 18330 }, legs = { "legs", 18329, { 18330, 252487 } }, feet = { "feet", 252487, 20020 } }),
	fire = Copy(CASTER, { head = { "head", 18330, 18329 }, legs = { "legs", 18330, { 252487, 18329 } } }),
	-- one of each, on either slot (ns.Enchants swaps the two when they are worn the other way round)
	frost = Copy(CASTER, { head = { "head", 18329, 18330 }, legs = { "legs", 18330, { 18329, 252487 } } }),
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
	back = { 13882, 13746 }, chest = { 13858, 13640, 15564, 8173, 4265, 2313, 252463, 252453, 252437 }, wrist = { 13945, 13648 },
	hands = { 13887, 15564, 8173, 4265, 2313, 252463, 252453, 252437 }, legs = { 15564, 8173, 4265, 2313, 252463, 252453, 252437 }, feet = { 13836, 13644, 15564, 8173, 4265, 2313, 252463, 252453, 252437 },
	shield = { 13817, 13631 }, weapon = { 13943, 13693 }, twohand = { 1248511, 13937, 13695 },
}
LOW[STRENGTH] = {
	back = { 13882 }, chest = { 13941, 252463, 252453, 252437, 13858, 13640, 8173, 4265, 2313 }, wrist = { 13939, 13661 },
	hands = { 13887, 252463, 252453, 252437, 8173, 4265, 2313 }, legs = { 252463, 252453, 252437, 8173, 4265, 2313 }, feet = { 13935, 13637, 252463, 252453, 252437, 8173, 4265, 2313 },
	weapon = { 13943, 13693 }, offhand = { 13943, 13693 }, twohand = { 1248511, 13937, 13695 },
}
LOW[AGILITY] = {
	back = { 13882 }, chest = { 13941, 252463, 252453, 252437, 13858, 13640, 8173, 4265, 2313 }, wrist = { 1248500 },
	hands = { 13815, 252463, 252453, 252437, 8173, 4265, 2313 }, legs = { 252463, 252453, 252437, 8173, 4265, 2313 }, feet = { 13935, 13637, 252463, 252453, 252437, 8173, 4265, 2313 },
	weapon = { 13943, 13693 }, offhand = { 13943, 13693 }, twohand = { 1248510, 13937, 13695 }, ranged = { 10546, 4407 },
}
LOW[CASTER] = {
	back = { 13794 }, chest = { 252462, 252452, 252436, 13917, 13663, 8173, 4265, 2313 }, wrist = { 13822 },
	hands = { 252462, 252452, 252436, 8173, 4265, 2313 }, legs = { 252462, 252452, 252436, 8173, 4265, 2313 }, feet = { 252462, 252452, 252436, 13836, 13644, 8173, 4265, 2313 },
	weapon = { 1248805 }, twohand = { 1248805, 7793 },
}
LOW[HEALER] = {
	back = { 13794 }, chest = { 13917, 13663, 252462, 252452, 252436, 8173, 4265, 2313 }, wrist = { 1248498, 13846, 13642 },
	hands = { 252462, 252452, 252436, 8173, 4265, 2313 }, legs = { 252462, 252452, 252436, 8173, 4265, 2313 }, feet = { 13687, 13644, 252462, 252452, 252436, 8173, 4265, 2313 },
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
-- consumables. [id] = { cat, fx, level }. cat: flask elixir food drink potion weapon scroll rune other; level: the
-- level it asks for (nil: the game's). D.CONS_FAMILY below adds the ones for the way up.

D.CONS = {
	[13510] = { "flask", P("+1200 de vida máxima, 2 h", "+1,200 max health, 2 hr") },
	[13512] = { "flask", P("+150 dano mágico, 2 h", "+150 spell damage, 2 hr") },
	[13511] = { "flask", P("+2000 de mana máxima, 2 h", "+2,000 max mana, 2 hr") },
	[274274] = { "flask", P("30 Vigor; 2% crítico só em Mount Hyjal, Hyjal Summit e Barrow Deeps", "30 Stamina; 2% crit only in Mount Hyjal, Hyjal Summit and Barrow Deeps") },
	[274273] = { "flask", P("30 Vigor; 2% acerto só nas zonas de Hyjal e Barrow Deeps", "30 Stamina; 2% hit only in the Hyjal zones and Barrow Deeps") },
	[274275] = { "flask", P("30 Vigor; 2% menos esquiva e aparo do alvo (Hyjal, Barrow Deeps)", "30 Stamina; 2% less dodge and parry (Hyjal, Barrow Deeps)") },
	[250351] = { "elixir", P("25 Força, 2% crítico, 1 h", "25 Strength, 2% crit, 1 hr") },
	[13452] = { "elixir", P("25 Agilidade, 2% crítico, 30 min", "25 Agility, 2% crit, 30 min") },
	[9206] = { "elixir", P("25 Força, 1 h", "25 Strength, 1 hr") },
	[9187] = { "elixir", P("25 Agilidade, 1 h", "25 Agility, 1 hr") },
	[250350] = { "elixir", P("18 Força e 18 Agilidade, 1 h", "18 Strength and 18 Agility, 1 hr") },
	[250328] = { "elixir", P("25 Agilidade e Intelecto, 1 h", "25 Agility and Intellect, 1 hr") },
	[13454] = { "elixir", P("35 dano mágico, 1 h", "35 spell damage, 1 hr") },
	[9264] = { "elixir", P("40 dano de Sombra, 1 h", "40 Shadow damage, 1 hr") },
	[250343] = { "elixir", P("40 dano de Natureza, 1 h", "40 Nature damage, 1 hr") },
	[6373] = { "elixir", P("10 dano de Fogo", "10 Fire damage") },
	[17708] = { "elixir", P("15 dano de Gelo, 1 h", "15 Frost damage, 1 hr") },
	[250337] = { "elixir", P("25 Intelecto, 2% crítico, 1 h", "25 Intellect, 2% crit, 1 hr") },
	[250338] = { "elixir", P("25 Espírito, 2% crítico, 1 h", "25 Spirit, 2% crit, 1 hr") },
	[250333] = { "elixir", P("40 cura, 1 h", "40 healing, 1 hr") },
	[250341] = { "elixir", P("20 mana a cada 5 s, 1 h", "20 mana every 5 s, 1 hr") },
	[250329] = { "elixir", P("400 vida e 500 armadura, 1 h (tira os elixires de vida e de armadura)", "400 health and 500 armor, 1 hr (replaces the health and armor elixirs)") },
	[250335] = { "elixir", P("400 de vida máxima, 1 h", "400 max health, 1 hr") },
	[13445] = { "elixir", P("450 armadura, 1 h", "450 armor, 1 hr") },
	[13453] = { "elixir", P("18 Força e 18 Vigor, 1 h", "18 Strength and 18 Stamina, 1 hr") },
	[20004] = { "elixir", P("20 vida a cada 5 s, 1 h", "20 health every 5 s, 1 hr") },
	[9088] = { "elixir", P("10 resist. a Sombra; doença em quem bate", "10 Shadow resistance; disease on attackers") },
	[8410] = { "other", P("25 Força ou Agilidade, 1 h (Barreira do Inferno)", "25 Strength or Agility, 1 hr (Blasted Lands)"), 45 }, -- the quest's level; the game gives the item none
	[12820] = { "other", P("35 poder de ataque corpo a corpo, 30 min", "35 melee attack power, 30 min") },
	[246948] = { "other", P("35 poder de ataque corpo a corpo, 30 min", "35 melee attack power, 30 min") },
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
-- families: what does the same job, one of them at a time. { id, value } in any order; the value only ranks the family
-- (the bonus itself, or what it is worth next to the others). A family shows as one line: what the character has, or
-- the best and a low-cost one for its level (asked in game). Levels and effects checked on 2026-12-23.
D.CONS_FAMILY = {}
local FAMILY = D.CONS_FAMILY
-- rows: { id, amount, level, value (the amount when nil) }; text: "%s" is the amount
local function Family(key, cat, pt, en, rows)
	local f = FAMILY[key] or {}
	FAMILY[key] = f
	for _, r in ipairs(rows) do
		local def = D.CONS[r[1]]
		if not def then
			def = { cat, P(pt:format(tostring(r[2])), en:format(tostring(r[2]))) }
			D.CONS[r[1]] = def
		end
		def[3] = def[3] or r[3]
		f[#f + 1] = { r[1], r[4] or r[2] }
	end
end
-- a family of consumables already described above: { id, value }
local function Known(key, rows)
	local f = FAMILY[key] or {}
	FAMILY[key] = f
	for _, r in ipairs(rows) do f[#f + 1] = r end
end

Known("flask_dps", { { 274274, 3 }, { 274275, 2 }, { 13510, 1 } })
Known("flask_tank", { { 13510, 2 }, { 274275, 1 } })
Known("flask_protpal", { { 13510, 2 }, { 13512, 1 } })
Known("flask_spell", { { 13512, 1 } })
Known("flask_mana", { { 13511, 1 } })

Family("elixir_str", "elixir", "+%s Força, 1 h", "+%s Strength, 1 hr", {
	{ 250351, 25, 55, 30 }, { 9206, 25, 48 }, { 250350, 18, 55, 24 }, { 13453, 18, 45, 20 }, { 250349, 10, 45 }, { 3391, 8, 20 }, { 2454, 4, 1 } })
Family("elixir_agi", "elixir", "+%s Agilidade, 1 h", "+%s Agility, 1 hr", {
	{ 13452, 25, nil, 30 }, { 9187, 25, 38 }, { 250328, 25, 55, 24 }, { 8949, 15, 27 }, { 3390, 8, 18 }, { 2457, 4, 2 } })
Family("elixir_health", "elixir", "+%s de vida máxima, 1 h", "+%s max health, 1 hr", {
	{ 250335, 400, 55 }, { 250329, 400, 55, 390 }, { 250334, 200, 45 }, { 3825, 120, 25 }, { 2458, 27, 2 } })
Family("elixir_def", "elixir", "+%s armadura, 1 h", "+%s armor, 1 hr", {
	{ 13445, 450 }, { 8951, 250, 29 }, { 3389, 150, 16 }, { 5997, 50, 1 } })
Family("elixir_regen", "elixir", "%s vida a cada 5 s, 1 h", "%s health every 5 s, 1 hr", { { 20004, 20 }, { 3388, 6, 15 } })
Family("elixir_spell", "elixir", "+%s dano mágico, 1 h", "+%s spell damage, 1 hr", {
	{ 13454, 35 }, { 9155, 20, 37 }, { 250342, 15, 25 }, { 247754, 5, 1 } })
Known("elixir_shadow", { { 9264, 40 } })
Known("elixir_nature", { { 250343, 40 } })
Known("elixir_fire", { { 6373, 10 } })
Known("elixir_frost", { { 17708, 15 } })
Family("elixir_holy", "elixir", "+%s dano Sagrado, 1 h", "+%s Holy damage, 1 hr", { { 21546, 40, 40 } })
Family("elixir_int", "elixir", "+%s Intelecto, 1 h", "+%s Intellect, 1 hr", {
	{ 250337, 25, 55, 30 }, { 9179, 25, 37 }, { 250354, 10, 45 }, { 250353, 6, 25 }, { 3383, 3, 10 } })
Family("elixir_int", "elixir", "+%s Intelecto e Espírito, 1 h", "+%s Intellect and Spirit, 1 hr", { { 13447, 18, 38, 24 } })
Family("elixir_spi", "elixir", "+%s Espírito, 1 h", "+%s Spirit, 1 hr", {
	{ 250338, 25, 55, 30 }, { 250347, 18, 55 }, { 250346, 10, 45 }, { 250345, 6, 25 }, { 250344, 3, 5 } })
Family("elixir_heal", "elixir", "+%s cura, 1 h", "+%s healing, 1 hr", { { 250333, 40, 55 }, { 250332, 30, 45 }, { 250331, 20, 25 }, { 250330, 10, 5 } })
Family("elixir_mp5", "elixir", "%s mana a cada 5 s, 1 h", "%s mana every 5 s, 1 hr", { { 250341, 20, 55 }, { 20007, 12, 40 }, { 250340, 6, 25 }, { 250339, 3, 5 } })
Known("elixir_arthas", { { 9088, 1 } })
D.CONS[6373][3], D.CONS[17708][3], D.CONS[9264][3], D.CONS[250343][3] = 18, 28, 40, 55

Known("buff_ap", { { 12460, 40 }, { 246948, 35 }, { 12820, 35 } })
Known("buff_str", { { 12451, 30 } })
Known("buff_blasted", { { 8410, 25 } })

-- food: Forever has one per stat every ten levels (1, 5, 15, 25, 35, 45), and it gives a little more experience
local FOOD_PT, FOOD_EN = ", comida, 15 min", ", food, 15 min"
local FOOD = {
	str = { { 250071, 20, 45 }, { 250065, 15, 35 }, { 250074, 10, 25 }, { 5480, 5, 15 }, { 3220, 3, 5 }, { 3726, 3, 5 }, { 2687, 3, 5 }, { 2681, 1, 1 }, { 2888, 1, 1 } },
	agi = { { 250069, 20, 45 }, { 3728, 10, 25 }, { 3727, 5, 15 }, { 3664, 5, 15 }, { 3662, 3, 5 }, { 2684, 3, 5 }, { 2680, 1, 1 } },
	sta = { { 6038, 10, 25 }, { 250078, 10, 25 }, { 5527, 5, 15 }, { 3729, 5, 15 }, { 3666, 5, 15 }, { 3665, 5, 15 }, { 250080, 3, 5 }, { 5479, 3, 5 }, { 3663, 3, 5 },
		{ 5472, 1, 1 }, { 5474, 1, 1 }, { 5525, 1, 1 }, { 6888, 1, 1 } },
	int = { { 250076, 15, 35 }, { 250073, 10, 25 }, { 4457, 10, 25 }, { 2683, 3, 5 }, { 250077, 3, 5 }, { 2682, 1, 1 }, { 5477, 1, 1 }, { 250079, 1, 1 } },
}
Family("food_str", "food", "+%s Força" .. FOOD_PT, "+%s Strength" .. FOOD_EN, FOOD.str)
Family("food_str", "food", "+%s poder de ataque" .. FOOD_PT, "+%s attack power" .. FOOD_EN, { { 8364, 20, 25, 9.5 } })
Known("food_str", { { 250070, 20 }, { 20452, 20 }, { 13934, 19 }, { 13932, 19 }, { 13928, 18 } })
Family("food_agi", "food", "+%s Agilidade" .. FOOD_PT, "+%s Agility" .. FOOD_EN, FOOD.agi)
Known("food_agi", { { 250072, 20 }, { 13928, 19 }, { 13932, 18 }, { 18045, 15 }, { 8364, 9 } })
Family("food_sta", "food", "+%s Vigor" .. FOOD_PT, "+%s Stamina" .. FOOD_EN, FOOD.sta)
Known("food_sta", { { 21023, 25 }, { 250068, 20 }, { 286152, 12 } })
Family("food_int", "food", "+%s Intelecto" .. FOOD_PT, "+%s Intellect" .. FOOD_EN, FOOD.int)
Known("food_int", { { 250066, 20 }, { 250067, 20 } })
-- casters: spell damage food when there is, else Intellect (worth a little less)
Known("food_spell", { { 13935, 28 }, { 13933, 28 }, { 13931, 22 } })
for _, r in ipairs(FAMILY.food_int) do FAMILY.food_spell[#FAMILY.food_spell + 1] = { r[1], r[2] * 0.8 } end
Family("drink_heal", "drink", "mana, depois +%s cura, 15 min", "mana, then +%s healing, 15 min", { { 249870, 44, 45 }, { 249869, 33, 35 }, { 249868, 22, 25 }, { 249867, 11, 15 }, { 249866, 7, 5 }, { 249865, 2, 1 } })
for _, id in ipairs({ 250070, 250072, 250066, 250067, 250068 }) do D.CONS[id][3] = 45 end
Known("drink_spi", { { 18284, 25 } })
Known("drink_sta", { { 21151, 15 } })
Known("chili", { { 12217, 1 } })

-- weapon: a stone for blades, a weight for blunt weapons (by the weapon in hand), or an oil
Family("stone_blade", "weapon", "+%s dano por golpe (lâminas), 30 min", "+%s damage per hit (blades), 30 min", {
	{ 12404, 8, 35 }, { 7964, 6, 25 }, { 2871, 4, 15 }, { 2863, 3, 5 }, { 2862, 2, 1 } })
Family("stone_blunt", "weapon", "+%s dano por golpe (maças e bastões), 30 min", "+%s damage per hit (maces and staves), 30 min", {
	{ 12643, 8, 35 }, { 7965, 6, 25 }, { 3241, 4, 15 }, { 3240, 3, 5 }, { 3239, 2, 1 } })
Known("stone_blade", { { 18262, 12 } })
Known("stone_blunt", { { 18262, 12 } })
Family("oil_spell", "weapon", "+%s dano e cura mágicos, 30 min", "+%s spell damage and healing, 30 min", { { 20749, 36, 45 }, { 20750, 24, 40 }, { 20746, 16, 30 }, { 20744, 8, 5 } })
Family("oil_mana", "weapon", "%s mana a cada 5 s e um pouco de cura, 30 min", "%s mana every 5 s and some healing, 30 min", { { 20748, 15, 45 }, { 20747, 10, 40 }, { 20745, 5, 20 } })
Known("poison", { { 20844, 2 }, { 8928, 1 } })

Family("scroll_str", "scroll", "+%s Força, 30 min", "+%s Strength, 30 min", { { 10310, 17, 55 }, { 4426, 13, 40 }, { 2289, 9, 25 }, { 954, 5, 10 } })
Family("scroll_agi", "scroll", "+%s Agilidade, 30 min", "+%s Agility, 30 min", { { 10309, 17, 55 }, { 4425, 13, 40 }, { 1477, 9, 25 }, { 3012, 5, 10 } })
Family("scroll_sta", "scroll", "+%s Vigor, 30 min", "+%s Stamina, 30 min", { { 10307, 16, 50 }, { 4422, 12, 35 }, { 1711, 8, 20 }, { 1180, 4, 5 } })
Family("scroll_int", "scroll", "+%s Intelecto, 30 min", "+%s Intellect, 30 min", { { 10308, 16, 50 }, { 4419, 12, 35 }, { 2290, 8, 20 }, { 955, 4, 5 } })
Family("scroll_spi", "scroll", "+%s Espírito, 30 min", "+%s Spirit, 30 min", { { 10306, 15, 45 }, { 4424, 11, 30 }, { 1712, 7, 15 }, { 1181, 3, 1 } })
Family("scroll_armor", "scroll", "+%s armadura, 30 min", "+%s armor, 30 min", { { 10305, 240, 45 }, { 4421, 180, 30 }, { 1478, 120, 15 }, { 3013, 60, 1 } })
Known("staff_arcane", { { 277502, 2 }, { 277494, 1 } })
Known("staff_fire", { { 277500, 2 }, { 277502, 1 } })
Known("staff_frost", { { 277501, 2 }, { 277502, 1 } })

Family("potion_ap", "potion", "+%s poder de ataque, 30 s", "+%s attack power, 30 s", { { 250943, 80, 55 }, { 250942, 56, 45 }, { 250941, 40, 35 }, { 250940, 28, 25 }, { 250939, 18, 15 }, { 250938, 12, 5 } })
Family("potion_spell", "potion", "+%s dano mágico, 30 s", "+%s spell damage, 30 s", { { 250937, 47, 55 }, { 250936, 33, 45 }, { 250935, 23, 35 }, { 250934, 16, 25 }, { 250933, 11, 15 }, { 250932, 7, 5 } })
Family("potion_mender", "potion", "+%s cura, 30 s", "+%s healing, 30 s", { { 250949, 88, 55 }, { 250948, 62, 45 }, { 250947, 44, 35 }, { 250946, 31, 25 }, { 250945, 20, 15 }, { 250944, 13, 5 } })
Family("potion_health", "potion", "%s de vida", "%s health", { { 13446, "1313-2188", 45, 1750 }, { 3928, "875-1125", 35, 1000 }, { 1710, "569-731", 21, 650 }, { 929, "350-450", 12, 400 }, { 858, "175-225", 3, 200 }, { 118, "88-113", 1, 100 } })
Family("potion_mana", "potion", "%s de mana", "%s mana", { { 13444, "1350-2250", 49, 1800 }, { 13443, "900-1500", 41, 1200 }, { 6149, "700-900", 31, 800 }, { 3827, "455-585", 22, 520 }, { 3385, "280-360", 14, 320 }, { 2455, "140-180", 5, 160 } })
Family("potion_rage", "potion", "%s de Raiva", "%s Rage", { { 13442, "45-75", 46, 90 }, { 5633, "30-60", 25, 45 }, { 5631, "20-40", 4, 30 } })
Known("potion_armor", { { 13455, 1 } })
Known("potion_free", { { 5634, 1 } })
Known("potion_both", { { 18253, 1 } })
Known("rune_mana", { { 12662, 2 }, { 20520, 1 } })
Known("energy", { { 7676, 1 } })

D.CONS_FAMILY_NAME = {
	flask = P("Frasco", "Flask"),
	elixir_str = P("Elixir de Força", "Strength elixir"), elixir_agi = P("Elixir de Agilidade", "Agility elixir"),
	elixir_health = P("Elixir de vida", "Health elixir"), elixir_def = P("Elixir de armadura", "Armor elixir"),
	elixir_regen = P("Elixir de regeneração", "Regeneration elixir"), elixir_spell = P("Elixir de dano mágico", "Spell damage elixir"),
	elixir_shadow = P("Elixir de Sombra", "Shadow elixir"), elixir_nature = P("Elixir de Natureza", "Nature elixir"),
	elixir_fire = P("Elixir de Fogo", "Fire elixir"), elixir_frost = P("Elixir de Gelo", "Frost elixir"), elixir_holy = P("Elixir Sagrado", "Holy elixir"),
	elixir_int = P("Elixir de Intelecto", "Intellect elixir"), elixir_spi = P("Elixir de Espírito", "Spirit elixir"),
	elixir_heal = P("Elixir de cura", "Healing elixir"), elixir_mp5 = P("Elixir de mana", "Mana elixir"), elixir_arthas = P("Elixir de resistência", "Resistance elixir"),
	buff_ap = P("Bônus de poder de ataque", "Attack power buff"), buff_str = P("Bônus de Força", "Strength buff"),
	buff_blasted = P("Bônus da Barreira do Inferno", "Blasted Lands buff"),
	food = P("Comida", "Food"), drink = P("Bebida", "Drink"), chili = P("Comida extra", "Extra food"),
	stone_blade = P("Pedra de afiar", "Sharpening stone"), stone_blunt = P("Contrapeso", "Weightstone"), oil = P("Óleo da arma", "Weapon oil"), poison = P("Venenos", "Poisons"),
	scroll_str = P("Pergaminho de Força", "Strength scroll"), scroll_agi = P("Pergaminho de Agilidade", "Agility scroll"), scroll_sta = P("Pergaminho de Vigor", "Stamina scroll"),
	scroll_int = P("Pergaminho de Intelecto", "Intellect scroll"), scroll_spi = P("Pergaminho de Espírito", "Spirit scroll"), scroll_armor = P("Pergaminho de armadura", "Armor scroll"),
	staff = P("Pergaminho do cajado", "Staff scroll"),
	potion_ap = P("Poção de poder de ataque", "Attack power potion"), potion_spell = P("Poção de dano mágico", "Spell damage potion"), potion_mender = P("Poção de poder de cura", "Healing power potion"),
	potion_health = P("Poção de vida", "Healing potion"), potion_mana = P("Poção de mana", "Mana potion"), potion_rage = P("Poção de Raiva", "Rage potion"),
	potion_armor = P("Poção de armadura", "Armor potion"), potion_free = P("Poção de ação livre", "Free action potion"), potion_both = P("Poção de vida e mana", "Health and mana potion"),
	rune_mana = P("Runa de mana", "Mana rune"), energy = P("Energia", "Energy"),
}

-- per spec: its families, in the order they show. "stone" becomes the stone or the weight of the weapons in hand.
local HEAL_NEEDS = { "flask_mana", "elixir_heal", "elixir_mp5", "elixir_int", "elixir_spi", "drink_heal", "food_int", "oil_mana", "scroll_int", "scroll_spi", "potion_mender", "potion_mana", "rune_mana", "potion_health" }
local function Caster(...)
	local out = { "flask_spell", ... }
	for _, k in ipairs({ "elixir_spell", "elixir_int", "food_spell", "oil_spell", "scroll_int", "potion_spell", "potion_mana", "rune_mana", "potion_health" }) do out[#out + 1] = k end
	return out
end
local WARRIOR_NEEDS = { "flask_dps", "elixir_str", "elixir_agi", "elixir_health", "buff_ap", "buff_str", "buff_blasted", "food_str", "stone", "scroll_str", "scroll_agi", "potion_ap", "potion_rage", "potion_health" }
local HUNTER_NEEDS = { "flask_dps", "elixir_agi", "food_agi", "scroll_agi", "potion_ap", "potion_mana", "rune_mana", "potion_health" }
local ROGUE_NEEDS = { "flask_dps", "elixir_agi", "elixir_str", "food_agi", "poison", "stone", "scroll_agi", "potion_ap", "energy", "potion_health" }
D.CONS_NEEDS = {
	arms = WARRIOR_NEEDS, fury = WARRIOR_NEEDS,
	protwar = { "flask_tank", "elixir_def", "elixir_health", "elixir_str", "elixir_regen", "food_sta", "drink_sta", "stone", "scroll_armor", "scroll_sta", "potion_armor", "potion_free", "potion_health" },
	holypal = HEAL_NEEDS,
	protpal = { "flask_protpal", "elixir_spell", "elixir_def", "elixir_health", "elixir_arthas", "food_spell", "drink_sta", "chili", "oil_spell", "scroll_armor", "scroll_sta", "potion_armor", "potion_free", "potion_mana", "rune_mana", "potion_health" },
	ret = { "flask_ret", "elixir_str", "elixir_agi", "elixir_spell", "buff_ap", "food_str", "chili", "oil_spell", "stone", "scroll_str", "potion_ap", "potion_spell", "potion_mana", "rune_mana", "potion_health" },
	shockadin = { "flask_spell", "elixir_spell", "elixir_holy", "elixir_int", "food_spell", "oil_spell", "scroll_int", "potion_spell", "potion_mana", "rune_mana", "potion_health" },
	bm = HUNTER_NEEDS, mm = HUNTER_NEEDS,
	sv = { "flask_dps", "elixir_agi", "buff_ap", "food_agi", "stone", "scroll_agi", "potion_ap", "potion_mana", "rune_mana", "potion_health" },
	assa = ROGUE_NEEDS, combat = ROGUE_NEEDS, sub = ROGUE_NEEDS,
	disc = HEAL_NEEDS,
	holypri = { "flask_mana", "elixir_heal", "elixir_mp5", "elixir_spi", "elixir_int", "drink_heal", "food_int", "drink_spi", "oil_mana", "scroll_spi", "scroll_int", "potion_mender", "potion_mana", "rune_mana", "potion_health" },
	shadow = Caster("elixir_shadow"), ele = Caster("elixir_nature", "elixir_mp5"),
	enh = { "flask_spell", "elixir_str", "elixir_agi", "elixir_spell", "elixir_nature", "buff_ap", "buff_str", "buff_blasted", "food_str", "stone", "scroll_str", "scroll_agi", "potion_ap", "potion_mana", "rune_mana", "potion_health" },
	restosha = HEAL_NEEDS,
	arcane = Caster("elixir_mp5", "staff_arcane"), fire = Caster("elixir_fire", "staff_fire"), frost = Caster("elixir_frost", "elixir_mp5", "staff_frost"),
	aff = Caster("elixir_shadow"), demo = Caster("elixir_shadow", "elixir_fire"), destro = Caster("elixir_fire"),
	balance = Caster("elixir_nature", "elixir_mp5"),
	cat = { "flask_feral", "elixir_agi", "elixir_str", "buff_ap", "buff_str", "buff_blasted", "food_agi", "stone", "scroll_agi", "scroll_str", "potion_ap", "potion_rage", "energy", "potion_health" },
	bear = { "flask_feral", "elixir_agi", "elixir_str", "elixir_def", "elixir_health", "buff_ap", "buff_str", "buff_blasted", "food_agi", "stone", "scroll_agi", "scroll_armor", "potion_mana", "potion_health" },
	restodru = { "flask_mana", "elixir_heal", "elixir_spi", "elixir_mp5", "elixir_int", "drink_heal", "food_int", "oil_mana", "scroll_spi", "scroll_int", "potion_mender", "potion_mana", "potion_both", "rune_mana", "potion_health" },
}
Known("flask_ret", { { 13512, 2 }, { 274275, 1 } })
Known("flask_feral", { { 274274, 2 }, { 13510, 1 } })

-- what to have at least, out of the list above (asked in game): D.CONS_REC_LEVEL while levelling, D.CONS_REC_RAID to take
-- to the raids at 60. Levelling: food, the weapon, the main elixir and potions. Raids: also a flask and the other
-- elixirs that count. Left out: Intellect and Spirit elixirs (they don't add to the class buffs), runes, scrolls.
-- Enhancement: at 60 the stone goes on top of Windfury Weapon, the two work together.
local WARRIOR_LEVEL, WARRIOR_RAID = { "food_str", "stone", "elixir_str", "potion_health" }, { "flask_dps", "elixir_str", "elixir_agi", "food_str", "stone", "potion_rage", "potion_health" }
local HUNTER_LEVEL, HUNTER_RAID = { "food_agi", "elixir_agi", "potion_health", "potion_mana" }, { "flask_dps", "elixir_agi", "food_agi", "potion_mana", "potion_health" }
local ROGUE_LEVEL, ROGUE_RAID = { "food_agi", "poison", "elixir_agi", "potion_health" }, { "flask_dps", "elixir_agi", "elixir_str", "food_agi", "poison", "potion_health" }
local HEAL_LEVEL, HEAL_RAID = { "drink_heal", "oil_mana", "elixir_heal", "potion_mana" }, { "flask_mana", "elixir_heal", "elixir_mp5", "drink_heal", "oil_mana", "potion_mana", "potion_health" }
local CASTER_LEVEL = { "food_spell", "oil_spell", "elixir_spell", "potion_mana", "potion_health" }
local function CasterRaid(school)
	return { "flask_spell", "elixir_spell", school, "food_spell", "oil_spell", "potion_mana", "potion_health" }
end
D.CONS_REC_LEVEL = {
	arms = WARRIOR_LEVEL, fury = WARRIOR_LEVEL, protwar = { "food_sta", "stone", "elixir_def", "potion_health" },
	holypal = HEAL_LEVEL, protpal = CASTER_LEVEL, shockadin = CASTER_LEVEL, ret = { "food_str", "stone", "elixir_str", "potion_health", "potion_mana" },
	bm = HUNTER_LEVEL, mm = HUNTER_LEVEL, sv = { "food_agi", "stone", "elixir_agi", "potion_health", "potion_mana" },
	assa = ROGUE_LEVEL, combat = ROGUE_LEVEL, sub = ROGUE_LEVEL,
	disc = HEAL_LEVEL, holypri = HEAL_LEVEL, shadow = CASTER_LEVEL,
	ele = CASTER_LEVEL, enh = { "food_str", "elixir_str", "potion_health", "potion_mana" }, restosha = HEAL_LEVEL,
	arcane = CASTER_LEVEL, fire = CASTER_LEVEL, frost = CASTER_LEVEL, aff = CASTER_LEVEL, demo = CASTER_LEVEL, destro = CASTER_LEVEL,
	balance = CASTER_LEVEL, cat = { "food_agi", "elixir_agi", "potion_health" }, bear = { "food_agi", "elixir_agi", "elixir_def", "potion_health" }, restodru = HEAL_LEVEL,
}
D.CONS_REC_RAID = {
	arms = WARRIOR_RAID, fury = WARRIOR_RAID,
	protwar = { "flask_tank", "elixir_def", "elixir_health", "food_sta", "stone", "potion_armor", "potion_free", "potion_health" },
	holypal = HEAL_RAID,
	protpal = { "flask_protpal", "elixir_spell", "elixir_health", "food_spell", "oil_spell", "potion_armor", "potion_free", "potion_mana", "potion_health" },
	shockadin = CasterRaid("elixir_holy"), ret = { "flask_ret", "elixir_str", "elixir_agi", "food_str", "oil_spell", "potion_mana", "potion_health" },
	bm = HUNTER_RAID, mm = HUNTER_RAID, sv = { "flask_dps", "elixir_agi", "food_agi", "stone", "potion_mana", "potion_health" },
	assa = ROGUE_RAID, combat = ROGUE_RAID, sub = ROGUE_RAID,
	disc = HEAL_RAID, holypri = HEAL_RAID, shadow = CasterRaid("elixir_shadow"),
	ele = CasterRaid("elixir_nature"), enh = { "flask_spell", "elixir_str", "elixir_agi", "food_str", "stone", "potion_mana", "potion_health" }, restosha = HEAL_RAID,
	arcane = CasterRaid("elixir_mp5"), fire = CasterRaid("elixir_fire"), frost = CasterRaid("elixir_frost"),
	aff = CasterRaid("elixir_shadow"), demo = CasterRaid("elixir_shadow"), destro = CasterRaid("elixir_fire"), balance = CasterRaid("elixir_nature"),
	cat = { "flask_feral", "elixir_agi", "elixir_str", "food_agi", "stone", "potion_health" },
	bear = { "flask_feral", "elixir_agi", "elixir_def", "elixir_health", "food_agi", "potion_health" },
	restodru = HEAL_RAID,
}

-- the kinds that take each other's place (asked in game): one at a time, shown together. The rest adds up.
-- Checked on 2026-12-23: elixirs, Juju and scrolls are one per stat, with no battle or guardian elixirs; a single
-- school's damage adds to spell damage; the staff scroll adds to the oil. cooldown: they don't replace each other,
-- but share a cooldown. A kind alone in its group shows with the rest.
D.CONS_GROUP = {
	{ key = "str", name = P("Só um por vez: Força", "One at a time: Strength"), kinds = { elixir_str = true, buff_str = true, scroll_str = true } },
	{ key = "agi", name = P("Só um por vez: Agilidade", "One at a time: Agility"), kinds = { elixir_agi = true, scroll_agi = true } },
	{ key = "int", name = P("Só um por vez: Intelecto", "One at a time: Intellect"), note = P("não somam com Intelecto Arcano", "they don't add to Arcane Intellect"),
		kinds = { elixir_int = true, scroll_int = true } },
	{ key = "spi", name = P("Só um por vez: Espírito", "One at a time: Spirit"), note = P("não somam com Espírito Divino", "they don't add to Divine Spirit"),
		kinds = { elixir_spi = true, scroll_spi = true } },
	{ key = "armor", name = P("Só um por vez: armadura", "One at a time: armor"), kinds = { elixir_def = true, scroll_armor = true } },
	{ key = "food", name = P("Só um por vez: 'Bem alimentado'", "One at a time: Well Fed"),
		kinds = { food_str = true, food_agi = true, food_sta = true, food_int = true, food_spell = true, drink_heal = true } },
	-- needs: the group only counts with one of these in it (two stones are for two different weapons)
	{ key = "weapon", name = P("Só um por vez na mesma arma: óleo ou pedra", "One at a time on a weapon: oil or stone"), needs = { "oil_spell", "oil_mana" },
		kinds = { oil_spell = true, oil_mana = true, stone_blade = true, stone_blunt = true } },
	{ key = "potion", cooldown = true, name = P("Poções: uma a cada 2 min", "Potions: one every 2 min"), note = P("dividem a recarga; runas e pedras de vida têm outra", "shared cooldown; runes and healthstones have another"),
		kinds = { potion_ap = true, potion_spell = true, potion_mender = true, potion_health = true, potion_mana = true, potion_rage = true, potion_armor = true, potion_free = true, potion_both = true } },
}

D.CONS_NOTE = P("O que está em 'Só um por vez' não soma: vale o mais forte. O resto soma. O 2% de crítico dos elixires conta uma vez só, e um bônus de classe do mesmo atributo não soma com elixir nem pergaminho. Bônus de mundo não valem dentro das raides.",
	"What is under 'One at a time' doesn't add up: the strongest counts. The rest does. The elixirs' 2% crit counts only once, and a class buff of the same stat doesn't add to an elixir or scroll. World buffs don't work inside the raids.")

-- BEGIN set bonuses
-- what the bonuses of the item sets give, from the game's own data (build 1.60.1.71619). GENERATED by gen-sets.js:
-- don't edit by hand.
--   [item set] = "pieces:spell:stat=amount,stat=amount ..." (keys of D.STAT_NAME; hit@s and crit@s for spells only,
--   @m for attacks only). A bonus with no stat is an effect: the addon shows its text and doesn't count it.
D.SET_BONUS = {
	[1] = "2:1301126 3:9331:ap=20 4:1301123 5:1314795:crit=1",
	[41] = "2:14056:ap=50",
	[65] = "2:17332",
	[81] = "2:1302376 3:14047:sp=23,heal=23 4:1302380 5:432639:hit=1",
	[121] = "3:9140:ap=10 3:1292546 4:18676 5:460230:hit=2",
	[122] = "2:1299734:hit=0.5 3:1299737 4:18676 5:14047:sp=23,heal=23",
	[123] = "2:9140:ap=10 3:1299740 4:18676 5:1299738:crit=1.5",
	[124] = "2:7516:def=3 3:1299743 4:18676 5:1213289:exp=2",
	[141] = "3:9233",
	[142] = "2:18979 3:23863 4:9142:ap=14",
	[143] = "2:460230:hit=2",
	[144] = "2:14799:sp=20,heal=20",
	[161] = "2:14707 3:1292025 4:1292028 5:7534",
	[162] = "2:9106:int=10 3:9140:ap=10 4:1291796 5:1291807",
	[163] = "2:14673 3:18074 4:1293674 5:432639:hit=1 6:1293670",
	[181] = "2:18679 3:9346:sp=18,heal=18 4:27867 5:450527 6:18378:mp5=8",
	[182] = "2:18679 3:9346:sp=18,heal=18 4:27778 5:450576 6:18378:mp5=8",
	[183] = "2:18679 3:9346:sp=18,heal=18 4:27780 5:450585 6:18378:mp5=8",
	[184] = "2:18679 3:9336:ap=30 4:1302698 5:27787 6:21347",
	[185] = "2:18679 3:9346:sp=18,heal=18 3:9336:ap=30 4:1302708 5:450608 6:18378:mp5=8",
	[186] = "2:18679 3:9336:ap=30 4:1302712 5:450577 6:18378:mp5=8",
	[187] = "2:18679 3:9346:sp=18,heal=18 4:1302718 5:450626 6:18378:mp5=8",
	[188] = "2:18679 3:9346:sp=18,heal=18 4:1302716 5:450625 6:18378:mp5=8",
	[189] = "2:18679 3:13198:str=15 4:1302721 5:450587 6:21347",
	[201] = "3:9346:sp=18,heal=18 5:26175:pen=10 8:23545",
	[202] = "3:21973 5:21092:crit@s=2 8:23550",
	[203] = "3:23554 5:21741 8:23553",
	[204] = "3:21874 5:21975 8:23582",
	[205] = "3:23557 5:18382:crit@s=2 8:23556",
	[206] = "3:23560 5:21926 8:23566",
	[207] = "3:21895 5:23572 8:23573",
	[208] = "3:23564 5:18384:crit@s=1 5:7597:crit@m=1 8:21747",
	[209] = "3:23562:blockv=30 5:21838 8:23561",
	[210] = "3:21879 5:23549 8:22007",
	[211] = "3:21894 5:21853 8:22010",
	[212] = "3:14047:sp=23,heal=23 5:21922 8:23555",
	[213] = "3:21881 5:23558 8:23581",
	[214] = "3:21894 5:21872 8:21871",
	[215] = "3:23559 5:21928 8:23578",
	[216] = "3:21899 5:23570:crit@s=3 8:23551",
	[217] = "3:23565 5:24196:sp=47,heal=47 8:23591",
	[218] = "3:23563 5:21890 8:23548",
	[221] = "6:7597:crit@m=1",
	[241] = "2:18681 2:1308237",
	[261] = "2:1298478 3:1314828:crit=1 4:22648",
	[281] = "2:14049:ap=40 4:22738 6:14467:sta=20",
	[282] = "2:14049:ap=40 4:22738 6:14467:sta=20",
	[301] = "2:14049:ap=40 4:22804 6:14467:sta=20",
	[321] = "2:13385:def=7 3:1251990:hit=1 4:1302372 5:1251984:str=20 6:1251991:crit=1",
	[341] = "2:14047:sp=23,heal=23 4:23025 6:14462:sta=15",
	[342] = "2:14047:sp=23,heal=23 4:23044 6:14462:sta=15",
	[343] = "2:14047:sp=23,heal=23 4:23025 6:14467:sta=20",
	[344] = "2:14047:sp=23,heal=23 4:23044 6:14467:sta=20",
	[345] = "2:14047:sp=23,heal=23 4:23047 6:14467:sta=20",
	[346] = "2:14047:sp=23,heal=23 4:23047 6:14467:sta=20",
	[347] = "2:13665:parry=1 4:23048 6:14462:sta=15",
	[348] = "2:14049:ap=40 4:23048 6:14467:sta=20",
	[361] = "2:14384:agi=20 4:23158 6:14467:sta=20",
	[362] = "2:14384:agi=20 4:23158 6:14467:sta=20",
	[381] = "2:14049:ap=40 4:23218 6:14467:sta=20",
	[382] = "2:14049:ap=40 4:23218 6:14467:sta=20",
	[383] = "2:14467:sta=20 3:22738 6:14049:ap=40",
	[384] = "2:14467:sta=20 3:22738 6:14049:ap=40",
	[386] = "2:14467:sta=20 3:22804 6:14049:ap=40",
	[387] = "2:14467:sta=20 3:23025 6:14047:sp=23,heal=23",
	[388] = "2:14467:sta=20 3:23025 6:14047:sp=23,heal=23",
	[389] = "2:14467:sta=20 3:23044 6:14047:sp=23,heal=23",
	[390] = "2:14467:sta=20 3:23044 6:14047:sp=23,heal=23",
	[391] = "2:14467:sta=20 3:23047 6:14047:sp=23,heal=23",
	[392] = "2:14467:sta=20 3:23047 6:14047:sp=23,heal=23",
	[393] = "2:14467:sta=20 3:23048 6:14049:ap=40",
	[394] = "2:14467:sta=20 3:23048 6:14049:ap=40",
	[395] = "2:14467:sta=20 3:23158 6:14384:agi=20",
	[396] = "2:14467:sta=20 3:23158 6:14384:agi=20",
	[397] = "2:14467:sta=20 3:23218 6:14049:ap=40",
	[398] = "2:14467:sta=20 3:23218 6:14049:ap=40",
	[401] = "2:467550:heal=44,sp=15 4:23302 6:14467:sta=20",
	[402] = "2:14467:sta=20 3:23302 6:467550:heal=44,sp=15",
	[421] = "3:18382:crit@s=2",
	[441] = "3:24090",
	[442] = "2:7597:crit@m=1 2:18384:crit@s=1",
	[443] = "3:21636:mp5=12",
	[444] = "3:21416:def=20",
	[461] = "2:15763",
	[462] = "2:23727:hit@s=1 2:9396:sp=6,heal=6",
	[463] = "2:24256",
	[464] = "2:13669:dodge=1",
	[465] = "2:9318:heal=33",
	[466] = "2:9336:ap=30",
	[467] = "2:7503:sta=5 3:7597:crit@m=1",
	[468] = "2:7503:sta=5 3:7597:crit@m=1",
	[469] = "2:7503:sta=5 3:7597:crit@m=1",
	[470] = "2:7503:sta=5 3:18384:crit@s=1",
	[471] = "2:7503:sta=5 3:7597:crit@m=1",
	[472] = "2:7503:sta=5 3:18384:crit@s=1",
	[473] = "2:7503:sta=5 3:18384:crit@s=1",
	[474] = "2:13675:block=2 3:24456 5:24431",
	[475] = "2:21618:mp5=4 3:24457 5:24460",
	[476] = "2:21618:mp5=4 3:24461 5:24462",
	[477] = "2:9331:ap=20 3:24465 5:24467",
	[478] = "2:9331:ap=20 3:24469 5:24471",
	[479] = "2:21618:mp5=4 3:24479 5:24480",
	[480] = "2:9408:heal=22 3:24482 5:24483",
	[481] = "2:9417:sp=12,heal=12 3:24486 5:24487",
	[482] = "2:9417:sp=12,heal=12 3:24489 5:24491",
	[483] = "2:7503:sta=5 3:7597:crit@m=1",
	[484] = "2:7503:sta=5 3:7597:crit@m=1",
	[485] = "2:7503:sta=5 3:18384:crit@s=1",
	[486] = "2:7503:sta=5 3:7597:crit@m=1",
	[487] = "2:7503:sta=5 3:7597:crit@m=1",
	[488] = "2:7503:sta=5 3:18384:crit@s=1",
	[489] = "2:15464:hit=1 3:7598:crit@m=2",
	[490] = "2:21625:mp5=3 3:21894",
	[491] = "2:18675 3:14127:sp=28,heal=28",
	[492] = "3:24746",
	[493] = "3:18196:def=15 3:15693:armor=150 5:26106",
	[494] = "3:26107",
	[495] = "3:26111",
	[496] = "3:26109 5:26110",
	[497] = "3:26112 5:26113",
	[498] = "3:26114",
	[499] = "3:26116 5:26117",
	[500] = "3:26118",
	[501] = "3:26119 5:26122",
	[502] = "3:26123",
	[503] = "3:26127 5:26128",
	[504] = "3:26131",
	[505] = "3:26130 5:23929:sp=71,heal=71",
	[506] = "3:26135",
	[507] = "3:26169 5:26171",
	[508] = "3:26172",
	[509] = "3:26173 5:26174",
	[510] = "3:26176",
	[511] = "2:18679 4:27419 6:14049:ap=40 8:14803:armor=200",
	[512] = "2:18679 4:27787 6:14049:ap=40 8:14803:armor=200",
	[513] = "2:18679 4:27781 6:9344:sp=15,heal=15 6:9334:ap=26 8:14803:armor=200",
	[514] = "2:18679 4:27778 6:14047:sp=23,heal=23 8:14803:armor=200",
	[515] = "2:18679 4:27785 6:14049:ap=40 8:14803:armor=200",
	[516] = "2:18679 4:27498 6:14049:ap=40 8:14803:armor=200",
	[517] = "2:18679 4:27867 6:14047:sp=23,heal=23 8:14803:armor=200",
	[518] = "2:18679 4:27780 6:14047:sp=23,heal=23 8:14803:armor=200",
	[519] = "2:18679 4:27774 6:14047:sp=23,heal=23 8:14803:armor=200",
	[520] = "2:14803:armor=200 3:26283:pen=5 4:27733 5:14047:sp=23,heal=23 6:1302374",
	[521] = "2:28716 4:28743 6:28744 8:28719",
	[522] = "2:14049:ap=40 4:23048 6:14467:sta=20",
	[523] = "2:28844 4:28843 6:28842 8:28845",
	[524] = "2:28816 4:28812 6:28811 8:28814",
	[525] = "2:28807 4:28809 6:28808 8:28802",
	[526] = "2:28763 4:28764 6:28771 8:28761",
	[527] = "2:28818 4:29171 6:28823 8:28821",
	[528] = "2:28775 4:28774 6:28789 8:28787",
	[529] = "2:28831 4:28829 6:28746 8:28830",
	[530] = "2:28755 4:28756 6:28752 8:28751",
	[533] = "3:29068",
	[534] = "3:29068",
	[535] = "3:29068",
	[536] = "3:29068",
	[537] = "2:14049:ap=40 4:22738 6:14467:sta=20",
	[538] = "2:14049:ap=40 4:22804 6:14467:sta=20",
	[539] = "2:467550:heal=44,sp=15 4:23218 6:14467:sta=20",
	[540] = "2:14047:sp=23,heal=23 4:23044 6:14467:sta=20",
	[541] = "2:14047:sp=23,heal=23 4:23047 6:14467:sta=20",
	[542] = "2:14047:sp=23,heal=23 4:23025 6:14467:sta=20",
	[543] = "2:14384:agi=20 4:23158 6:14467:sta=20",
	[544] = "2:14047:sp=23,heal=23 4:23302 6:14467:sta=20",
	[545] = "2:14049:ap=40 4:22738 6:14467:sta=20",
	[546] = "2:14047:sp=23,heal=23 4:23025 6:14467:sta=20",
	[547] = "2:14047:sp=23,heal=23 4:23047 6:14467:sta=20",
	[548] = "2:14049:ap=40 4:23048 6:14467:sta=20",
	[549] = "2:14047:sp=23,heal=23 4:23044 6:14467:sta=20",
	[550] = "2:14384:agi=20 4:23158 6:14467:sta=20",
	[551] = "2:467550:heal=44,sp=15 4:23218 6:14467:sta=20",
	[1570] = "2:9415:sp=9,heal=9 3:432639:hit=1",
	[1571] = "3:428491 5:428490 8:24196:sp=47,heal=47",
	[1576] = "3:429864:str=12 5:429863:hit@m=1 8:429865",
	[1577] = "2:9141:ap=12 3:432639:hit=1",
	[1578] = "2:9141:ap=12 3:432639:hit=1",
	[1579] = "2:9417:sp=12,heal=12 3:432639:hit=1",
	[1584] = "2:435974:sta=-5 2:436239:crit=1 3:435975:sp=11,heal=11",
	[1585] = "2:436239:crit=1 3:435976 3:7574",
	[1586] = "2:9345:sp=16,heal=16 3:24433",
	[1587] = "2:432639:hit=1 2:15666:armor=100 3:435977",
	[1588] = "2:9263:spi=14 3:21364:mp5=7",
	[1589] = "2:13385:def=7 2:9329:ap=16 3:432639:hit=1",
	[1590] = "2:14027:ap=24 3:435982",
	[1591] = "2:9417:sp=12,heal=12 3:435983",
	[1592] = "2:9417:sp=12,heal=12 3:436284",
	[1593] = "3:21741 5:23554 8:438169",
	[1618] = "3:14462:sta=15 6:9336:ap=30",
	[1619] = "3:14462:sta=15 6:9336:ap=30",
	[1620] = "3:14462:sta=15 6:9318:heal=33",
	[1621] = "3:14462:sta=15 6:9346:sp=18,heal=18",
	[1622] = "3:14462:sta=15 6:9336:ap=30",
	[1623] = "3:14462:sta=15 6:9346:sp=18,heal=18",
	[1624] = "3:14462:sta=15 6:9318:heal=33",
	[1625] = "3:14462:sta=15 6:9336:ap=30",
	[1626] = "3:14462:sta=15 6:9336:ap=30",
	[1627] = "3:14462:sta=15 6:9336:ap=30",
	[1628] = "3:14462:sta=15 6:9336:ap=30",
	[1629] = "3:14462:sta=15 6:9318:heal=33",
	[1630] = "3:14462:sta=15 6:9318:heal=33",
	[1631] = "3:14462:sta=15 6:9346:sp=18,heal=18",
	[1632] = "3:14462:sta=15 6:9346:sp=18,heal=18",
	[1633] = "3:14462:sta=15 6:9346:sp=18,heal=18",
	[1634] = "3:14462:sta=15 6:9346:sp=18,heal=18",
	[1635] = "3:14462:sta=15 6:9318:heal=33",
	[1636] = "3:14462:sta=15 6:9318:heal=33",
	[1637] = "2:432639:hit=1 3:450012",
	[1638] = "2:21618:mp5=4 3:449921",
	[1639] = "2:436239:crit=1 3:449919",
	[1640] = "2:9121:str=10 3:449924 3:449926",
	[1641] = "2:432639:hit=1 3:449928",
	[1642] = "2:432639:hit=1 3:446169",
	[1643] = "2:21618:mp5=4 3:449929",
	[1644] = "2:21618:mp5=4 3:449930",
	[1645] = "2:9331:ap=20 3:449931",
	[1646] = "2:436239:crit=1 3:449933:crit@s=3 3:449935",
	[1647] = "2:9331:ap=20 3:450083 3:450403:crit@m=2",
	[1648] = "2:436239:crit=1 3:449933:crit@s=3",
	[1649] = "2:432639:hit=1 3:449970",
	[1650] = "2:432639:hit=1 3:449974",
	[1651] = "2:446233",
	[1652] = "3:9117:sta=10 6:9331:ap=20",
	[1653] = "3:9117:sta=10 6:9408:heal=22",
	[1654] = "3:9117:sta=10 6:9331:ap=20",
	[1655] = "3:9117:sta=10 6:9408:heal=22",
	[1656] = "3:9117:sta=10 6:9417:sp=12,heal=12",
	[1657] = "3:9117:sta=10 6:9331:ap=20",
	[1658] = "3:9117:sta=10 6:9408:heal=22",
	[1659] = "3:9117:sta=10 6:9417:sp=12,heal=12",
	[1660] = "3:9117:sta=10 6:9417:sp=12,heal=12",
	[1661] = "3:9117:sta=10 6:9408:heal=22",
	[1662] = "3:447284 5:447285 8:447286",
	[1663] = "3:447289 5:447291 8:447292",
	[1664] = "3:447295 5:447296 8:447294",
	[1665] = "3:14462:sta=15 6:9336:ap=30",
	[1666] = "2:29097:armor=200 4:450512:ap=40,sp=23,heal=44 6:450608 8:18679",
	[1667] = "2:18679 3:18378:mp5=8 4:450608 5:1302708 6:14047:sp=23,heal=23 6:30772:ap=40",
	[1668] = "2:29094:armor=200 4:30772:ap=40 6:450577 8:18679",
	[1669] = "2:18679 3:18378:mp5=8 4:450577 5:1302712 6:30772:ap=40",
	[1670] = "2:29091:armor=200 4:30777:sp=23,heal=23 6:450527 8:18679",
	[1671] = "2:18679 3:18378:mp5=8 4:450527 5:27867 6:14047:sp=23,heal=23",
	[1672] = "2:29093:armor=200 4:450516:ap=40,heal=32 6:450625 8:18679",
	[1673] = "2:18679 3:18378:mp5=8 4:450625 5:1302716 6:14047:sp=23,heal=23",
	[1674] = "2:14803:armor=200 4:30779:sp=23,heal=23 6:450576 8:18679",
	[1675] = "2:18679 3:18378:mp5=8 4:450576 5:27778 6:14047:sp=23,heal=23",
	[1676] = "2:18679 3:21347 4:27787 5:1302698 6:30771:ap=40",
	[1677] = "2:29096:armor=200 4:30771:ap=40 6:27787 8:18679",
	[1678] = "2:29095:armor=200 4:450517:ap=40,sp=23,heal=44 6:450626 8:18679",
	[1679] = "2:18679 3:18378:mp5=8 4:450626 5:1302718 6:14047:sp=23,heal=23",
	[1680] = "2:29090:armor=200 4:30778:sp=23,heal=23 6:450585 8:18679",
	[1681] = "2:18679 3:18378:mp5=8 4:450585 5:27780 6:14047:sp=23,heal=23",
	[1682] = "2:29092:armor=200 4:30770:ap=40 6:450587 8:18679",
	[1698] = "2:455852 4:455858:hit=3 6:455859",
	[1699] = "2:455864 4:455872 6:455873",
	[1700] = "2:456194 4:456222 6:456322",
	[1701] = "2:456325 4:456328 6:456332",
	[1702] = "2:456337 4:457324 6:456379",
	[1703] = "2:456389 4:456341 6:456394",
	[1704] = "2:456396 4:456398 6:456402",
	[1705] = "2:456404 4:456477 6:456481",
	[1706] = "2:456488 4:457323:crit=2 6:456492",
	[1707] = "2:456494 4:456489:crit=2 6:456533",
	[1708] = "2:456536:blockv=30 4:456538 6:456541",
	[1709] = "2:456545 4:456546:crit=2 6:456547",
	[1710] = "2:456548 4:457322:crit=2 6:457325",
	[1711] = "2:457329 4:457339 6:457344",
	[1712] = "2:457349 4:457440 6:457464",
	[1713] = "2:457475 4:457478 6:457494",
	[1714] = "2:457475 4:457520 6:457524",
	[1715] = "2:457475 4:457530:crit=2 6:457532",
	[1716] = "2:457540 4:457541 6:457544",
	[1717] = "2:457548 4:457549:crit=2 6:457553",
	[1718] = "2:457571 4:457572 6:457642",
	[1719] = "2:457645:blockv=30 4:457646 6:457651",
	[1720] = "2:457652 4:457697 6:457820",
	[1721] = "2:14467:sta=20 3:22738 6:14049:ap=40",
	[1722] = "2:14467:sta=20 3:23218 6:14049:ap=40",
	[1723] = "2:14467:sta=20 3:23218 6:14047:sp=23,heal=23",
	[1724] = "2:14467:sta=20 3:23218 6:467550:heal=44,sp=15",
	[1725] = "2:14467:sta=20 3:23158 6:14384:agi=20",
	[1726] = "2:14467:sta=20 3:459584 6:14049:ap=40",
	[1727] = "2:14467:sta=20 3:23025 6:14047:sp=23,heal=23",
	[1728] = "2:14467:sta=20 3:23044 6:14047:sp=23,heal=23",
	[1729] = "2:14467:sta=20 3:23044 6:467550:heal=44,sp=15",
	[1730] = "2:14467:sta=20 3:23048 6:14049:ap=40",
	[1731] = "2:14467:sta=20 3:22804 6:14049:ap=40",
	[1732] = "2:14467:sta=20 3:22804 6:14047:sp=23,heal=23",
	[1733] = "2:14467:sta=20 3:22804 6:467550:heal=44,sp=15",
	[1734] = "2:14467:sta=20 3:23047 6:14047:sp=23,heal=23",
	[1735] = "2:14467:sta=20 3:23218 6:14047:sp=23,heal=23",
	[1736] = "2:14467:sta=20 3:23218 6:467550:heal=44,sp=15",
	[1737] = "2:14467:sta=20 3:23218 6:14049:ap=40",
	[1738] = "2:14467:sta=20 3:459584 6:14049:ap=40",
	[1739] = "2:14467:sta=20 3:23158 6:14384:agi=20",
	[1740] = "2:14467:sta=20 3:23025 6:14047:sp=23,heal=23",
	[1741] = "2:14467:sta=20 3:23044 6:14047:sp=23,heal=23",
	[1742] = "2:14467:sta=20 3:23044 6:467550:heal=44,sp=15",
	[1743] = "2:14467:sta=20 3:23048 6:14049:ap=40",
	[1744] = "2:14467:sta=20 3:23302 6:14049:ap=40",
	[1745] = "2:14467:sta=20 3:23302 6:467550:heal=44,sp=15",
	[1746] = "2:14467:sta=20 3:23047 6:14047:sp=23,heal=23",
	[1747] = "2:14467:sta=20 3:22738 6:14049:ap=40",
	[1748] = "2:14047:sp=23,heal=23 4:23218 6:14467:sta=20",
	[1749] = "2:17371:heal=44 4:23218 6:14467:sta=20",
	[1750] = "2:14049:ap=40 4:23218 6:14467:sta=20",
	[1751] = "2:14049:ap=40 4:459584 6:14467:sta=20",
	[1752] = "2:14384:agi=20 4:23158 6:14467:sta=20",
	[1753] = "2:14047:sp=23,heal=23 4:23025 6:14467:sta=20",
	[1754] = "2:14047:sp=23,heal=23 4:23044 6:14467:sta=20",
	[1755] = "2:17371:heal=44 4:23044 6:14467:sta=20",
	[1756] = "2:14049:ap=40 4:23048 6:14467:sta=20",
	[1757] = "2:14047:sp=23,heal=23 4:22804 6:14467:sta=20",
	[1758] = "2:17371:heal=44 4:22804 6:14467:sta=20",
	[1759] = "2:14049:ap=40 4:22804 6:14467:sta=20",
	[1760] = "2:14047:sp=23,heal=23 4:23047 6:14467:sta=20",
	[1761] = "2:14049:ap=40 4:22738 6:14467:sta=20",
	[1762] = "2:14047:sp=23,heal=23 4:23218 6:14467:sta=20",
	[1763] = "2:17371:heal=44 4:23218 6:14467:sta=20",
	[1764] = "2:14049:ap=40 4:23218 6:14467:sta=20",
	[1765] = "2:14049:ap=40 4:459584 6:14467:sta=20",
	[1766] = "2:14384:agi=20 4:23158 6:14467:sta=20",
	[1767] = "2:14047:sp=23,heal=23 4:23025 6:14467:sta=20",
	[1768] = "2:14047:sp=23,heal=23 4:23044 6:14467:sta=20",
	[1769] = "2:17371:heal=44 4:23044 6:14467:sta=20",
	[1770] = "2:14049:ap=40 4:23048 6:14467:sta=20",
	[1774] = "2:14047:sp=23,heal=23 4:23047 6:14467:sta=20",
	[1775] = "2:14049:ap=40 4:22738 6:14467:sta=20",
	[1776] = "2:17371:heal=44 4:23302 6:14467:sta=20",
	[1777] = "2:14049:ap=40 4:23302 6:14467:sta=20",
	[1778] = "2:18679 3:21347 4:450587 5:1302721 6:14492:str=20",
	[1779] = "2:461267 3:461268",
	[1780] = "2:18036:heal=55 2:461697:sp=29 2:461698",
	[1781] = "2:432639:hit=1 3:436239:crit=1 4:461990",
	[1782] = "2:9764:armor=50 3:14590 3:14712 4:9417:sp=12,heal=12 5:17498 5:9106:int=10",
	[1783] = "2:17332 2:13385:def=7",
	[1784] = "2:14056:ap=50",
	[1785] = "2:27733 4:14803:armor=200 6:14047:sp=23,heal=23",
	[1786] = "2:7516:def=3 3:9764:armor=50 4:18686 5:13665:parry=1",
	[1787] = "2:7503:sta=5 3:7495:int=5 4:18686 5:14047:sp=23,heal=23",
	[1788] = "2:7516:def=3 3:9140:ap=10 4:18686 5:13665:parry=1",
	[1789] = "2:14590 3:9233",
	[1790] = "2:18675 3:14127:sp=28,heal=28",
	[1791] = "2:21625:mp5=3 3:21894",
	[1792] = "2:432639:hit=1 3:448324:crit=2 4:14590",
	[1793] = "2:14590 2:460230:hit=2",
	[1795] = "2:9396:sp=6,heal=6 2:432639:hit=1",
	[1796] = "2:467647:heal=33,sp=11",
	[1797] = "2:9336:ap=30",
	[1798] = "2:467743",
	[1799] = "2:13387:def=8",
	[1800] = "2:7523 2:468256",
	[1801] = "2:467077 4:467084 6:467090",
	[1802] = "2:467099 4:467203 6:467205",
	[1803] = "2:467207 4:467208 6:467211",
	[1804] = "2:467216 4:467221 6:467227",
	[1805] = "2:467235 4:467312 6:467326",
	[1806] = "2:467329 4:467333 6:467334",
	[1807] = "2:467387 4:467388 6:467399",
	[1808] = "2:467401 4:467405 6:467494",
	[1809] = "2:467506 4:467507 6:467513",
	[1810] = "2:467518 4:467526 6:467529",
	[1811] = "2:467531 4:467532 6:467536",
	[1812] = "2:467539 4:467544 6:467586",
	[1813] = "2:467604 4:467608 6:467624",
	[1814] = "2:467708 4:467737 6:467739",
	[1815] = "2:467746 4:467797 6:467803",
	[1816] = "2:467804 4:467809 6:467814",
	[1817] = "2:467818 4:467823 6:467863",
	[1818] = "2:467877 4:467879 6:467882",
	[1819] = "2:467889 4:467909 6:467916",
	[1820] = "2:467917 4:467983 6:467988",
	[1821] = "2:468028 4:468046 6:468061",
	[1822] = "2:468065 4:468067 6:468069",
	[1823] = "2:468072 4:468235 6:468236",
	[1824] = "2:468395:sp=12,heal=12 3:468415 5:468416",
	[1825] = "2:468407:ap=20 3:468417 5:468418",
	[1826] = "2:468397:frost=14 3:468425 5:468427",
	[1827] = "2:468401:holy=14 3:468428 5:468431",
	[1828] = "2:468398:heal=22,sp=7 3:468433 5:468434",
	[1829] = "2:468409:ap=20 3:468436:crit@m=5 5:468438",
	[1830] = "2:468411:def=7 3:468441:block=10 5:468445",
	[1831] = "2:468400:heal=12,sp=12 3:468446 5:468447",
	[1832] = "2:468412:def=7 3:468452 5:468453",
	[1835] = "2:1213159 4:1213160",
	[1836] = "2:1213164 4:1213167",
	[1837] = "2:1213188 4:1213196",
	[1838] = "2:1213171 4:1213174",
	[1839] = "2:1213306 4:1213246",
	[1840] = "2:1213307 4:1213309",
	[1841] = "2:1213318 4:1213319",
	[1842] = "2:1213312 4:1213314",
	[1843] = "2:1213349 4:1213353",
	[1844] = "2:1213410 4:1213413",
	[1845] = "2:1213397 4:1213406",
	[1846] = "2:1213624 4:1213631",
	[1847] = "2:1213675 4:1213705",
	[1848] = "2:1213713 4:1213714",
	[1849] = "2:1213754 4:1213759",
	[1850] = "2:1213810 4:1213894",
	[1851] = "2:1213900 4:1213902",
	[1852] = "2:1213930 4:1213937",
	[1853] = "2:1213910 4:1213918",
	[1854] = "2:1214085 4:1214087",
	[1855] = "2:1214091 4:1214095",
	[1856] = "2:1214159 4:1214163",
	[1857] = "2:1214160 4:1214162",
	[1858] = "3:1213201:exp=5",
	[1859] = "3:1213310",
	[1860] = "3:1213321",
	[1861] = "3:1213467",
	[1862] = "3:1213708",
	[1863] = "3:1213763",
	[1864] = "3:1213957",
	[1865] = "3:1214151",
	[1866] = "3:1214165",
	[1881] = "2:1219073",
	[1882] = "2:1219540:exp=2 4:1219543 6:1219544",
	[1883] = "2:1219481 4:1219483 6:1219486",
	[1884] = "2:1219474:exp=2 4:1219476 6:1219479",
	[1885] = "2:1219421 4:1219423 6:1219462",
	[1886] = "2:1219382 4:1219413 6:1219414",
	[1887] = "2:1219361 4:1219364 6:1219365",
	[1888] = "2:1219373 4:1219374 6:1219376",
	[1889] = "2:1219367 4:1219368 6:1219369",
	[1890] = "2:1219356:exp=2 4:1219358 6:1219359",
	[1891] = "2:1219260 4:1219286 6:1219293",
	[1892] = "2:1219230 4:1219233 6:1219238",
	[1893] = "2:1219242 4:1219244 6:1219250",
	[1894] = "2:1219205:exp=2 4:1219225 6:1219226",
	[1895] = "2:1219010 4:1219059 6:1219098",
	[1896] = "2:1219189 4:1219191 6:1219193",
	[1897] = "2:1218592 4:1218693 6:1218697",
	[1898] = "2:1218993 4:1218700 6:1218995",
	[1899] = "2:1218515 4:1218514 6:1218575",
	[1900] = "2:1218582 4:1218583 6:1218589",
	[1901] = "2:1218482:exp=2 4:1218507 6:1218509",
	[1902] = "2:1218423 4:1218427 6:1218429",
	[1903] = "2:1218476 4:1218477 6:1218478",
	[1904] = "2:1218443 4:1218444 6:1218445",
	[1905] = "3:1223336",
	[1906] = "3:1223336",
	[1907] = "3:1223336",
	[1908] = "3:1223336",
	[1909] = "3:1223336",
	[1910] = "3:1223336",
	[1911] = "3:1223336",
	[1912] = "3:1223336",
	[1913] = "3:1223336",
	[1914] = "2:1223336",
	[1915] = "2:1223336",
	[1916] = "2:1223336",
	[1917] = "3:1223336",
	[1918] = "3:1223336",
	[1932] = "2:1227231 4:1227232 6:1227234",
	[1933] = "2:1227237 4:1227242 6:1227245",
	[1934] = "2:1226843 4:1226869 6:1226871",
	[1935] = "2:1226874 4:1226882 6:1226956",
	[1936] = "2:1226340 4:1226359 6:1226365",
	[1937] = "2:1226132 4:1226137 6:1226138",
	[1938] = "2:1226585 4:1226591 6:1226595",
	[1939] = "2:1226499 4:1226565 6:1226501",
	[1940] = "2:1226460 4:1226462 6:1226463",
	[1941] = "2:1226452 4:1226454 6:1226459",
	[1942] = "2:1226467 4:1226477 6:1226479",
	[1943] = "2:1226423 4:1226446 6:1226432",
	[1944] = "2:1226407 4:1226415 6:1226378",
	[1945] = "2:1226109 4:1226116 6:1226119",
	[1946] = "2:1226092 4:1226103 6:1226108",
	[1947] = "2:1226032 4:1226040 6:1226044",
	[1948] = "2:1226121 4:1226125 6:1226126",
	[1949] = "2:1227153 4:1227159 6:1227164",
	[1950] = "2:1227093 4:1227099 6:1227111",
	[1951] = "2:1226984 4:1226986 6:1226997",
	[1952] = "2:1226961 4:1226977 6:1226978",
	[1953] = "2:1227214 4:1227204 6:1227228",
	[1954] = "2:1227175 4:1227186 6:1227196",
	[1955] = "2:1232184",
	[1956] = "2:1231556",
	[1959] = "2:1234318",
	[1963] = "2:1240571 4:1226462 6:1240573",
	[1968] = "2:14673 3:1252009:str=20 4:1302375 5:1252013:hit=2 6:21518:holy=29",
	[1972] = "3:1258496:spi=10 6:1258494:heal=22,sp=8",
	[2071] = "2:1294087",
	[2072] = "2:467550:heal=44,sp=15 4:23044 6:14467:sta=20",
	[2073] = "2:14467:sta=20 3:23044 6:467550:heal=44,sp=15",
	[2074] = "2:14467:sta=20 3:23044 6:467550:heal=44,sp=15",
	[2075] = "2:467550:heal=44,sp=15 4:23044 6:14467:sta=20",
	[2076] = "2:14467:sta=20 3:23218 6:467550:heal=44,sp=15",
	[2077] = "2:14467:sta=20 3:23218 6:467550:heal=44,sp=15",
	[2078] = "2:14467:sta=20 3:23218 6:14047:sp=23,heal=23",
	[2079] = "2:14467:sta=20 3:23218 6:14047:sp=23,heal=23",
	[2080] = "2:14047:sp=23,heal=23 4:23218 6:14467:sta=20",
	[2081] = "2:14047:sp=23,heal=23 4:23218 6:14467:sta=20",
	[2082] = "2:467550:heal=44,sp=15 4:23302 6:14467:sta=20",
	[2083] = "2:14467:sta=20 3:23302 6:467550:heal=44,sp=15",
	[2084] = "2:14047:sp=23,heal=23 4:23302 6:14467:sta=20",
	[2085] = "2:14467:sta=20 3:23302 6:14047:sp=23,heal=23",
	[2086] = "2:14047:sp=23,heal=23 4:23302 6:14467:sta=20",
	[2087] = "2:14467:sta=20 3:23302 6:14047:sp=23,heal=23",
	[2088] = "2:14049:ap=40 4:22804 6:14467:sta=20",
	[2089] = "2:14467:sta=20 3:22804 6:14049:ap=40",
	[2090] = "2:467550:heal=44,sp=15 4:22804 6:14467:sta=20",
	[2091] = "2:14467:sta=20 3:22804 6:467550:heal=44,sp=15",
	[2092] = "2:467550:heal=44,sp=15 4:22804 6:14467:sta=20",
	[2093] = "2:14467:sta=20 3:22804 6:467550:heal=44,sp=15",
	[2094] = "2:14047:sp=23,heal=23 4:22804 6:14467:sta=20",
	[2095] = "2:14467:sta=20 3:22804 6:14047:sp=23,heal=23",
	[2096] = "2:14047:sp=23,heal=23 4:22804 6:14467:sta=20",
	[2097] = "2:14467:sta=20 3:22804 6:14047:sp=23,heal=23",
	[2098] = "2:1300947:hit=1 3:1301013 4:1301079 4:1335846:heal=14,sp=14 5:1301488",
	[2099] = "2:1300956:hit=1 3:1301047 4:1301088 4:1335843:ap=24 5:1301708",
	[2100] = "2:1300966:hit=1 3:1301068 4:1301094 4:1335846:heal=14,sp=14 5:1301715",
	[2101] = "2:1300945:haste=1 3:1301012 4:1301078 4:1335843:ap=24 5:1301252",
	[2102] = "2:1300968:haste=1 3:1301069 4:1301095 4:1335843:ap=24 5:1301721",
	[2103] = "2:1300970:def=7 3:1301071 4:1301096:exp=1.2 5:1301722",
	[2104] = "2:1300954:spi=10 3:1301041 4:1301085:heal=26,sp=9 5:1301703",
	[2105] = "2:1300955:hit=1 3:1301045 4:1301087 4:1335846:heal=14,sp=14 5:1301706",
	[2106] = "2:1300951:haste=1 3:1301036 4:1301084 4:1335843:ap=24 5:1301702",
	[2107] = "2:1300948:spi=10 3:1301014 4:1301080:heal=26,sp=9 5:1301694",
	[2108] = "2:1300949:def=7 3:1301015 4:1301083:exp=1.2 5:1301697",
	[2109] = "2:1300960:spi=10 3:1301059 4:1301093:heal=26,sp=9 5:1301713",
	[2110] = "2:1300957:haste=1 3:1301051 4:1301090 4:1335843:ap=24 5:1301709",
	[2111] = "2:1300959:hit=1 3:1301053 4:1301092 4:1335846:heal=14,sp=14 5:1301711",
	[2112] = "2:1300943:spi=10 3:1301006 4:1301077:heal=26,sp=9 5:1301250",
	[2113] = "2:1300942:def=7 3:1301005 4:1301076:exp=1.2 5:1301249",
	[2114] = "2:1300940:hit=1 3:1300975 4:1301073 4:1335846:heal=14,sp=14 5:1301242",
	[2115] = "2:1300934:haste=1 3:1300999 4:1301075 4:1335843:ap=24 5:1301247",
	[2130] = "2:1315080 3:1330858",
	[2131] = "2:1317039 2:1317038:str=22",
	[2132] = "2:1318244",
	[2133] = "2:14668 3:9106:int=10 4:1321560 5:1321587",
	[2134] = "2:1324311 3:1324312:spi=10 4:1324318 5:1324323",
	[2135] = "2:1324287:armor=100 3:1324288:def=5 4:1324298 5:1324309",
	[2136] = "2:1324673 3:1324674:sta=15 4:1324675 5:1324684",
	[2138] = "3:9346:sp=18,heal=18 5:26175:pen=10 8:23545",
	[2139] = "3:23554 5:21741 8:23553",
	[2140] = "3:21973 5:21092:crit@s=2 8:23550",
	[2141] = "3:21874 5:21975 8:23582",
	[2142] = "3:23557 5:18382:crit@s=2 8:23556",
	[2143] = "3:21895 5:23572 8:23573",
	[2144] = "3:23560 5:21926 8:23566",
	[2145] = "3:23564 5:18384:crit@s=1 5:7597:crit@m=1 8:21747",
	[2146] = "3:23562:blockv=30 5:21838 8:23561",
}
-- END set bonuses
