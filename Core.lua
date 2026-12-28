-- Well Geared: what the character wears and carries, its spec, and the stats of any item.
--   ns.Me()            this character's saved entry (spec choice, bank as last seen)
--   ns.Player()        { class, level, spec (D.SPECS entry), auto (true = from talents) }
--   ns.Equipped()      [slot] = { link, id } for slots 1-18 (no shirt)
--   ns.Owned()         list of { link, id, where = "bag" | "bank", count } (equipment only)
--   ns.ItemStats(link) normalized stats { str = 10, hit = 1, ... } (nil while the item isn't loaded)
--   ns.Count(id)       how many of an item the character has (bags + bank)
local ADDON_NAME, ns = ...
do
	local GetMetadata = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
	local version = GetMetadata and GetMetadata(ADDON_NAME, "Version")
	-- nil when the .toc has no real version (then the window title shows the name alone)
	ns.VERSION = (version and version:find("^%d")) and version or nil
end
local D = ns.Data
local T = ns.T

local db, me, myKey
local bankOpen = false

----------------------------------------------------------------------------------------------------
-- helpers

local function Plain(v)
	if issecretvalue and issecretvalue(v) then return nil end
	return v
end
ns.Plain = Plain

local function Try(fn, ...)
	if type(fn) ~= "function" then return nil end
	local ok, a, b, c, d, e, f, g, h, i, j, k = pcall(fn, ...)
	if not ok then return nil end
	return a, b, c, d, e, f, g, h, i, j, k
end
ns.Try = Try

local GetInstant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
local GetInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local GetStats = (C_Item and C_Item.GetItemStats) or GetItemStats

-- id, equipLoc, icon, classID, subclassID (no cache needed)
function ns.Instant(item)
	local id, _, _, equipLoc, icon, classID, subclassID = Try(GetInstant, item)
	return Plain(id), Plain(equipLoc), Plain(icon), Plain(classID), Plain(subclassID)
end

-- name, link, quality, minLevel (the game's required level), itemLevel; nil until the game has the item.
-- Kept once known: the game drops items from its memory when many are looked up (the auction house search
-- looks up thousands), and then the lists kept changing from one redraw to the next (seen in game).
local infoCache = {}
ns.debug = { redraws = 0, arrived = 0, arrivedSkipped = 0 }
function ns.Info(item)
	local c = item and infoCache[item]
	if c then return c[1], c[2], c[3], c[4], c[5] end
	local name, link, quality, itemLevel, minLevel = Try(GetInfo, item)
	name, link, quality, minLevel, itemLevel = Plain(name), Plain(link), Plain(quality), Plain(minLevel), Plain(itemLevel)
	if name and item then infoCache[item] = { name, link, quality, minLevel, itemLevel } end
	return name, link, quality, minLevel, itemLevel
end

-- the level a gear item is really for: its required level, but at least its item level minus 10, because on
-- Forever many items come with no (or a level-1) requirement (seen in game: a level-6 druid was offered
-- Bonecrusher and Mark of Fordring). nil until the game has the item.
function ns.ReqLevel(item)
	local name, _, _, minLevel, itemLevel = ns.Info(item)
	if not name then return nil end
	return math.max(minLevel or 0, (itemLevel or 0) - 10, 1)
end

-- the character's standing with a faction: the game's id (5 Friendly ... 8 Exalted) and its label; nil when the
-- character hasn't met the faction
function ns.RepStanding(faction)
	if C_Reputation and C_Reputation.GetFactionDataByID then
		local d = Try(C_Reputation.GetFactionDataByID, faction)
		if type(d) == "table" and d.reaction then return Plain(d.reaction), _G["FACTION_STANDING_LABEL" .. tostring(d.reaction)] end
	end
	if GetFactionInfoByID then
		local name, _, standing = Try(GetFactionInfoByID, faction)
		if name and standing then return Plain(standing), _G["FACTION_STANDING_LABEL" .. tostring(standing)] end
	end
end

function ns.ItemID(link)
	if type(link) == "number" then return link end
	return tonumber(type(link) == "string" and link:match("item:(%d+)") or "")
end

-- the enchant of a link (0 / nil = none)
function ns.EnchantID(link)
	local e = type(link) == "string" and link:match("item:%d+:(%d*)")
	return tonumber(e or "") or 0
end

-- ask the game for items it doesn't know yet; GET_ITEM_INFO_RECEIVED redraws the window
local requested = {}
function ns.Request(id)
	if not id or requested[id] then return end
	requested[id] = true
	if C_Item and C_Item.RequestLoadItemDataByID then Try(C_Item.RequestLoadItemDataByID, id) else Try(GetInfo, id) end
end
function ns.Requested(id) return requested[id] end

----------------------------------------------------------------------------------------------------
-- stats: from the game's stat table, and from the item's "Equip:" lines for what the table leaves out
-- (old-style lines such as "Improves your chance to hit by 1%"). Each key keeps the larger of the two.

-- game stat key (ITEM_MOD_..._SHORT and others) -> our key; checked in this order, first match wins
local STAT_KEYS = {
	{ "RANGED_ATTACK_POWER", "rap" }, { "ATTACK_POWER", "ap" },
	{ "SPELL_HEALING", "heal" }, { "HEALING", "heal" }, { "SPELL_DAMAGE", "sp" }, { "SPELL_POWER", "sp" },
	{ "SHADOW_DAMAGE", "shadow" }, { "FIRE_DAMAGE", "fire" }, { "FROST_DAMAGE", "frost" }, { "ARCANE_DAMAGE", "arcane" },
	{ "NATURE_DAMAGE", "nature" }, { "HOLY_DAMAGE", "holy" },
	{ "SPELL_PENETRATION", "pen" }, { "DAMAGE_PER_SECOND", "dps" },
	{ "STRENGTH", "str" }, { "AGILITY", "agi" }, { "STAMINA", "sta" }, { "INTELLECT", "int" }, { "SPIRIT", "spi" },
	{ "EXPERTISE", "exp" }, { "HASTE", "haste" }, { "CRIT", "crit" }, { "HIT", "hit" },
	{ "DEFENSE", "def" }, { "DODGE", "dodge" }, { "PARRY", "parry" }, { "BLOCK_VALUE", "blockv" }, { "BLOCK", "block" },
	{ "MANA_REGENERATION", "mp5" }, { "POWER_REGEN0", "mp5" }, { "RESISTANCE0", "armor" },
}
local function StatKey(k)
	k = tostring(k):upper()
	for _, m in ipairs(STAT_KEYS) do
		if k:find(m[1], 1, true) then return m[2] end
	end
end

-- "Equip:" lines in English and Portuguese. Percent stats look for a %; the rest take the first number.
-- ("Use:" lines are left out: a trinket's 20 s effect isn't a stat)
local EQUIP_PREFIX = { "^equip" }
-- (crit before hit: "critical hit chance", "chance de acerto crítico")
local PERCENT_WORDS = {
	{ "crit", { "critical", "crítico", "critico" } },
	{ "hit", { "chance to hit", "hit chance", "chance de acert", "probabilidade de acert", "taxa de acert" } },
	{ "dodge", { "dodge", "esquiv" } },
	{ "parry", { "parry", "apar" } },
	{ "block", { "chance to block", "block chance", "chance de bloque" } },
	{ "haste", { "haste", "attack and casting speed", "aceleração", "velocidade de ataque" } },
	{ "exp", { "expertise", "perícia", "pericia" } },
}
local FLAT_WORDS = {
	{ "heal", { "healing done by spells", "healing spells", "cura realizada", "cura feita", "de cura" }, { "damage", "dano" } },
	{ "sp", { "damage and healing", "dano e cura", "dano e a cura", "dano causado e a cura", "spell damage", "dano mágico", "dano de feitiços" } },
	{ "shadow", { "shadow spells", "shadow damage", "dano de sombra", "feitiços de sombra" } },
	{ "fire", { "fire spells", "fire damage", "dano de fogo", "feitiços de fogo" } },
	{ "frost", { "frost spells", "frost damage", "dano de gelo", "feitiços de gelo" } },
	{ "arcane", { "arcane spells", "arcane damage", "dano arcano", "feitiços arcanos" } },
	{ "nature", { "nature spells", "nature damage", "dano de natureza", "feitiços de natureza" } },
	{ "holy", { "holy spells", "holy damage", "dano sagrado", "feitiços sagrados" } },
	{ "rap", { "ranged attack power", "poder de ataque à distância" } },
	{ "ap", { "attack power", "poder de ataque" } },
	{ "mp5", { "mana per 5", "mana every 5", "mana a cada 5" } },
	{ "blockv", { "block value", "valor de bloqueio" } },
	{ "pen", { "spell resistances", "resistências mágicas", "penetra" } },
	{ "def", { "defense", "defesa" } },
}
local function Has(s, words)
	for _, w in ipairs(words) do if s:find(w, 1, true) then return true end end
	return false
end
-- lines with a stat's words that aren't the wearer's stat: what is done to the wearer (seen in game: a cloak's "reduces
-- by 5% the chance of Charm effects to hit you" counted as 5% hit), the pet's, crit damage, and what only works
-- against some enemies
local NOT_MINE = { "hit you", "strike you", "strikes you", "hits you", "against you", "on you", "attacker", "struck", "be hit", "be crit",
	"em você", "contra você", "atacante", "atingir você", "ser atingid", "for atingid", "ser alvo de acerto",
	"# pet", "pet's", "ajudante", "mascote", "critical strike damage", "critical damage", "dano crítico",
	"when fighting", "against undead", "against demons", "ao lutar", "ao enfrentar", "contra mortos", "contra demônios" }
local LESS = { "redu", "decreas", "diminui" } -- "reduces", "reduz"
local AVOIDED = { "dodge", "parr", "esquiv", "apar" }

local function ParseLine(s, out)
	s = s:lower()
	local equip = false
	for _, p in ipairs(EQUIP_PREFIX) do if s:find(p) then equip = true end end
	-- a white "+1% Critical Strike" style line counts like an Equip line
	if not equip and s:find("^%+%d[%d%.,]*%s*%%") then equip = true end
	if not equip then
		-- the white "+7 Defense" style lines and weapon damage per second
		local dps = s:match("%(([%d%.,]+) damage per second%)") or s:match("%(([%d%.,]+) de dano por segundo%)")
		if dps then out.dps = math.max(out.dps or 0, tonumber((dps:gsub(",", "."))) or 0) end
		return
	end
	if Has(s:gsub("your", "#"), NOT_MINE) then return end -- ("on you" isn't "on your")
	local pct = s:match("([%d]+[%.,]?%d*)%s*%%")
	if pct then
		pct = tonumber((pct:gsub(",", ".")))
		local white = s:sub(1, 1) == "+"
		-- "2% chance to..." is an effect that may happen, not a stat
		if not white and (s:find("%%%s*chance") or s:find("%%%s*de chance") or s:find("%%%s*de probabilidade")) then return end
		-- a reduction: of the attacks dodged or parried, it is expertise; of anything else, not one of these stats
		if Has(s, LESS) then
			if Has(s, AVOIDED) then out.exp = math.max(out.exp or 0, pct) end
			return
		end
		if white and s:find("acerto", 1, true) and not s:find("crític", 1, true) then out.hit = math.max(out.hit or 0, pct) return end
		for _, m in ipairs(PERCENT_WORDS) do
			if Has(s, m[2]) then out[m[1]] = math.max(out[m[1]] or 0, pct) return end
		end
		return
	end
	local n = tonumber(s:match("(%d+)") or "")
	if not n then return end
	for _, m in ipairs(FLAT_WORDS) do
		if Has(s, m[2]) and not (m[3] and Has(s, m[3])) then out[m[1]] = math.max(out[m[1]] or 0, n) return end
	end
end

local function TooltipStats(link)
	local out = {}
	local info = C_TooltipInfo and Try(C_TooltipInfo.GetHyperlink, link)
	if type(info) ~= "table" or type(info.lines) ~= "table" then return out, false end
	for _, line in ipairs(info.lines) do
		local s = Plain(line.leftText)
		if type(s) == "string" and s ~= "" then ParseLine(s, out) end
	end
	return out, #info.lines > 0
end
ns.TooltipStats = TooltipStats

local statCache = {}
-- the cache key: the item number, or the item string without the name (a link's name is empty while the game
-- has the item out of its memory, and a worn item then lost its stats for a moment: seen in game, a gun showed
-- up as an upgrade during the auction house search and went away)
local function CacheKey(link)
	if type(link) ~= "string" then return link end
	return link:match("item:[%-%d:]+") or link
end
function ns.ItemStats(link)
	if not link then return nil end
	local cached = statCache[CacheKey(link)]
	if cached then return cached end
	local asked = link
	local id = ns.ItemID(link)
	if type(link) == "number" then
		local _, l = ns.Info(link)
		if not l then ns.Request(link) return nil end
		link = l
	end
	local raw = Try(GetStats, link)
	local fromTip, loaded = TooltipStats(link)
	if type(raw) ~= "table" and not loaded then ns.Request(id) return nil end
	local s = {}
	for k, v in pairs(type(raw) == "table" and raw or {}) do
		local key = StatKey(k)
		v = tonumber(Plain(v))
		if key and v then s[key] = (s[key] or 0) + v end
	end
	-- percent stats (hit, crit, haste...): the item's own text wins. The game's table may hold them as
	-- points (rating), e.g. 14 for a "1% crit" item; a table-only value above 5% is such a number, whose
	-- conversion isn't known: left out (/wellgeared stats shows it)
	for k, v in pairs(fromTip) do
		if D.PERCENT[k] then s[k] = v
		elseif (s[k] or 0) < v then s[k] = v end
	end
	for k in pairs(D.PERCENT) do
		if s[k] and not fromTip[k] and s[k] > 5 then s[k] = nil end
	end
	-- an item with "damage and healing" heals as much as it hurts
	if (s.sp or 0) > 0 then s.heal = math.max(s.heal or 0, s.sp) end
	-- kept only once the item's text is in: before that the Equip lines (hit, crit) may be missing
	-- under the number too: the lists ask by number, and an item read again while the game has dropped it from
	-- its memory (the auction house search looks up thousands) came back empty, so the lists kept changing
	if loaded then statCache[CacheKey(link)], statCache[CacheKey(asked)] = s, s end
	return s
end

function ns.ForgetStats() statCache = {} end

----------------------------------------------------------------------------------------------------
-- the character: class, level, spec

-- points per tree the way the game's own talent window counts them on Forever (each tree is a group of the talent
-- config, with what was spent in it); nil when this client doesn't have it or the talents aren't in yet. The older
-- functions answer 0 for every tree there (seen in game: a Protection Warrior taken for Arms).
local function ActiveConfig()
	local spec = C_SpecializationInfo
	local config = C_ClassTalents and C_ClassTalents.GetActiveConfigID and Try(C_ClassTalents.GetActiveConfigID)
	if not config and spec and spec.GetActiveSpecGroup and spec.GetCombatConfigIDForSpecGroup then
		local group = Try(spec.GetActiveSpecGroup)
		config = group and Try(spec.GetCombatConfigIDForSpecGroup, group)
	end
	return config
end
local function TraitPoints()
	local traits = C_Traits
	if not (traits and traits.GetConfigInfo and traits.GetGroupDisplayInfoByTreeID and traits.GetGroupCurrencyInfo) then return nil end
	local config = ActiveConfig()
	local info = config and Try(traits.GetConfigInfo, config)
	local tree = type(info) == "table" and type(info.treeIDs) == "table" and info.treeIDs[1]
	local shown = tree and Try(traits.GetGroupDisplayInfoByTreeID, tree)
	if type(shown) ~= "table" or #shown < 3 then return nil end
	local ids = {}
	for i, d in ipairs(shown) do ids[i] = d.groupID end
	local groups = Try(traits.GetGroupCurrencyInfo, config, ids)
	if type(groups) ~= "table" then return nil end
	local spent = {}
	for _, g in ipairs(groups) do
		local c = g.currencyInfos and g.currencyInfos[1]
		spent[g.traitNodeGroupID] = c and tonumber(Plain(c.spent)) or 0
	end
	return { spent[ids[1]] or 0, spent[ids[2]] or 0, spent[ids[3]] or 0 }
end

local function TalentPoints()
	local points = TraitPoints()
	if points then return points end
	points = {}
	for i = 1, 3 do
		local n
		if C_SpecializationInfo and C_SpecializationInfo.GetSpecializationInfo then
			n = select(7, Try(C_SpecializationInfo.GetSpecializationInfo, i))
		end
		if n == nil and GetTalentTabInfo then
			-- old form: name, icon, pointsSpent; the shim: id, name, description, icon, pointsSpent
			local a, b, c, d, e = Try(GetTalentTabInfo, i)
			if type(e) == "number" then n = e elseif type(c) == "number" then n = c end
		end
		points[i] = tonumber(Plain(n)) or 0
	end
	return points
end
ns.TalentPoints = TalentPoints

-- what the character's own talents give the spec (D.HIT_TALENTS): hit, off hand hit, Defense. Each is nil when the
-- class has no such talent, and all of them when it isn't known: another class, a client without these functions, or a
-- spec chosen by hand that isn't the one the points are in
local hitTalents = {}
local function TalentStats(class, spec, points)
	local list, traits = D.HIT_TALENTS[class], C_Traits
	local most = math.max(points[1], points[2], points[3])
	if not list or not spec or most == 0 or points[spec.tree or 0] ~= most then return nil end
	if not (traits and traits.GetTreeNodes and traits.GetNodeInfo and traits.GetEntryInfo and traits.GetDefinitionInfo) then return nil end
	if not hitTalents.ranks then
		local config = ActiveConfig()
		local info = config and Try(traits.GetConfigInfo, config)
		local tree = type(info) == "table" and type(info.treeIDs) == "table" and info.treeIDs[1]
		local nodes = tree and Try(traits.GetTreeNodes, tree)
		if type(nodes) ~= "table" then return nil end
		local ranks, known = {}, false
		for _, node in ipairs(nodes) do
			local n = Try(traits.GetNodeInfo, config, node)
			for _, entry in ipairs(type(n) == "table" and n.entryIDs or {}) do
				local e = Try(traits.GetEntryInfo, config, entry)
				local d = type(e) == "table" and e.definitionID and Try(traits.GetDefinitionInfo, e.definitionID)
				local spell = type(d) == "table" and Plain(d.spellID)
				if spell and list[spell] then
					known = true
					ranks[spell] = tonumber(Plain(n.activeRank)) or 0
				end
			end
		end
		if not known then return nil end
		hitTalents.ranks = ranks
	end
	local hit, off, def
	for spell, t in pairs(list) do
		if not t.spec or t.spec == spec.key then
			local rank = hitTalents.ranks[spell] or 0
			if t.per then hit = (hit or 0) + rank * t.per end
			if t.off then off = t.off[math.min(rank, #t.off)] or 0 end
			if t.def then def = rank * t.def end
		end
	end
	return hit, off, def
end

local function SpecByKey(class, key)
	for _, s in ipairs(D.SPECS[class] or {}) do
		if s.key == key then return s end
	end
end
ns.SpecByKey = SpecByKey

function ns.AutoSpec(class)
	local points = TalentPoints()
	local best, most = nil, 0
	for i = 1, 3 do
		if points[i] > most then best, most = i, points[i] end
	end
	if best then
		for _, s in ipairs(D.SPECS[class] or {}) do
			if s.tree == best then return s, points end
		end
	end
	return SpecByKey(class, D.DEFAULT_SPEC[class]), points
end

function ns.Player()
	local _, class = UnitClass("player")
	local level = UnitLevel("player") or 1
	local spec, auto = nil, true
	if me and me.spec then
		spec = SpecByKey(class, me.spec)
		auto = spec == nil
	end
	local points
	if not spec then spec, points = ns.AutoSpec(class) end
	if spec and spec.role == "tank" and me and me.tankDps then spec = D.TANK_DPS[spec.key] or spec end
	points = points or TalentPoints()
	local talentHit, talentOff, talentDef = TalentStats(class, spec, points)
	return { class = class, level = level, spec = spec, auto = auto, points = points,
		talentHit = talentHit, talentOff = talentOff, talentDef = talentDef,
		outside = ns.RaidChoice(class, level) and me and me.noRaid or nil,
		faction = UnitFactionGroup and UnitFactionGroup("player") or nil }
end

-- a tank with damage stats (Score.lua, D.TANK_DPS): a box in the window, kept per character
function ns.TankDps() return me and me.tankDps or false end
function ns.SetTankDps(on)
	if not me then return end
	me.tankDps = on and true or nil
	if ns.OnDataChanged then ns.OnDataChanged() end
end

-- raid gear or not (D.OUTSIDE): a box in the window at level 60, kept per character; on until it is turned off
function ns.RaidChoice(class, level) return level >= 60 and D.OUTSIDE.classes[class] or false end
function ns.SetRaid(on)
	if not me then return end
	me.noRaid = not on or nil
	if ns.OnDataChanged then ns.OnDataChanged() end
end

function ns.SetSpec(key)
	if not me then return end
	me.spec = key
	if ns.OnDataChanged then ns.OnDataChanged() end
end

----------------------------------------------------------------------------------------------------
-- equipment, bags, bank

ns.SLOTS = { 1, 2, 3, 15, 5, 9, 10, 6, 7, 8, 11, 12, 13, 14, 16, 17, 18 }

function ns.Equipped()
	local out = {}
	for _, slot in ipairs(ns.SLOTS) do
		local link = Plain(GetInventoryItemLink("player", slot))
		if link then out[slot] = { link = link, id = ns.ItemID(link) } end
	end
	return out
end

-- only what can be worn: armor (4) and weapons (2), plus anything with a slot
local function Wearable(link)
	local _, equipLoc, _, classID = ns.Instant(link)
	return equipLoc and equipLoc ~= "" and equipLoc ~= "INVTYPE_BAG" and equipLoc ~= "INVTYPE_AMMO"
		and equipLoc ~= "INVTYPE_QUIVER" and equipLoc ~= "INVTYPE_BODY" and equipLoc ~= "INVTYPE_TABARD"
		and (classID == 2 or classID == 4)
end

-- items[i] = { link, id, count } of the given bags, every item (consumables included); gear = wearable only
local function ScanBags(bagIDs)
	local gear, counts = {}, {}
	local CC = C_Container
	if not CC then return gear, counts end
	for _, bag in ipairs(bagIDs) do
		local slots = Try(CC.GetContainerNumSlots, bag) or 0
		for slot = 1, slots do
			local info = Try(CC.GetContainerItemInfo, bag, slot)
			local id = info and Plain(info.itemID)
			if id then
				local n = Plain(info.stackCount) or 1
				counts[id] = (counts[id] or 0) + n
				local link = Plain(info.hyperlink)
				if link and Wearable(link) then gear[#gear + 1] = { link = link, id = id, count = n } end
			end
		end
	end
	return gear, counts
end

function ns.BankBagIDs()
	local ids = {}
	local charType = Enum and Enum.BankType and Enum.BankType.Character
	if C_Bank and C_Bank.FetchPurchasedBankTabData and charType then
		local tabs = Try(C_Bank.FetchPurchasedBankTabData, charType)
		if type(tabs) == "table" then
			for _, tab in ipairs(tabs) do if tab.ID then ids[#ids + 1] = tab.ID end end
		end
	end
	if #ids == 0 then for id = 6, 14 do ids[#ids + 1] = id end end
	-- the old bank's main container, when the client still has it
	table.insert(ids, 1, -1)
	return ids
end

local bagGear, bagCounts = {}, {}
local function ScanCharacter()
	if not me then return end
	local bags = {}
	for b = 0, (NUM_BAG_SLOTS or 4) do bags[#bags + 1] = b end
	bagGear, bagCounts = ScanBags(bags)
	me.level = UnitLevel("player")
	me.updated = time()
end
ns.ScanCharacter = ScanCharacter

local function ScanBank()
	if not me or not bankOpen then return end
	local gear, counts = ScanBags(ns.BankBagIDs())
	me.bank = { gear = gear, counts = counts, t = time() }
end

function ns.Owned()
	local out = {}
	for _, g in ipairs(bagGear) do out[#out + 1] = { link = g.link, id = g.id, count = g.count, where = "bag" } end
	for _, g in ipairs(me and me.bank and me.bank.gear or {}) do out[#out + 1] = { link = g.link, id = g.id, count = g.count, where = "bank" } end
	return out
end

function ns.Count(id)
	local bag = bagCounts[id] or 0
	local bank = (me and me.bank and me.bank.counts and me.bank.counts[id]) or 0
	return bag + bank, bank
end

function ns.BankSeen() return me and me.bank and me.bank.t end

----------------------------------------------------------------------------------------------------
-- events

function ns.DB() return db end
function ns.Me() return me, myKey end

local readyCallbacks = {}
function ns.OnReady(fn) readyCallbacks[#readyCallbacks + 1] = fn end

local pending = false
local function ScheduleScan(delay)
	if pending then return end
	pending = true
	C_Timer.After(delay or 0.5, function()
		pending = false
		hitTalents.ranks = nil
		ScanCharacter()
		if bankOpen then ScanBank() end
		if ns.OnDataChanged then ns.OnDataChanged() end
	end)
end
ns.ScheduleScan = ScheduleScan

-- items arriving from the server: one redraw for many. Only a redraw: the stats already read stay (ns.ItemStats
-- keeps only complete ones), so the lists don't flicker while the items keep coming. Items asked for only by
-- the auction house search (thousands) don't redraw: that search redraws once when it is done.
-- Each item redraws once at most, and only when it really arrived: the game also answers for items it can't
-- send, and every redraw asking again for those would make a loop.
local itemPending = false
local arrived = {}
local function ItemArrived(id, success)
	ns.debug.arrived = ns.debug.arrived + 1
	if id and (success == false or arrived[id]) then ns.debug.arrivedSkipped = ns.debug.arrivedSkipped + 1 return end
	if id then arrived[id] = true end
	if ns.AuctionOnly and ns.AuctionOnly(id) then ns.debug.arrivedSkipped = ns.debug.arrivedSkipped + 1 return end
	if itemPending then return end
	itemPending = true
	C_Timer.After(0.4, function()
		itemPending = false
		if ns.Refresh then ns.Refresh() end
	end)
end

-- the character's entry: by GUID, because two characters can have the same first name and the realm's name is empty on
-- Forever (seen in game: two of them shared the spec and the bank). Up to 1.4.5 the key was "name-realm": that entry goes
-- to the character of that name whose level is the one it had; another one starts clean and leaves it there.
local function FindCharacter()
	local old = (Plain(UnitName("player")) or "?") .. "-" .. (GetRealmName() or "")
	myKey = Plain(UnitGUID("player")) or old
	local entry = db.chars[old]
	if not db.chars[myKey] and entry and (entry.level or 0) == (UnitLevel("player") or 0) then
		db.chars[myKey], db.chars[old] = entry, nil
	end
	db.chars[myKey] = db.chars[myKey] or {}
	me = db.chars[myKey]
end

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(self, event, arg1, arg2)
	if event == "ADDON_LOADED" then
		if arg1 ~= ADDON_NAME then return end
		WellGearedDB = WellGearedDB or {}
		db = WellGearedDB
		db.chars = db.chars or {}
		db.settings = db.settings or {}
		if db.settings.lang ~= "pt" and db.settings.lang ~= "en" then db.settings.lang = nil end
		ns.lang = db.settings.lang or ns.ClientLanguage()
		ns.ApplyLanguage(D)
		for _, e in ipairs({
			"PLAYER_ENTERING_WORLD", "PLAYER_LEVEL_UP", "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED",
			"BANKFRAME_OPENED", "BANKFRAME_CLOSED", "PLAYERBANKSLOTS_CHANGED", "GET_ITEM_INFO_RECEIVED",
			"CHARACTER_POINTS_CHANGED", "PLAYER_TALENT_UPDATE", "ACTIVE_TALENT_GROUP_CHANGED",
			"TRAIT_CONFIG_UPDATED", "ACTIVE_COMBAT_CONFIG_CHANGED",
		}) do
			pcall(self.RegisterEvent, self, e)
		end
		self:UnregisterEvent("ADDON_LOADED")
		for _, fn in ipairs(readyCallbacks) do pcall(fn) end
	elseif event == "PLAYER_LOGIN" then
		if db then FindCharacter() end
	elseif event == "GET_ITEM_INFO_RECEIVED" then
		ItemArrived(arg1, arg2)
	elseif event == "BANKFRAME_OPENED" then
		bankOpen = true
		C_Timer.After(0.5, function() ScanBank() if ns.OnDataChanged then ns.OnDataChanged() end end)
	elseif event == "BANKFRAME_CLOSED" then
		pcall(ScanBank)
		bankOpen = false
	elseif event == "PLAYER_EQUIPMENT_CHANGED" then
		ScheduleScan(0.2)
	else
		ScheduleScan()
	end
end)

-- one line for the chat: what the addon thinks this character is
function ns.Describe()
	local p = ns.Player()
	local pts = p.points or {}
	return string.format(T("%s nível %d, %s (%s) · talentos %d/%d/%d", "%s level %d, %s (%s) · talents %d/%d/%d"),
		p.class or "?", p.level, p.spec and p.spec.name or "?", p.auto and T("automático", "automatic") or T("escolhido", "chosen"),
		pts[1] or 0, pts[2] or 0, pts[3] or 0)
end
