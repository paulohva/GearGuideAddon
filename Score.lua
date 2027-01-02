-- Well Geared: how good an item is for the chosen spec, and the lists behind each tab.
-- The value of a set of gear is sum(stat * weight) over all slots, with hit (and Defense for tanks) counted
-- at full weight only up to the cap; above it a stat is worth weight * after (Data.lua, D.SPECS).
-- An item's gain = value(gear with the item) - value(gear now), set bonuses lost and gained included (end of this file).
-- Enchants don't count (the game's stat
-- table leaves them out), so a swap may lose the old item's enchant: the window says so.
local _, ns = ...
local D = ns.Data
local T = ns.T

-- tanks with damage stats (a box in the window, asked in game: a Protection warrior with Fury's stats): the tank's
-- spec with the damage spec's weights, lists, enchants and consumables, still with a shield where the tank has one.
-- D.TANK_DPS[tank spec key] = the spec to use instead; its own key ("protwar_dps") has its row in every table.
D.TANK_DPS = {}
for tankKey, dpsKey in pairs({ protwar = "fury", protpal = "ret", bear = "cat" }) do
	local tank, dps
	for _, specs in pairs(D.SPECS) do
		for _, s in ipairs(specs) do
			if s.key == tankKey then tank = s elseif s.key == dpsKey then dps = s end
		end
	end
	local spec, key = {}, tankKey .. "_dps"
	for k, v in pairs(dps) do spec[k] = v end
	spec.key, spec.name, spec.role, spec.tree = key, tank.name, tank.role, tank.tree
	spec.shield, spec.minArmor, spec.dualWield, spec.statsOf = tank.shield, tank.minArmor, nil, dps.name
	D.TANK_DPS[tankKey] = spec
	D.OUTSIDE.order[key] = D.OUTSIDE.order[dpsKey]
	for _, t in ipairs({ "LEVEL_W", "LEVEL_ORDER", "STAT_ORDER", "CONS_NEEDS", "CONS_REC_LEVEL", "CONS_REC_RAID" }) do D[t][key] = D[t][dpsKey] end
	-- both specs' items; the two-handed list stays out
	local lists = {}
	for _, from in ipairs({ dpsKey, tankKey }) do
		for set, ids in pairs(D.BIS[from] or {}) do
			if set ~= "alt" and set ~= "def" then
				local out, have = lists[set] or {}, {}
				for _, id in ipairs(out) do have[id] = true end
				for _, id in ipairs(ids) do if not have[id] then out[#out + 1] = id end end
				lists[set] = out
			end
		end
	end
	D.BIS[key] = lists
	-- the damage spec's enchants, and the tank's for the shield
	local ench, low = {}, {}
	for _, e in ipairs(D.ENCHANTS[dpsKey] or {}) do ench[#ench + 1] = e end
	for k, v in pairs(D.ENCH_LOW[dpsKey] or {}) do low[k] = v end
	if tank.shield then
		for _, e in ipairs(D.ENCHANTS[tankKey] or {}) do if e[1] == "shield" then ench[#ench + 1] = e end end
		low.shield = D.ENCH_LOW[tankKey] and D.ENCH_LOW[tankKey].shield
	end
	D.ENCHANTS[key], D.ENCH_LOW[key] = ench, low
end

-- the reputation items' ids were checked one by one with their requirement (Reps.lua)
for id in pairs(D.REP_NEED or {}) do
	if D.ITEMS[id] then D.ITEMS[id].unverified = nil end
end

-- the slots an item can go to
local LOC = {
	INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 }, INVTYPE_CHEST = { 5 }, INVTYPE_ROBE = { 5 },
	INVTYPE_WAIST = { 6 }, INVTYPE_LEGS = { 7 }, INVTYPE_FEET = { 8 }, INVTYPE_WRIST = { 9 }, INVTYPE_HAND = { 10 },
	INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 }, INVTYPE_CLOAK = { 15 },
	INVTYPE_WEAPON = { 16, 17 }, INVTYPE_2HWEAPON = { 16 }, INVTYPE_WEAPONMAINHAND = { 16 }, INVTYPE_WEAPONOFFHAND = { 17 },
	INVTYPE_SHIELD = { 17 }, INVTYPE_HOLDABLE = { 17 },
	INVTYPE_RANGED = { 18 }, INVTYPE_RANGEDRIGHT = { 18 }, INVTYPE_THROWN = { 18 }, INVTYPE_RELIC = { 18 },
}
ns.LOC = LOC

function ns.SlotName(slot)
	local names = {
		[1] = T("Cabeça", "Head"), [2] = T("Pescoço", "Neck"), [3] = T("Ombros", "Shoulders"), [15] = T("Costas", "Back"),
		[5] = T("Peito", "Chest"), [9] = T("Pulsos", "Wrists"), [10] = T("Mãos", "Hands"), [6] = T("Cintura", "Waist"),
		[7] = T("Pernas", "Legs"), [8] = T("Pés", "Feet"), [11] = T("Anel", "Ring"), [12] = T("Anel", "Ring"),
		[13] = T("Berloque", "Trinket"), [14] = T("Berloque", "Trinket"), [16] = T("Mão principal", "Main hand"),
		[17] = T("Mão secundária", "Off hand"), [18] = T("À distância / relíquia", "Ranged / relic"),
	}
	return names[slot] or "?"
end

-- numbers the Brazilian way in Portuguese: 1,5
function ns.Num(v)
	local s = (math.abs(v - math.floor(v + 0.5)) < 0.05) and tostring(math.floor(v + 0.5)) or string.format("%.1f", v)
	if ns.lang ~= "en" then s = s:gsub("%.", ",") end
	return s
end

----------------------------------------------------------------------------------------------------
-- who can wear what

local function DualWield(p)
	if CanDualWield then
		local ok, v = pcall(CanDualWield)
		if ok and v ~= nil then return ns.Plain(v) and true or false end
	end
	local prof = D.PROFICIENCY[p.class]
	return prof and prof.dualWield and p.level >= 10 or false
end
ns.DualWield = DualWield

-- true, or false + why ("type" | "level", level)
-- ahead: armor the character learns up to that many levels from now counts too (plate at 40, at level 36 with 5
-- ahead); then the third value is the level it is learned at
function ns.CanWear(p, item, ignoreLevel, ahead)
	local learned
	local _, loc, _, classID, sub = ns.Instant(item)
	if not loc or not LOC[loc] then return false, "type" end
	local prof = D.PROFICIENCY[p.class]
	if not prof then return false, "type" end
	if classID == 4 then
		if loc == "INVTYPE_CLOAK" or sub == 0 then
			-- cloaks, jewelry, trinkets, held in off hand
		elseif sub == 6 then
			if not prof.shield then return false, "type" end
		elseif sub and sub >= 7 and sub <= 11 then
			if prof.relic ~= sub then return false, "type" end
		else
			local at = prof.armor[sub or -1]
			if not at then return false, "type" end
			if p.level + (ahead or 0) < at then return false, "level", at end
			if p.level < at then learned = at end
		end
	elseif classID == 2 then
		if not (prof.weapons[sub or -1]) then return false, "type" end
		if loc == "INVTYPE_WEAPONOFFHAND" and not DualWield(p) then return false, "type" end
	else
		return false, "type"
	end
	if not ignoreLevel then
		local minLevel = ns.ReqLevel(item)
		if minLevel and minLevel > p.level then return false, "level", minLevel end
	end
	return true, nil, learned
end

----------------------------------------------------------------------------------------------------
-- value of a set

-- the cap of a stat for this character (p from ns.Player): only at 60, for raid bosses
local function Cap(p, key)
	local c = p.level >= 60 and p.spec.caps and p.spec.caps[key]
	if not c then return nil end
	-- hit: what the enemy asks for less what the character's own talents give, when they are known (ns.Player)
	if key == "hit" then
		local goal = ns.HitGoal(p)
		return math.max(0, p.talentHit and goal - p.talentHit or c.cap - (c.base - goal)), c.after
	end
	if key == "def" then
		local cap = p.outside and math.min(c.cap, D.OUTSIDE.def) or c.cap
		-- fewer points in the talent than the usual build: the gear has to give the rest
		return p.talentDef and c.talents and cap + c.talents - p.talentDef or cap, c.after
	end
	return c.cap, c.after
end
ns.Cap = Cap

-- the hit that never misses, gear and talents together: raid bosses, or dungeon bosses outside raids (D.OUTSIDE)
function ns.HitGoal(p)
	local base = p.spec.caps.hit.base
	return p.outside and math.min(base, D.OUTSIDE.hit) or base
end

-- the spec's stat weights at a level: its own order while levelling
local function Weights(spec, level)
	return level < 60 and D.LEVEL_W[spec.key] or spec.w
end
ns.Weights = Weights

function ns.Value(total, p)
	local w, v = Weights(p.spec, p.level), 0
	for k, n in pairs(total) do
		local wk = w[k]
		if wk and n ~= 0 then
			local cap, after = Cap(p, k)
			if cap then
				v = v + math.min(n, cap) * wk + math.max(0, n - cap) * wk * (after or 0)
			else
				v = v + n * wk
			end
		end
	end
	return v
end

local function Add(total, stats, slot, sign)
	for k, v in pairs(stats) do
		if k == "dps" then
			if slot == 16 then total.mdps = (total.mdps or 0) + sign * v
			elseif slot == 17 then total.mdps = (total.mdps or 0) + sign * v * 0.5
			elseif slot == 18 then total.rdps = (total.rdps or 0) + sign * v end
		else
			total[k] = (total[k] or 0) + sign * v
		end
	end
end

ns.AddItem = Add

-- stat totals of what is worn, set bonuses included; missing = how many items the game hasn't sent yet
function ns.Totals(eq, p)
	local total, missing = ns.SetTotal(p, eq), 0
	for slot, e in pairs(eq) do
		local s = ns.ItemStats(e.link)
		if s then Add(total, s, slot, 1) end
		if not s or ns.SetID(e.link) == nil then missing = missing + 1 end
	end
	return total, missing
end

local function Copy(t) local c = {} for k, v in pairs(t) do c[k] = v end return c end

local function IsTwoHand(link)
	local _, loc = ns.Instant(link)
	return loc == "INVTYPE_2HWEAPON"
end

-- a caster's item for a spec that uses no caster stat: Intellect, Spirit, spell damage, healing or mana
-- regeneration on it, and the spec weighs none of them (a warrior shouldn't be offered cloth caster gloves for
-- their 1% hit: seen in game, Violet Sorcerer's Wraps for an Arms warrior)
local CASTER_STATS = { "int", "spi", "sp", "heal", "mp5" }
function ns.WrongRole(p, stats)
	local w = p.spec.w
	for _, k in ipairs(CASTER_STATS) do
		if (w[k] or 0) > 0 then return false end
	end
	for _, k in ipairs(CASTER_STATS) do
		if (stats[k] or 0) > 0 then return true end
	end
	return false
end

-- an item the spec doesn't fight in: "twohand" (a two-hander for a spec with two weapons, unless one is worn, or for
-- a tank with a shield) | "offhand" (anything but a shield in the off hand of that tank) |
-- "armor" (cloth or leather for a mail or plate spec, but for the pieces on the spec's own lists); nil when it's fine
local ownList = {}
local function OnOwnList(spec, id)
	local own = ownList[spec.key]
	if not own then
		own = {}
		for _, ids in pairs(D.BIS[spec.key] or {}) do
			for _, x in ipairs(ids) do own[x] = true end
		end
		ownList[spec.key] = own
	end
	return own[id]
end
function ns.WrongKind(p, eq, item)
	local id, loc, _, classID, sub = ns.Instant(item)
	if p.spec.shield and (loc == "INVTYPE_WEAPONOFFHAND" or loc == "INVTYPE_HOLDABLE") then return "offhand" end
	if loc == "INVTYPE_2HWEAPON" then
		if p.spec.shield then return "twohand" end
		if p.spec.dualWield and DualWield(p) and not (eq[16] and IsTwoHand(eq[16].link)) then return "twohand" end
	elseif classID == 4 and loc ~= "INVTYPE_CLOAK" and p.spec.minArmor and sub and sub >= 1 and sub < p.spec.minArmor then
		if not OnOwnList(p.spec, id) then return "armor" end
	end
end

-- a tank's shield counts for its armor and block first, its other stats at a part of their weight (asked in game)
local SHIELD_ARMOR, SHIELD_BLOCK, SHIELD_STATS = 0.05, 0.3, 0.3
local function ShieldValue(p, stats)
	local rest = {}
	for k, v in pairs(stats) do if k ~= "armor" and k ~= "blockv" then rest[k] = v end end
	return (stats.armor or 0) * SHIELD_ARMOR + (stats.blockv or 0) * SHIELD_BLOCK + ns.Value(rest, p) * SHIELD_STATS
end
ns.ShieldValue = ShieldValue

-- the best slot for an item: { slot, delta, pct, diff (stat changes), lost, gained (set bonuses) }; nil when it can't go anywhere or
-- its stats aren't known yet (second value true = waiting for the game; third "role" = a caster's item for a
-- spec that uses no caster stat, or ns.WrongKind's answer)
function ns.Compare(p, eq, base, baseValue, item)
	local kind = ns.WrongKind(p, eq, item)
	if kind then return nil, false, kind end
	local stats = ns.ItemStats(item)
	if not stats or ns.SetID(item) == nil then return nil, true end
	local id, loc = ns.Instant(item)
	-- a tank's shield is picked by its armor, so one with a caster's stats counts too (Thrash's Trash: 1580 armor)
	if not (p.spec.shield and loc == "INVTYPE_SHIELD") and ns.WrongRole(p, stats) then return nil, false, "role" end
	local slots = LOC[loc or ""]
	if not slots then return nil end
	local best
	for _, slot in ipairs(slots) do
		local ok = true
		if slot == 17 then
			if loc == "INVTYPE_WEAPON" and (p.spec.shield or not DualWield(p)) then ok = false end
			if eq[16] and IsTwoHand(eq[16].link) then ok = false end
		end
		-- the same ring or trinket already in the other slot
		local other = (slot == 11 and 12) or (slot == 12 and 11) or (slot == 13 and 14) or (slot == 14 and 13)
		if other and eq[other] and eq[other].id == id then ok = false end
		if eq[slot] and eq[slot].link == item then ok = false end
		if ok then
			local total, diff = Copy(base), {}
			local function Out(link, s)
				local st = ns.ItemStats(link)
				if st then Add(total, st, s, -1) Add(diff, st, s, -1) end
			end
			if eq[slot] then Out(eq[slot].link, slot) end
			if loc == "INVTYPE_2HWEAPON" and eq[17] then Out(eq[17].link, 17) end
			Add(total, stats, slot, 1)
			Add(diff, stats, slot, 1)
			local delta = ns.Value(total, p) - baseValue
			if p.spec.shield and loc == "INVTYPE_SHIELD" then
				local _, wornLoc = ns.Instant(eq[17] and eq[17].link)
				local worn = wornLoc == "INVTYPE_SHIELD" and ns.ItemStats(eq[17].link)
				delta = ShieldValue(p, stats) - (worn and ShieldValue(p, worn) or 0)
			end
			local change = ns.SetChange(p, eq, { [slot] = true, [17] = loc == "INVTYPE_2HWEAPON" or slot == 17 or nil }, item)
			if change then
				local before = ns.Value(total, p)
				for k, v in pairs(change.stats) do
					total[k] = (total[k] or 0) + v
					diff[k] = (diff[k] or 0) + v
				end
				delta = delta + ns.Value(total, p) - before
			end
			if not best or delta > best.delta then
				best = { slot = slot, delta = delta, diff = diff, pct = baseValue > 0 and delta / baseValue * 100 or 0,
					twoHand = loc == "INVTYPE_2HWEAPON", lost = change and change.lost, gained = change and change.gained }
			end
		end
	end
	return best
end

-- "+12 Força, -5 Vigor, +1% acerto": the changes the spec cares about, biggest first
-- the "slot" a suggestion counts in for the per-slot limits: rings and trinkets as one, and two-handers apart
-- from one-hand weapons, so a staff that beats dagger + off hand shows next to the best daggers (asked in game)
function ns.SlotGroup(u)
	if u.twoHand then return "2h" end
	return (u.slot == 12 and 11) or (u.slot == 14 and 13) or u.slot
end

-- the slot's name in a row: "Duas mãos" for a two-hander (it replaces main and off hand)
function ns.SlotLabel(u)
	if u.twoHand then return T("Duas mãos", "Two-hand") end
	return ns.SlotName(u.slot)
end

function ns.DiffText(diff, spec, max)
	local list, weights = {}, Weights(spec, UnitLevel("player") or 60)
	for k, v in pairs(diff) do
		local w = weights[k] or (k == "sta" and 0.01) or 0
		if math.abs(v) >= 0.05 and w > 0 then list[#list + 1] = { k = k, v = v, score = math.abs(v * w) } end
	end
	table.sort(list, function(a, b) return a.score > b.score end)
	local out = {}
	for i = 1, math.min(max or 4, #list) do
		local e = list[i]
		local color = e.v > 0 and "|cff40ff40" or "|cffff6060"
		local sign = e.v > 0 and "+" or "-"
		local num = ns.Num(math.abs(e.v)) .. (D.PERCENT[e.k] and "%" or "")
		out[#out + 1] = color .. sign .. num .. " " .. (D.STAT_NAME[e.k] or e.k) .. "|r"
	end
	return table.concat(out, ", ")
end

function ns.Base(p)
	local eq = ns.Equipped()
	local base, missing = ns.Totals(eq, p)
	return eq, base, ns.Value(base, p), missing
end

----------------------------------------------------------------------------------------------------
-- Início: swaps from bags and bank

function ns.Swaps(p)
	local eq, base, value = ns.Base(p)
	local out, seen, waiting = {}, {}, 0
	local minGain = math.max(0.5, value * 0.002)
	for _, o in ipairs(ns.Owned()) do
		if not seen[o.link] then
			seen[o.link] = true
			if ns.CanWear(p, o.link) then
				local best, wait = ns.Compare(p, eq, base, value, o.link)
				if wait then waiting = waiting + 1 end
				if best and best.delta > minGain then
					best.link, best.id, best.where = o.link, o.id, o.where
					out[#out + 1] = best
				end
			end
		end
	end
	table.sort(out, function(a, b) return a.delta > b.delta end)
	return out, waiting
end

----------------------------------------------------------------------------------------------------
-- Equipamentos: the spec's lists + the levelling list

local SET_NAME = {
	realistic = function() return T("realista", "realistic") end,
	prebis = function() return T("pré-raide", "pre-raid") end,
	raid = function() return T("raide", "raid") end,
	def = function() return T("Defesa 440", "Defense 440") end,
	alt = function() return T("duas mãos", "two-handed") end,
	level = function() return T("subindo de nível", "levelling") end,
	class = function() return T("da lista de outra especialização da classe", "from another spec's list of the class") end,
}
ns.SET_NAME = SET_NAME

-- PvP items (battleground reputations, honor ranks) in the upgrades: on unless the box is unticked
function ns.PvPOn()
	local db = ns.DB()
	return not (db and db.settings.noPvp)
end
function ns.SetPvP(on)
	ns.DB().settings.noPvp = not on or nil
	if ns.OnDataChanged then ns.OnDataChanged() end
	if ns.OnOptionsChanged then ns.OnOptionsChanged() end
end

-- the levels of the suggested items while levelling (options page): how many above the character's (default 5) and
-- how many below (0 = no limit). At 60 only the lists count.
ns.ABOVE_DEFAULT = 5
function ns.LevelsAbove()
	local db = ns.DB()
	return tonumber(db and db.settings.levelsAbove) or ns.ABOVE_DEFAULT
end
function ns.LevelsBelow()
	local db = ns.DB()
	return tonumber(db and db.settings.levelsBelow) or 0
end
function ns.SetLevels(above, below)
	local s = ns.DB().settings
	if above then s.levelsAbove = above ~= ns.ABOVE_DEFAULT and above or nil end
	if below then s.levelsBelow = below ~= 0 and below or nil end
	if ns.OnDataChanged then ns.OnDataChanged() end
	if ns.OnOptionsChanged then ns.OnOptionsChanged() end
end
function ns.TooLow(p, itemLevel)
	local below = ns.LevelsBelow()
	return p.level < 60 and below > 0 and itemLevel < p.level - below
end

function ns.Upgrades(p)
	local above = ns.LevelsAbove()
	local eq, base, value, wornMissing = ns.Base(p)
	local pvp = ns.PvPOn()
	local tags, order = {}, {}
	local lists = D.BIS[p.spec.key] or {}
	for _, set in ipairs({ "realistic", "prebis", "raid", "def", "alt" }) do
		for _, id in ipairs(lists[set] or {}) do
			if not tags[id] then tags[id] = {} order[#order + 1] = id end
			tags[id][#tags[id] + 1] = set
		end
	end
	-- the rest of the Tier 0.5 set (the Arcane list has the mage robe, Fire and Frost don't): pieces from the
	-- class's other specs of the same kind (role, melee or caster), only for slots the spec's own lists have no
	-- Tier 0.5 piece for, so the druid cat doesn't get the bear's version of the same piece
	local function SlotKey(id)
		local _, loc = ns.Instant(id)
		local slot = LOC[loc or ""] and LOC[loc][1]
		return slot and ((slot == 12 and 11) or (slot == 14 and 13) or slot)
	end
	local covered = {}
	for id in pairs(tags) do
		local item = D.ITEMS[id]
		local key = item and item.src.kind == "t05" and SlotKey(id)
		if key then covered[key] = true end
	end
	for _, s in ipairs(D.SPECS[p.class] or {}) do
		if s.key ~= p.spec.key and s.role == p.spec.role and (s.melee and true) == (p.spec.melee and true) then
			for _, ids in pairs(D.BIS[s.key] or {}) do
				for _, id in ipairs(ids) do
					local item = D.ITEMS[id]
					local key = item and item.src.kind == "t05" and not tags[id] and SlotKey(id)
					-- and the two-handers of those lists: a Frost mage's list has only dagger + off hand, Arcane's
					-- has a staff, shown when it beats the pair (asked in game)
					local _, loc = ns.Instant(id)
					if (key and not covered[key]) or (item and not tags[id] and loc == "INVTYPE_2HWEAPON") then
						tags[id] = { "class" }
						order[#order + 1] = id
					end
				end
			end
		end
	end
	for _, e in ipairs(D.LEVELING or {}) do
		if (not e.faction or e.faction == p.faction) and (not e.class or e.class == p.class) and not tags[e.id]
			and p.level + math.max(5, above) >= (e.from or 0) and p.level <= (e.to or 60) then
			tags[e.id] = { "level" }
			order[#order + 1] = e.id
		end
	end
	local equippedIDs = {}
	for _, e in pairs(eq) do equippedIDs[e.id] = true end
	-- waitKinds[kind] = items of that kind of source still coming from the game (the window shows a group once
	-- it has all of them); waitKinds.all = worn items without their stats yet: every gain would be wrong
	local out, later, waiting, waitKinds = {}, 0, 0, {}
	if wornMissing > 0 then waiting, waitKinds.all = wornMissing, wornMissing end
	local minGain = math.max(0.5, value * 0.002)
	-- the Tier 0.5 set pieces and the class's Tier 0 pieces are in the Tier 0 / 0.5 group (ns.T05Set), not here:
	-- a Tier 0 piece is a dungeon drop, and it showed twice (asked in game)
	local t05Group = ns.T05On(p)
	local t0 = {}
	if t05Group then
		for _, e in pairs(D.T0 and D.T0[p.class] or {}) do t0[e.id] = true end
	end
	for _, id in ipairs(order) do
		local item = D.ITEMS[id]
		if (D.T05_PIECE and D.T05_PIECE[id]) or t0[id] then
			if not t05Group then later = later + 1 end
		elseif item and item.src.kind == "t05" and p.level < 60 then
			-- Tier 0.5 pieces are only on the level-60 lists, and the new Forever pieces have no required level
			-- of their own (seen in game: a level-6 druid got them), so the level check below can't hold them back
			later = later + 1
		elseif item and not equippedIDs[id] and (pvp or item.src.kind ~= "pvp") and not (p.outside and item.src.kind == "raid") then
			-- the item's own required level is checked below
			local can, why, learned = ns.CanWear(p, id, true, above)
			if why == "level" then later = later + 1 end
			if can then
				local minLevel = ns.ReqLevel(id)
				if minLevel and learned then minLevel = math.max(minLevel, learned) end
				if not minLevel then
					ns.Request(id)
					waiting = waiting + 1
					waitKinds[item.src.kind or "drop"] = (waitKinds[item.src.kind or "drop"] or 0) + 1
				elseif minLevel > p.level + above then
					later = later + 1
				elseif not ns.TooLow(p, minLevel) then
					local best, wait = ns.Compare(p, eq, base, value, id)
					if wait then
						waiting = waiting + 1
						waitKinds[item.src.kind or "drop"] = (waitKinds[item.src.kind or "drop"] or 0) + 1
					end
					-- Tier 0.5 pieces show whenever they beat what is worn (the whole set is the goal)
					if best and best.delta > (item.src.kind == "t05" and 0 or minGain) then
						best.id, best.item, best.sets, best.minLevel = id, item, tags[id], minLevel
						best.ease = D.EASE[item.src.kind] or 3
						best.owned = ns.Count(id) > 0
						out[#out + 1] = best
					end
				end
			end
		end
	end
	-- biggest gain first; the window groups them by kind of source (u.ease)
	table.sort(out, function(a, b) return a.delta > b.delta end)
	return out, later, waiting, waitKinds
end

----------------------------------------------------------------------------------------------------
-- Tier 0 / 0.5: every piece of the class's Tier 0.5 set the character doesn't have yet, with the Tier 0 piece the
-- chain exchanges for it and where that drops (T05.lua). From level 58, when the chain starts.

ns.T05_LEVEL = 58
local T05_SLOT = { head = 1, shoulder = 3, chest = 5, waist = 6, legs = 7, feet = 8, wrist = 9, hands = 10 }
local T05_ORDER = { "wrist", "waist", "hands", "legs", "shoulder", "feet", "head", "chest" }

function ns.T05On(p)
	return p.level >= ns.T05_LEVEL and D.T0 and D.T0[p.class] ~= nil
end

-- the pieces hidden with the row's button, per character (me.hiddenT05[slot] = true)
function ns.T05Hidden(slot)
	local me = ns.Me()
	return me and me.hiddenT05 and me.hiddenT05[slot] or false
end
function ns.SetT05Hidden(slot, hidden)
	local me = ns.Me()
	if not me then return end
	me.hiddenT05 = me.hiddenT05 or {}
	me.hiddenT05[slot] = hidden or nil
	if ns.OnDataChanged then ns.OnDataChanged() end
end

-- rows: { slot (key), invSlot, id (the Tier 0.5 piece), part, t0 (D.T0 entry), haveT0, hidden, best (Compare) };
-- waiting: pieces whose stats the game hasn't sent yet
function ns.T05Set(p)
	if not ns.T05On(p) then return {}, 0 end
	local eq, base, value = ns.Base(p)
	local worn = {}
	for _, e in pairs(eq) do worn[e.id] = true end
	local function Have(id) return worn[id] or ns.Count(id) > 0 end
	-- which version of a piece: the one on the spec's own lists, then on a list of a class spec of the same
	-- kind (role, melee or caster), then the one that adds the most
	local own, kin = {}, {}
	for _, s in ipairs(D.SPECS[p.class] or {}) do
		local same = s.key == p.spec.key
		local like = s.role == p.spec.role and (s.melee and true) == (p.spec.melee and true)
		if same or like then
			for _, ids in pairs(D.BIS[s.key] or {}) do
				for _, id in ipairs(ids) do
					if same then own[id] = true else kin[id] = true end
				end
			end
		end
	end
	local bySlot = {}
	for id, e in pairs(D.T05_PIECE or {}) do
		if e[1] == p.class then
			bySlot[e[2]] = bySlot[e[2]] or {}
			table.insert(bySlot[e[2]], id)
		end
	end
	local rows, waiting = {}, 0
	for _, slot in ipairs(T05_ORDER) do
		local ids = bySlot[slot] or {}
		table.sort(ids)
		local have = false
		for _, id in ipairs(ids) do if Have(id) then have = true end end
		if #ids > 0 and not have then
			local pick, pickBest, rank = nil, nil, 9
			for _, id in ipairs(ids) do
				-- (an id the game doesn't know at all is not waited for, as in the lists)
				local best, wait, why
				if ns.Instant(id) then best, wait, why = ns.Compare(p, eq, base, value, id) end
				if wait then waiting = waiting + 1 end
				-- another role's version (the bear's piece for a cat) only when there is no other
				local r = own[id] and 1 or kin[id] and 2 or (why == "role" and 4) or 3
				if r < rank or (r == rank and best and (not pickBest or best.delta > pickBest.delta)) then
					pick, pickBest, rank = id, best, r
				end
			end
			local t0 = D.T0[p.class][slot]
			rows[#rows + 1] = {
				slot = slot, invSlot = T05_SLOT[slot], id = pick, part = D.T05_PART[slot], t0 = t0,
				haveT0 = t0 and Have(t0.id) or false, hidden = ns.T05Hidden(slot), best = pickBest,
			}
		end
	end
	return rows, waiting
end

-- the place (D.Z) named first in a "where to get it" text ("Everlook (Winterspring)" before "Winterspring"), and the
-- text without it when it stands alone there ("Herod, Scarlet Monastery (Armory)": "Herod"); nil when there is none
function ns.PlaceIn(text)
	local at, place
	for _, z in pairs(D.Z) do
		local i = text:find(z, 1, true)
		if i and (not at or i < at or (i == at and #z > #place)) then at, place = i, z end
	end
	if not place then return nil, text end
	local before, after = text:sub(1, at - 1), text:sub(at + #place)
	if (before == "" or before:find(", $")) and (after == "" or after:find("^, ") or after:find("^ %(")) then
		text = before:gsub(", $", "") .. (before == "" and after:gsub("^, ", "") or after)
		text = text:gsub("^ ", "")
	end
	return place, text
end

----------------------------------------------------------------------------------------------------
-- Encantamentos: per slot, the best and a low-cost option, and what the slot has now

local function Applies(key, eq)
	local function Kind(slot)
		local e = eq[slot]
		if not e then return nil end
		local _, loc, _, classID, sub = ns.Instant(e.link)
		return loc, classID, sub
	end
	if key == "weapon" then
		local loc = Kind(16)
		return loc == "INVTYPE_WEAPON" or loc == "INVTYPE_WEAPONMAINHAND"
	elseif key == "twohand" then
		return Kind(16) == "INVTYPE_2HWEAPON"
	elseif key == "offhand" then
		local loc = Kind(17)
		return loc ~= nil and loc ~= "INVTYPE_SHIELD"
	elseif key == "shield" then
		return Kind(17) == "INVTYPE_SHIELD"
	elseif key == "ranged" then
		local _, classID, sub = Kind(18)
		return classID == 2 and (sub == 2 or sub == 3 or sub == 18)
	end
	return true
end

function ns.EnchantName(id)
	local def = D.ENCH[id]
	if not def then return "?" end
	if def.spell then
		local name = C_Spell and C_Spell.GetSpellName and ns.Plain(ns.Try(C_Spell.GetSpellName, id))
		if not name and GetSpellInfo then name = ns.Plain(ns.Try(GetSpellInfo, id)) end
		return name or def.en
	end
	local name = ns.Info(id)
	if not name then ns.Request(id) end
	return name or def.en
end

-- the enchant line of a worn item ("+15 Agility", "Crusader"), from its tooltip
local ENCHANT_LINE = 15 -- Enum.TooltipDataLineType.ItemEnchantmentPermanent
function ns.EnchantText(slot)
	local info = C_TooltipInfo and ns.Try(C_TooltipInfo.GetInventoryItem, "player", slot)
	if type(info) ~= "table" or type(info.lines) ~= "table" then return nil end
	local kind = (Enum and Enum.TooltipDataLineType and Enum.TooltipDataLineType.ItemEnchantmentPermanent) or ENCHANT_LINE
	for _, line in ipairs(info.lines) do
		if ns.Plain(line.type) == kind then
			local text = ns.Plain(line.leftText)
			-- "Enchanted: Spell Power +5 and Armor +32": only what comes after the label
			if type(text) == "string" then text = text:gsub("^[Ee]nchanted:%s*", ""):gsub("^[Ee]ncantad[oa]:%s*", "") end
			return text
		end
	end
end

-- is this enchant the one on the item? By the end of its name ("Enchant Cloak - Subtlety": "subtlety"),
-- or by its effect's number and first word ("+15 Agilidade": 15 and "agilidade")
local function Matches(id, text)
	if not (id and text) then return false end
	local def = D.ENCH[id]
	if not def then return false end
	local line = text:lower()
	local name = ns.EnchantName(id):lower()
	-- another number is another rank: "+3 Stamina" isn't "Enchant Boots - Stamina" (+5)
	local amount = tostring(def.fx):match("^%+(%d+)")
	if amount and line:find("%d") and not line:find("%f[%d]" .. amount .. "%f[%D]") then return false end
	-- a kit's second number too: "+4 attack power, +16 armor" isn't "Spell Power +4 and Armor +24"
	local second = def.item and tostring(def.fx):match(", %+(%d+)")
	if second and line:find("%d") and not line:find("%f[%d]" .. second .. "%f[%D]") then return false end
	for _, words in ipairs(def.line or {}) do if line:find(words, 1, true) then return true end end
	local suffix = name:match(" %- (.+)$")
	if suffix and line:find(suffix, 1, true) then return true end
	if def.item and line:find(name, 1, true) then return true end
	local fx = tostring(def.fx):lower()
	local num, rest = fx:match("(%d+)%%?%s+(.+)")
	local word
	for w in (rest or ""):gmatch("[^%s,]+") do
		if #w > 3 then word = w break end -- skip "de", "em", "to"...
	end
	if num and word and line:find("%f[%d]" .. num .. "%f[%D]") and line:find(word, 1, true) then return true end
	return false
end

-- an enchant for sale: the ready scroll of an enchanting spell, or the kit itself, seen on the auction house in the
-- last days: price, days ago; nil when it isn't (or without Auctionator)
local SEEN_DAYS = 7
function ns.EnchantAuction(id)
	local def = D.ENCH[id]
	local craft = D.ENCH_CRAFT and D.ENCH_CRAFT[id]
	local item = def and ((def.item and id) or (craft and craft.scroll))
	if not (item and ns.AuctionPrice) then return nil end
	local price, age = ns.AuctionPrice(item)
	if price and (age or 0) <= SEEN_DAYS then return price, age or 0 end
end

-- what an enchant costs: for sale, or its reagents when all have a price; the cheaper of both. nil when unknown,
-- then the second value is what the reagents with a price add up to (it costs at least that)
local function Cost(id)
	local def = D.ENCH[id]
	local sale = ns.EnchantAuction(id)
	local r = def and ((def.spell and D.ENCH_CRAFT and D.ENCH_CRAFT[id]) or (def.item and D.CRAFT and D.CRAFT[id]))
	local made, missing, atLeast
	if r then made, missing = ns.MatsCost(r.mats) end
	if made and (missing > 0 or made <= 0) then made, atLeast = nil, made end
	local cost = (sale and made and math.min(sale, made)) or sale or made
	return cost, not cost and atLeast or nil
end

-- does it go on the worn item, at the character's level?
local function Fits(p, id, worn)
	local def = D.ENCH[id]
	if not def or (def.level or 1) > p.level then return false end
	local itemLevel = worn and select(5, ns.Info(worn))
	return not (def.ilvl and itemLevel and itemLevel < def.ilvl)
end

-- the low-cost enchant of a slot, up to LOW_MAX (asked in game): the first one that can be bought ready on the
-- auction house, else the first one whose reagents cost up to that, else the first one of unknown price; only what
-- the character's level and the worn item allow, and never one that costs as much as the best
ns.LOW_MAX = 20000 -- 2 gold, in copper
local function LowEnchant(p, list, best, worn)
	local top, first, unknown = Cost(best), nil, nil
	local function Cheap(cost) return cost <= ns.LOW_MAX and not (top and cost >= top) end
	for _, id in ipairs(list or {}) do
		if id ~= best and Fits(p, id, worn and worn.link) then
			local sale = ns.EnchantAuction(id)
			if sale and Cheap(sale) then return id end
			local cost, atLeast = Cost(id)
			if cost then
				if not first and Cheap(cost) then first = id end
			elseif not unknown and Cheap(atLeast or 0) then
				unknown = id
			end
		end
	end
	return first or unknown
end

-- does making it take a reagent that binds when picked up (D.BOUND_REAGENT)?
local function Bound(id)
	local r = D.ENCH_CRAFT and D.ENCH_CRAFT[id]
	for _, m in ipairs(r and r.mats or {}) do if D.BOUND_REAGENT[m[1]] then return true end end
	return false
end

-- when the best one takes such a reagent: the list's next option that doesn't and goes on the worn item; nil otherwise
local function UnboundEnchant(p, best, alts, worn)
	if not Bound(best) then return nil end
	for _, id in ipairs(alts) do
		if not Bound(id) and Fits(p, id, worn and worn.link) then return id end
	end
end

-- one row per slot the spec enchants and the character wears there:
--   unbound = a second best, without reagents that bind when picked up (nil when the best has none, or is on the item);
--   low = the low-cost suggestion (nil when the slot has none);
--   state = "none" (no enchant) | "best" | "low" (one of the low-cost ones) | "alt" (another option of the list) |
--   "other" (an enchant we don't recognize); text = its line;
--   now = the enchant it has, when recognized;
--   fromRole = the spec's list leaves this slot out (the role's best is used)
-- head and legs take the same enchants: when the list wants a different one on each, the order doesn't matter, so with
-- the legs' one already on the head (or the other way round) the two suggestions trade places
local function HeadLegs(list, eq)
	local head, legs
	for _, e in ipairs(list) do
		if e[1] == "head" then head = e[2] elseif e[1] == "legs" then legs = e[2] end
	end
	if not (head and legs) or head == legs then return head, legs end
	local onHead, onLegs = eq[1] and ns.EnchantText(1), eq[7] and ns.EnchantText(7)
	if Matches(head, onHead) or Matches(legs, onLegs) then return head, legs end
	if Matches(legs, onHead) or Matches(head, onLegs) then return legs, head end
	return head, legs
end

function ns.Enchants(p)
	local eq = ns.Equipped()
	local out = {}
	local list = D.ENCHANTS[p.spec.key] or {}
	local headBest, legsBest = HeadLegs(list, eq)
	for _, e in ipairs(list) do
		local key = e[1]
		local best = (key == "head" and headBest) or (key == "legs" and legsBest) or e[2]
		local alts = type(e[3]) == "table" and e[3] or { e[3] }
		local lows = D.ENCH_LOW[p.spec.key] and D.ENCH_LOW[p.spec.key][key] or {}
		local slot = D.ENCH_SLOT[key]
		local worn = eq[slot]
		if Applies(key, eq) and (worn or not e[4]) then
			local row = { key = key, slot = slot, best = best, alts = alts, lows = lows, low = LowEnchant(p, lows, best, worn),
				fromRole = e[4] or nil, link = worn and worn.link }
			if worn then
				row.enchanted = ns.EnchantID(worn.link) ~= 0
				if not row.enchanted then
					row.state = "none"
				else
					row.text = ns.EnchantText(slot)
					row.state = "other"
					if Matches(best, row.text) then
						row.state, row.now = "best", best
					else
						for _, id in ipairs(lows) do
							if row.state == "other" and Matches(id, row.text) then row.state, row.now = "low", id end
						end
						for _, id in ipairs(alts) do
							if row.state == "other" and Matches(id, row.text) then row.state, row.now = "alt", id end
						end
					end
				end
			end
			if row.state ~= "best" then row.unbound = UnboundEnchant(p, best, alts, worn) end
			out[#out + 1] = row
		end
	end
	return out
end

-- how many of the items the Enchants tab is made of the game hasn't sent yet, and how many there are: what is worn,
-- the kits and the reagents of every suggestion (names, and the prices the low-cost one is picked by)
function ns.EnchantsWaiting(list)
	local seen, waiting, total = {}, 0, 0
	local function Need(item)
		if not item or seen[item] then return end
		seen[item] = true
		total = total + 1
		if not ns.Info(item) then
			waiting = waiting + 1
			if type(item) == "number" then ns.Request(item) end
		end
	end
	local function Enchant(id)
		local def = id and D.ENCH[id]
		if not def then return end
		if def.item then Need(id) end
		local r = (def.spell and D.ENCH_CRAFT and D.ENCH_CRAFT[id]) or (def.item and D.CRAFT and D.CRAFT[id])
		for _, m in ipairs(r and r.mats or {}) do Need(m[1]) end
	end
	for _, e in ipairs(list) do
		Need(e.link)
		Enchant(e.best)
		Enchant(e.unbound)
		for _, id in ipairs(e.lows) do Enchant(id) end
	end
	return waiting, total
end

-- enchants the character can put on what it wears with what it already has, one per slot, the best first: a kit or
-- ready scroll (use = "item" | "scroll", item = its id) or all the reagents of an enchanting spell (use = "mats";
-- known = the character makes it itself). inBank = something of it is in the bank. What one slot takes isn't
-- offered to another: a single kit shows once.
function ns.EnchantsOwned(p)
	local used, out = {}, {}
	local function Have(item, n) return ns.Count(item) - (used[item] or 0) >= n end
	local function Take(row, item, n)
		used[item] = (used[item] or 0) + n
		local all, bank = ns.Count(item)
		if all - bank < used[item] then row.inBank = true end
	end
	local function Try(e, id)
		if not id or not Fits(p, id, e.link) then return nil end
		local def = D.ENCH[id]
		local craft = D.ENCH_CRAFT and D.ENCH_CRAFT[id]
		local ready = (def.item and id) or (craft and craft.scroll)
		local row = { id = id, e = e }
		if ready and Have(ready, 1) then
			row.use, row.item = def.item and "item" or "scroll", ready
			Take(row, ready, 1)
			return row
		end
		if not (def.spell and craft and craft.mats and #craft.mats > 0) then return nil end
		for _, m in ipairs(craft.mats) do if not Have(m[1], m[2]) then return nil end end
		row.use, row.mats = "mats", craft.mats
		row.known = ns.Plain(ns.Try(IsPlayerSpell, id)) and true or false
		for _, m in ipairs(craft.mats) do Take(row, m[1], m[2]) end
		return row
	end
	for _, e in ipairs(ns.Enchants(p)) do
		if e.link and e.state ~= "best" then
			-- only what is better than the enchant it has; one we don't recognize may be as good as the small ones
			local ids = { e.best }
			for _, id in ipairs(e.alts) do
				if id == e.now then break end
				ids[#ids + 1] = id
			end
			if e.state == "none" or e.state == "low" then
				for _, id in ipairs(e.lows) do
					if id == e.now then break end
					ids[#ids + 1] = id
				end
			end
			for _, id in ipairs(ids) do
				local row = Try(e, id)
				if row then out[#out + 1] = row break end
			end
		end
	end
	return out
end

----------------------------------------------------------------------------------------------------
-- Consumíveis

-- low cost, in copper for each one (asked in game): up to 1 gold, food and drink up to 20 silver; at 60, where
-- everything costs more, up to 5 gold and 1 gold
function ns.ConsLimit(p, cat)
	local food = cat == "food" or cat == "drink"
	if p.level < 60 then return food and 2000 or 10000 end
	return food and 10000 or 50000
end

-- the stones that fit the weapons in hand: blades, blunt weapons, or both kinds
local BLUNT = { [4] = true, [5] = true, [10] = true, [13] = true } -- maces, staves, fist weapons
local function Stones()
	local eq, blade, blunt = ns.Equipped(), false, false
	for _, slot in ipairs({ 16, 17 }) do
		local e = eq[slot]
		local _, _, _, classID, sub = ns.Instant(e and e.link)
		if e and classID == 2 then
			if BLUNT[sub] then blunt = true else blade = true end
		end
	end
	local out = {}
	if blade or not blunt then out[1] = "stone_blade" end
	if blunt then out[#out + 1] = "stone_blunt" end
	return out
end

local LOW_SHARE = 0.3 -- a low-cost one weaker than this share of the best isn't worth offering
local OK_SHARE = 0.6 -- what the character has is good enough from this share of the best one's value on

-- one row per family of the spec that has something for the character's level:
--   { key, cat, have = { entries good enough for the level }, weak = { entries it has, too small }, best, low, bestCheap }
--   entry: { id, value, cat, fx, level, name, quality, count, inBank, price }
--   low: the strongest one within ns.ConsLimit, never the best itself; bestCheap: the best one already is low cost
-- then the families for later: { key, level }; and how many items the game still has to send, of how many
function ns.Consumables(p)
	local rows, later, waiting, total = {}, {}, 0, 0
	local keys = {}
	for _, key in ipairs(D.CONS_NEEDS[p.spec.key] or {}) do
		if key == "stone" then for _, k in ipairs(Stones()) do keys[#keys + 1] = k end else keys[#keys + 1] = key end
	end
	for _, key in ipairs(keys) do
		local usable, nextLevel = {}, nil
		for _, f in ipairs(D.CONS_FAMILY[key] or {}) do
			local id = f[1]
			local def = D.CONS[id]
			-- like gear, the game often gives no requirement here (Juju Power showed none): then by the item level
			local level = def[3] or ns.ReqLevel(id)
			if not level then
				total, waiting = total + 1, waiting + 1
				ns.Request(id)
			elseif level > p.level then
				if not nextLevel or level < nextLevel then nextLevel = level end
			else
				local name, _, quality = ns.Info(id)
				total = total + 1
				if not name then waiting = waiting + 1 ns.Request(id) end
				local count, inBank = ns.Count(id)
				usable[#usable + 1] = { id = id, value = f[2], cat = def[1], fx = def[2], level = level, name = name, quality = quality,
					count = count, inBank = inBank, price = ns.Price(id) }
			end
		end
		if #usable > 0 then
			-- the strongest first; of the same strength, the cheapest
			table.sort(usable, function(a, b)
				if a.value ~= b.value then return a.value > b.value end
				if (a.price or math.huge) ~= (b.price or math.huge) then return (a.price or math.huge) < (b.price or math.huge) end
				return a.id > b.id
			end)
			local best = usable[1]
			local limit = ns.ConsLimit(p, best.cat)
			local row = { key = key, cat = best.cat, best = best, have = {}, weak = {}, limit = limit }
			row.bestCheap = best.price ~= nil and best.price <= limit
			if not row.bestCheap then
				local unknown
				for i = 2, #usable do
					local u = usable[i]
					if u.value < best.value * LOW_SHARE then break end
					if u.price then
						if not row.low and u.price <= limit and u.price < (best.price or math.huge) then row.low = u end
					else
						unknown = unknown or u
					end
				end
				row.low = row.low or unknown
			end
			local enough = math.min(best.value * OK_SHARE, row.low and row.low.value or math.huge)
			for _, u in ipairs(usable) do
				if u.count > 0 then
					local list = u.value >= enough and row.have or row.weak
					list[#list + 1] = u
				end
			end
			rows[#rows + 1] = row
		elseif nextLevel then
			later[#later + 1] = { key = key, level = nextLevel }
		end
	end
	return rows, later, waiting, total
end

-- the rows of ns.Consumables, split: stack = the ones that add up with everything, groups = { { def, rows, have } } the ones
-- that don't add up with each other (have: one of them is enough) or share a cooldown; then how many the character
-- has, of how many it can use at once
function ns.ConsGroups(rows)
	local stack, groups, have, total = {}, {}, 0, 0
	local of = {}
	for _, def in ipairs(D.CONS_GROUP) do
		local list, needed = {}, def.needs == nil
		for _, row in ipairs(rows) do
			if def.kinds[row.key] then
				list[#list + 1] = row
				for _, k in ipairs(def.needs or {}) do if k == row.key then needed = true end end
			end
		end
		if needed and #list > 1 then
			local g = { def = def, rows = list, have = false }
			for _, row in ipairs(list) do
				of[row] = g
				if #row.have > 0 then g.have = true end
			end
			groups[#groups + 1] = g
			if not def.cooldown then
				total = total + 1
				if g.have then have = have + 1 end
			end
		end
	end
	for _, row in ipairs(rows) do
		if not of[row] then stack[#stack + 1] = row end
		if not of[row] or of[row].def.cooldown then
			total = total + 1
			if #row.have > 0 then have = have + 1 end
		end
	end
	return stack, groups, have, total
end

-- the ones to have at least (D.CONS_REC_LEVEL, or D.CONS_REC_RAID at 60), of the kinds the level can use:
--   { { row, ok, by } }, how many are ok, raid. by: the row of its group that already does the job
-- It marks row.rec on the ones that still matter and puts them first in the stack and in each group.
function ns.ConsRecommended(p, rows, stack, groups)
	local raid = p.level >= 60 and not p.outside
	local list, have = {}, 0
	for _, key in ipairs((raid and D.CONS_REC_RAID or D.CONS_REC_LEVEL)[p.spec.key] or {}) do
		for _, row in ipairs(rows) do
			if row.key == key or (key == "stone" and (row.key == "stone_blade" or row.key == "stone_blunt")) then
				local e = { row = row, ok = #row.have > 0 }
				if not e.ok then
					for _, g in ipairs(groups) do
						if g.have and not g.def.cooldown and g.def.kinds[row.key] then
							for _, other in ipairs(g.rows) do if #other.have > 0 then e.ok, e.by = true, e.by or other end end
						end
					end
				end
				row.rec = not e.by
				if e.ok then have = have + 1 end
				list[#list + 1] = e
			end
		end
	end
	local function First(t)
		local out = {}
		for _, row in ipairs(t) do if row.rec then out[#out + 1] = row end end
		for _, row in ipairs(t) do if not row.rec then out[#out + 1] = row end end
		for i, row in ipairs(out) do t[i] = row end
	end
	First(stack)
	for _, g in ipairs(groups) do First(g.rows) end
	return list, have, raid
end

function ns.ConsFamilyName(key)
	return D.CONS_FAMILY_NAME[key] or D.CONS_FAMILY_NAME[key:match("^%a+")] or key
end

----------------------------------------------------------------------------------------------------
-- professions (Recipes.lua): skill, where the recipe comes from, the reagents and their auction price

local HOW = {
	drop = function() return T("cai de monstros", "drops from mobs") end,
	vendor = function() return T("vendedor", "vendor") end,
	quest = function() return T("missão", "quest") end,
	trainer = function() return T("treinador", "trainer") end,
	pvp = function() return T("JxJ", "PvP") end,
	discovery = function() return T("descoberta", "discovery") end,
	fishing = function() return T("pesca", "fishing") end,
	event = function() return T("evento", "event") end,
	achievement = function() return T("conquista", "achievement") end,
}

-- total auction price of the reagents: copper (nil without Auctionator), how many have no price
function ns.MatsCost(mats)
	if not ns.HasPrices() then return nil, 0 end
	local total, missing = 0, 0
	for _, m in ipairs(mats or {}) do
		local price = ns.Price(m[1])
		if price then total = total + price * m[2] else missing = missing + 1 end
	end
	return total, missing
end

-- "80 Thorium Bar, 12 Arcanite Bar, ..." with the game's names when it has them
function ns.MatsText(mats)
	local out = {}
	for _, m in ipairs(mats or {}) do
		local name = ns.Info(m[1])
		if not name then ns.Request(m[1]) end
		out[#out + 1] = m[2] .. " " .. (name or m[3] or ("item " .. m[1]))
	end
	return table.concat(out, ", ")
end

-- where the recipe comes from: "receita: vendedor, Thorium Brotherhood Honrado"
local function RecipeText(r)
	if r.trainer then return T("receita: treinador", "recipe: trainer") end
	if r.noRecipe or not r.recipe then return T("receita: origem desconhecida", "recipe: origin unknown") end
	local how = {}
	for _, h in ipairs(r.how or {}) do how[#how + 1] = HOW[h] and HOW[h]() or h end
	local text = T("receita: ", "recipe: ") .. (#how > 0 and table.concat(how, T(" ou ", " or ")) or "?")
	if r.from and #r.from > 0 then text = text .. " (" .. table.concat(r.from, ", ") .. ")" end
	if r.rep then text = text .. ", " .. r.rep[1] .. " " .. ((D.STANDING[r.rep[2]:lower()]) or r.rep[2]) end
	return text
end

-- the lines about making it: "Ferraria 300 · receita: cai de monstros · materiais 150g" and the reagents.
-- prof = the profession key (crafted items have it; enchants are Enchanting). nil when there's no data.
-- quiet: nothing about a recipe we know nothing of (armor kits: the row says who makes them)
function ns.CraftLines(r, prof, quiet)
	if not r then return nil end
	local parts = {}
	local profName = D.PROF[r.prof or prof]
	if profName then parts[#parts + 1] = profName .. (r.skill and (" " .. r.skill) or "") end
	if not (quiet and r.noRecipe) then parts[#parts + 1] = RecipeText(r) end
	local cost, missing = ns.MatsCost(r.mats)
	if cost and cost > 0 then
		parts[#parts + 1] = "|cffffd100" .. T("materiais ", "reagents ") .. ns.Money(cost)
			.. (missing > 0 and string.format(T(" + %d sem preço", " + %d with no price"), missing) or "") .. "|r"
	end
	return table.concat(parts, " · "), ns.MatsText(r.mats)
end

-- an enchant's making lines: Enchanting (or the kit's profession) with skill, recipe, reagents' cost and, for
-- an enchanting spell, the scroll sold ready with its auction price. nil when there's no data.
function ns.EnchantCraft(id)
	local def = D.ENCH[id]
	if not def then return nil end
	local r
	if def.spell then r = D.ENCH_CRAFT and D.ENCH_CRAFT[id] else r = D.CRAFT and D.CRAFT[id] end
	if not r then return nil end
	local line, mats = ns.CraftLines(r, "ENCH", true)
	if r.scroll then
		local price = ns.Price(r.scroll)
		line = line .. " · " .. T("pergaminho pronto", "ready scroll") .. (price and (": |cffffd100" .. T("leilão ", "auction ") .. ns.Money(price) .. "|r") or "")
	end
	return line, mats
end

----------------------------------------------------------------------------------------------------
-- item set bonuses, and the best way to put together what the character has
--   ns.SetID(item)             the item's set (false = none, nil = the game hasn't sent the item yet)
--   ns.SetBonuses(set)         { { set, need (pieces), spell, stats } }, fewest pieces first (D.SET_BONUS)
--   ns.SetTotal(p, eq)         what the bonuses of the worn sets add
--   ns.SetChange(p, eq, out, item)  the bonuses lost and gained when item takes the place of the slots in out
--   ns.BestSetup(p)            the best combination of worn, bags and bank, set bonuses and hit cap included
do
local Plain, Try = ns.Plain, ns.Try
local GetInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo

local setOf = {}
function ns.SetID(item)
	local id = ns.ItemID(item)
	if not id then return nil end
	if setOf[id] ~= nil then return setOf[id] end
	local r = { pcall(GetInfo, id) }
	if not r[1] or not Plain(r[2]) then ns.Request(id) return nil end
	setOf[id] = tonumber(Plain(r[17])) or false
	return setOf[id]
end

function ns.SetLabel(set)
	return Plain(Try(C_Item and C_Item.GetItemSetInfo, set)) or T("conjunto", "set")
end

local bonuses = {}
function ns.SetBonuses(set)
	if bonuses[set] then return bonuses[set] end
	local out = {}
	for part in (D.SET_BONUS[set] or ""):gmatch("%S+") do
		local need, spell, stats = part:match("^(%d+):(%d+):?(.*)$")
		local b = { set = set, need = tonumber(need), spell = tonumber(spell), stats = {} }
		for k, v in stats:gmatch("([%w@]+)=([%d%.%-]+)") do b.stats[k] = tonumber(v) end
		out[#out + 1] = b
	end
	bonuses[set] = out
	return out
end

-- a bonus' stats for this spec: hit or crit only for spells ("hit@s") or only for attacks ("hit@m") count for who
-- uses them
local function BonusStats(p, b)
	local w, out = p.spec.w, {}
	for k, v in pairs(b.stats) do
		local stat, kind = k:match("^(%w+)@(%w)$")
		if not stat then out[k] = v
		elseif kind == "s" and ((w.sp or 0) > 0 or (w.heal or 0) > 0) then out[stat] = v
		elseif kind == "m" and ((w.ap or 0) > 0 or (w.str or 0) > 0) then out[stat] = v end
	end
	return out
end

-- does the bonus add anything the spec weighs? The others (effects, resistances) are only shown
function ns.BonusCounts(p, b)
	local w = ns.Weights(p.spec, p.level)
	for k in pairs(BonusStats(p, b)) do
		if (w[k] or 0) > 0 then return true end
	end
	return false
end

-- "+23 spell damage", or what the game says the effect does
local asked = {}
function ns.BonusText(p, b)
	if ns.BonusCounts(p, b) then
		local w, stats, parts = ns.Weights(p.spec, p.level), BonusStats(p, b), {}
		for k, v in pairs(stats) do
			-- spell damage heals too: said once
			if (w[k] or 0) > 0 and not (k == "heal" and (w.sp or 0) > 0 and stats.sp == v) then
				parts[#parts + 1] = "+" .. ns.Num(v) .. (D.PERCENT[k] and "%" or "") .. " " .. (D.STAT_NAME[k] or k)
			end
		end
		table.sort(parts)
		return table.concat(parts, ", ")
	end
	local text = Plain(Try(C_Spell and C_Spell.GetSpellDescription, b.spell))
	if type(text) == "string" and text ~= "" then return (text:gsub("%s+", " ")) end
	if not asked[b.spell] then
		asked[b.spell] = true
		Try(C_Spell and C_Spell.RequestLoadSpellData, b.spell)
		C_Timer.After(1, function() if ns.Refresh then ns.Refresh() end end)
	end
	return T("efeito especial", "special effect")
end

-- pieces of each set worn; kept per ns.Equipped() table (the auction house search compares thousands of items)
local worn = setmetatable({}, { __mode = "k" })
function ns.WornSets(eq)
	if worn[eq] then return worn[eq] end
	local counts, complete = {}, true
	for _, e in pairs(eq) do
		local set = ns.SetID(e.link)
		if set == nil then complete = false end
		if set then counts[set] = (counts[set] or 0) + 1 end
	end
	if complete then worn[eq] = counts end
	return counts, not complete
end

local function AddStats(total, stats, sign)
	for k, v in pairs(stats) do total[k] = (total[k] or 0) + sign * v end
end

local function AddBonuses(p, total, set, n)
	for _, b in ipairs(ns.SetBonuses(set)) do
		if n >= b.need then AddStats(total, BonusStats(p, b), 1) end
	end
end

function ns.SetTotal(p, eq)
	local total = {}
	for set, n in pairs(ns.WornSets(eq)) do AddBonuses(p, total, set, n) end
	return total
end

-- the bonuses that differ between two counts: { stats, lost = {}, gained = {} }; nil when none does
local function Between(p, before, after)
	local change
	local function Look(set)
		local a, b = before[set] or 0, after[set] or 0
		if a == b then return end
		for _, bonus in ipairs(ns.SetBonuses(set)) do
			local had, has = a >= bonus.need, b >= bonus.need
			if had ~= has then
				change = change or { stats = {}, lost = {}, gained = {} }
				table.insert(has and change.gained or change.lost, bonus)
				AddStats(change.stats, BonusStats(p, bonus), has and 1 or -1)
			end
		end
	end
	for set in pairs(before) do Look(set) end
	for set in pairs(after) do if not before[set] then Look(set) end end
	if change and not change.lost[1] then change.lost = nil end
	if change and not change.gained[1] then change.gained = nil end
	return change
end

function ns.SetChange(p, eq, out, item)
	local before, after = ns.WornSets(eq), nil
	local function Count(set, by)
		if not set then return end
		if not after then after = {} for k, v in pairs(before) do after[k] = v end end
		after[set] = (after[set] or 0) + by
	end
	for slot in pairs(out) do if eq[slot] then Count(ns.SetID(eq[slot].link), -1) end end
	Count(ns.SetID(item), 1)
	return after and Between(p, before, after)
end

----------------------------------------------------------------------------------------------------
-- the best combination. One item at a time misses it: a set piece may only pay off with the others, and an item
-- with hit may free another slot from needing it. So, from what is worn: the best single changes until none helps;
-- then each set tried with the number of pieces of each of its bonuses (and with none); then changes in pairs, where
-- one of them moves the hit.

local MAX_STEPS, ROUNDS, CLOSE = 40, 3, 0.95
local MIN_SHARE = 0.005 -- of the value of what is worn: a swap (or a pair of them) that brings less is not worth the trouble

local function Search(p, eq, worn, cands, wornSets)
	local shieldSpec = p.spec.shield
	local bonusCache = {}
	local function Bonus(set, n)
		local key = set * 100 + n
		if not bonusCache[key] then
			local t = {}
			AddBonuses(p, t, set, n)
			bonusCache[key] = t
		end
		return bonusCache[key]
	end

	-- a state: slot = the candidate in it; total (stats without the bonuses), extra (a tank's shield), sets
	local function Count(s, slot, c, sign)
		if shieldSpec and slot == 17 and c.loc == "INVTYPE_SHIELD" then s.extra = s.extra + sign * ns.ShieldValue(p, c.stats)
		else ns.AddItem(s.total, c.stats, slot, sign) end
		if c.set then s.sets[c.set] = (s.sets[c.set] or 0) + sign end
	end
	local function Put(s, slot, c)
		if s.slot[slot] then Count(s, slot, s.slot[slot], -1) end
		if c then Count(s, slot, c, 1) end
		s.slot[slot] = c or nil
	end
	local function New(slots)
		local s = { slot = {}, total = {}, extra = 0, sets = {} }
		for slot, c in pairs(slots) do Put(s, slot, c) end
		return s
	end
	local function Value(s, plain)
		if plain then return ns.Value(s.total, p) + s.extra end
		local with = s.total
		for set, n in pairs(s.sets) do
			if n > 1 then
				local b = Bonus(set, n)
				if next(b) then
					if with == s.total then with = {} for k, v in pairs(s.total) do with[k] = v end end
					AddStats(with, b, 1)
				end
			end
		end
		return ns.Value(with, p) + s.extra
	end

	-- the changes to try: an item in a slot; for the hands, the main and the off hand together
	local moves, mains, offs = {}, {}, {}
	for _, c in ipairs(cands) do
		for _, slot in ipairs(ns.LOC[c.loc]) do
			if slot == 16 then mains[#mains + 1] = c
			elseif slot == 17 then
				if c.loc ~= "INVTYPE_WEAPON" or (ns.DualWield(p) and not shieldSpec) then offs[#offs + 1] = c end
			else moves[#moves + 1] = { [slot] = c } end
		end
	end
	for _, m in ipairs(mains) do
		moves[#moves + 1] = { [16] = m, [17] = false, hands = true }
		if m.loc ~= "INVTYPE_2HWEAPON" then
			for _, o in ipairs(offs) do
				if o ~= m then moves[#moves + 1] = { [16] = m, [17] = o, hands = true } end
			end
		end
	end
	if #mains == 0 and not worn[16] then for _, o in ipairs(offs) do moves[#moves + 1] = { [17] = o } end end

	local PAIR = { [11] = 12, [12] = 11, [13] = 14, [14] = 13 }
	-- the state with the change made, and what it had there; nil when the change isn't one, or repeats a ring or trinket
	local function Do(s, m)
		local old, any = {}, false
		for slot, c in pairs(m) do
			if slot ~= "hands" then
				if s.slot[slot] ~= (c or nil) then any = true end
				local other = PAIR[slot] and s.slot[PAIR[slot]]
				if other and c and (other == c or other.id == c.id) then return nil end
			end
		end
		if not any then return nil end
		for slot, c in pairs(m) do
			if slot ~= "hands" then old[slot] = s.slot[slot] or false Put(s, slot, c) end
		end
		return old
	end
	local function Undo(s, old) for slot, c in pairs(old) do Put(s, slot, c) end end

	local function Climb(s)
		local value = Value(s)
		for _ = 1, MAX_STEPS do
			local best, bestValue = nil, value + 0.001
			for _, m in ipairs(moves) do
				local old = Do(s, m)
				if old then
					local v = Value(s)
					if v > bestValue then best, bestValue = m, v end
					Undo(s, old)
				end
			end
			if not best then break end
			Do(s, best)
			value = bestValue
		end
		return s, value
	end

	-- the state with n pieces of a set, by the changes that cost the least
	local function Bring(s, set, n)
		for _ = 1, 20 do
			local have = s.sets[set] or 0
			if have == n then break end
			local best, bestValue
			for _, m in ipairs(moves) do
				local old = Do(s, m)
				if old then
					local now = s.sets[set] or 0
					if (have < n and now > have and now <= n) or (have > n and now < have and now >= n) then
						local v = Value(s, true)
						if not bestValue or v > bestValue then best, bestValue = m, v end
					end
					Undo(s, old)
				end
			end
			if not best then break end
			Do(s, best)
		end
		return s
	end

	-- changes in pairs, around the hit cap: one of the two moves the hit
	local hitCap = ns.Cap(p, "hit")
	local function Pairs(s, value)
		for _ = 1, ROUNDS do
			local found, foundValue = nil, value + 0.001
			for _, a in ipairs(moves) do
				local hit = s.total.hit or 0
				local oldA = not a.hands and Do(s, a)
				if oldA then
					if math.abs((s.total.hit or 0) - hit) > 0.01 then
						for _, b in ipairs(moves) do
							if not b.hands and next(a) ~= next(b) then
								local oldB = Do(s, b)
								if oldB then
									local v = Value(s)
									if v > foundValue then found, foundValue = { a, b }, v end
									Undo(s, oldB)
								end
							end
						end
					end
					Undo(s, oldA)
				end
			end
			if not found then break end
			Do(s, found[1]) Do(s, found[2])
			s, value = Climb(s)
		end
		return s, value
	end

	-- the changes of a state in groups, the biggest gain first: { slots, delta (made alone) }. Each one pays off by
	-- itself; in the same group are only the changes that need each other (asked in game): the two hands when one side
	-- is a two-hander, a set piece that lets another one leave, hit that moves from one slot to another
	local start = New(worn)
	local startValue = Value(start)
	local minGain = math.max(0.5, startValue * MIN_SHARE)
	local function Groups(s)
		local units, all = {}, {}
		for _, slot in ipairs(ns.SLOTS) do
			if s.slot[slot] ~= worn[slot] then all[#all + 1] = slot end
		end
		local function TwoHand(c) return c and c.loc == "INVTYPE_2HWEAPON" end
		local hands = TwoHand(worn[16]) or TwoHand(s.slot[16]) or (s.slot[16] and s.slot[16] == worn[17]) or (s.slot[17] and s.slot[17] == worn[16])
		for _, slot in ipairs(all) do
			if slot == 17 and hands and s.slot[16] ~= worn[16] then table.insert(units[#units], 17)
			else units[#units + 1] = { slot } end
		end
		-- the value with only some of the units changed
		local function With(list)
			local slots = {}
			for slot, c in pairs(worn) do slots[slot] = c end
			for _, u in ipairs(list) do for _, slot in ipairs(u) do slots[slot] = s.slot[slot] end end
			return Value(New(slots)) - startValue
		end
		local function Without(a, b)
			local list = {}
			for _, u in ipairs(units) do if u ~= a and u ~= b then list[#list + 1] = u end end
			return With(list)
		end
		local function Join(a, b)
			local u = {}
			for _, from in ipairs({ a, b }) do for _, slot in ipairs(from) do u[#u + 1] = slot end end
			local out = { u }
			for _, x in ipairs(units) do if x ~= a and x ~= b then out[#out + 1] = x end end
			units = out
		end
		-- two that are worth more together than the sum of both, from what is worn or on top of the rest
		local joined = true
		while joined do
			joined = false
			for i = 1, #units do
				for j = i + 1, #units do
					local a, b = units[i], units[j]
					if With({ a, b }) - With({ a }) - With({ b }) > minGain / 2
						or With(units) - Without(a) - Without(b) + Without(a, b) > minGain / 2 then
						Join(a, b)
						joined = true
						break
					end
				end
				if joined then break end
			end
		end
		-- what isn't worth it alone goes with the one it does best with
		while #units > 1 do
			local weak
			for _, u in ipairs(units) do if With({ u }) < minGain / 2 then weak = u break end end
			if not weak then break end
			local mate, most
			for _, u in ipairs(units) do
				if u ~= weak then
					local more = With({ weak, u }) - With({ u })
					if not most or more > most then mate, most = u, more end
				end
			end
			Join(weak, mate)
		end
		local out = {}
		for _, u in ipairs(units) do
			local place = {}
			for i, slot in ipairs(ns.SLOTS) do place[slot] = i end
			table.sort(u, function(a, b) return place[a] < place[b] end)
			out[#out + 1] = { slots = u, delta = With({ u }) }
		end
		table.sort(out, function(a, b) return a.delta > b.delta or (a.delta == b.delta and a.slots[1] < b.slots[1]) end)
		return out
	end

	local best, bestValue = Climb(New(worn))
	if hitCap then best, bestValue = Pairs(best, bestValue) end
	local owned = {}
	for set, n in pairs(wornSets) do owned[set] = n end
	for _, c in ipairs(cands) do if c.set and not c.worn then owned[c.set] = (owned[c.set] or 0) + 1 end end
	for _ = 1, ROUNDS do
		local before, from = bestValue, best.slot
		for set, n in pairs(owned) do
			local tries = { 0 }
			for _, b in ipairs(ns.SetBonuses(set)) do
				if b.need <= n and next(b.stats) and tries[#tries] ~= b.need then tries[#tries + 1] = b.need end
			end
			if #tries > 1 then
				for _, k in ipairs(tries) do
					local s, v = Climb(Bring(New(from), set, k))
					-- the pairs take the longest: only where it is close
					if hitCap and v > bestValue * CLOSE then s, v = Pairs(s, v) end
					if v > bestValue + 0.001 then best, bestValue = s, v end
				end
			end
		end
		if bestValue <= before + 0.001 then break end
	end

	-- what hardly changes anything goes back to what is worn: one change alone, or two that only pay off together (a
	-- set piece in one slot so that another one can leave)
	for _ = 1, MAX_STEPS do
		local changed = {}
		for _, slot in ipairs(ns.SLOTS) do
			if slot ~= 17 and (best.slot[slot] ~= worn[slot] or (slot == 16 and best.slot[17] ~= worn[17])) then changed[#changed + 1] = slot end
		end
		local back, backValue
		for i, a in ipairs(changed) do
			for j = i, #changed do
				local m = {}
				for _, slot in ipairs({ a, changed[j] }) do
					m[slot] = worn[slot] or false
					if slot == 16 then m[17] = worn[17] or false end
				end
				local old = Do(best, m)
				if old then
					local v = Value(best)
					if v > bestValue - minGain and (not backValue or v > backValue) then back, backValue = m, v end
					Undo(best, old)
				end
			end
		end
		if not back then break end
		Do(best, back)
		bestValue = backValue
	end

	-- a ring, trinket or weapon that only changed places goes back to its own
	for _, pair in ipairs({ { 11, 12 }, { 13, 14 } }) do
		local a, b = pair[1], pair[2]
		local x, y = best.slot[a], best.slot[b]
		if (x and x == worn[b]) or (y and y == worn[a]) then
			Put(best, a, nil) Put(best, b, x) Put(best, a, y)
		end
	end
	return best, bestValue - startValue, start, Groups(best)
end

-- { changes = { { slot, link, id, where = "bag" | "bank" | "worn", old, old2 (links) } }, delta, pct, diff, lost, gained,
--   sets = { { set, n, was (pieces now), bonuses = the ones it keeps, moved } }, hit, hitNow, groups = the same for each
--   group of changes, made alone }; nil while something is still loading, or when nothing beats what is worn. Kept
-- until the items, the spec or the talents change.
local kept
function ns.BestSetup(p)
	local eq, _, value, missing = ns.Base(p)
	if missing > 0 then return nil end
	local owned = ns.Owned()
	local key = { p.spec.key, p.level, ns.Cap(p, "hit") or 0, ns.Cap(p, "def") or 0 }
	for _, slot in ipairs(ns.SLOTS) do key[#key + 1] = eq[slot] and eq[slot].link or "-" end
	for _, o in ipairs(owned) do key[#key + 1] = o.where .. o.link end
	key = table.concat(key, ";")
	if kept and kept.key == key then return kept.result end

	local worn, cands = {}, {}
	for slot, e in pairs(eq) do
		local _, loc = ns.Instant(e.link)
		local c = { link = e.link, id = e.id, loc = loc, stats = ns.ItemStats(e.link), set = ns.SetID(e.link), worn = true, where = "worn" }
		worn[slot] = c
		-- a worn weapon can change hands; the rest only stays or goes
		if loc and ns.LOC[loc] then cands[#cands + 1] = c end
	end
	for _, o in ipairs(owned) do
		if ns.CanWear(p, o.link) and not ns.WrongKind(p, eq, o.link) then
			local stats, set = ns.ItemStats(o.link), ns.SetID(o.link)
			if not stats or set == nil then return nil end
			local _, loc = ns.Instant(o.link)
			if (p.spec.shield and loc == "INVTYPE_SHIELD") or not ns.WrongRole(p, stats) then
				cands[#cands + 1] = { link = o.link, id = o.id, loc = loc, stats = stats, set = set, where = o.where }
			end
		end
	end

	local wornSets = ns.WornSets(eq)
	local best, delta, start, groups = Search(p, eq, worn, cands, wornSets)
	local hitNow = (start.total.hit or 0) + (ns.SetTotal(p, eq).hit or 0)
	-- what changing these slots gives
	local function Describe(slots, gain)
		local r = { changes = {}, delta = gain, pct = value > 0 and gain / value * 100 or 0, diff = {}, sets = {} }
		local sets, moved, on = {}, {}, {}
		for set, n in pairs(wornSets) do sets[set] = n end
		for _, slot in ipairs(slots) do on[slot] = true end
		for _, slot in ipairs(slots) do
			local c, old = best.slot[slot], worn[slot]
			for _, x in ipairs({ c or false, old or false }) do
				if x and x.set then
					sets[x.set] = (sets[x.set] or 0) + (x == c and 1 or -1)
					moved[x.set] = true
				end
			end
			if c then
				local change = { slot = slot, link = c.link, id = c.id, where = c.where, set = c.set,
					old = old and old.link, twoHand = c.loc == "INVTYPE_2HWEAPON" }
				-- both hands for one weapon, or the other way round
				if change.twoHand and worn[17] then change.old2 = worn[17].link end
				if slot == 17 and not old and on[16] and worn[16] then change.old = worn[16].link end
				r.changes[#r.changes + 1] = change
				ns.AddItem(r.diff, c.stats, slot, 1)
			end
			if old then ns.AddItem(r.diff, old.stats, slot, -1) end
		end
		local change = Between(p, wornSets, sets)
		r.lost, r.gained = change and change.lost, change and change.gained
		if change then AddStats(r.diff, change.stats, 1) end
		for set, n in pairs(sets) do
			local active, was = {}, wornSets[set] or 0
			for _, b in ipairs(ns.SetBonuses(set)) do if math.min(n, was) >= b.need then active[#active + 1] = b end end
			if #active > 0 then r.sets[#r.sets + 1] = { set = set, n = n, was = was, bonuses = active, moved = moved[set] } end
		end
		table.sort(r.sets, function(a, b) return a.n > b.n or (a.n == b.n and a.set < b.set) end)
		r.hitNow = hitNow
		r.hit = hitNow + (r.diff.hit or 0)
		return r
	end
	local changed = {}
	for _, slot in ipairs(ns.SLOTS) do if best.slot[slot] ~= worn[slot] then changed[#changed + 1] = slot end end
	local result = Describe(changed, delta)
	result.groups = {}
	for i, g in ipairs(groups) do result.groups[i] = Describe(g.slots, g.delta) end
	if #result.changes == 0 or delta <= 0 then result = nil end
	kept = { key = key, result = result }
	return result
end
end
