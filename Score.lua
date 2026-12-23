-- Well Geared: how good an item is for the chosen spec, and the lists behind each tab.
-- The value of a set of gear is sum(stat * weight) over all slots, with hit (and Defense for tanks) counted
-- at full weight only up to the cap; above it a stat is worth weight * after (Data.lua, D.SPECS).
-- An item's gain = value(gear with the item) - value(gear now). Enchants don't count (the game's stat
-- table leaves them out), so a swap may lose the old item's enchant: the window says so.
local _, ns = ...
local D = ns.Data
local T = ns.T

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
function ns.CanWear(p, item, ignoreLevel)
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
			if p.level < at then return false, "level", at end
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
	return true
end

----------------------------------------------------------------------------------------------------
-- value of a set

-- the cap of a stat for this character (p from ns.Player): only at 60, for raid bosses
local function Cap(p, key)
	local c = p.level >= 60 and p.spec.caps and p.spec.caps[key]
	if not c then return nil end
	return c.cap, c.after
end
ns.Cap = Cap

-- the spec's stat weights at a level: its own order while levelling
local function Weights(spec, level)
	return level < 60 and D.LEVEL_W[spec.key] or spec.w
end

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

-- stat totals of what is worn; missing = how many items the game hasn't sent yet
function ns.Totals(eq)
	local total, missing = {}, 0
	for slot, e in pairs(eq) do
		local s = ns.ItemStats(e.link)
		if s then Add(total, s, slot, 1) else missing = missing + 1 end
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

-- an item the spec doesn't fight in: "twohand" (a two-hander for a spec with two weapons, unless one is worn) |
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
	if loc == "INVTYPE_2HWEAPON" then
		if p.spec.dualWield and DualWield(p) and not (eq[16] and IsTwoHand(eq[16].link)) then return "twohand" end
	elseif classID == 4 and loc ~= "INVTYPE_CLOAK" and p.spec.minArmor and sub and sub >= 1 and sub < p.spec.minArmor then
		if not OnOwnList(p.spec, id) then return "armor" end
	end
end

-- the best slot for an item: { slot, delta, pct, diff (stat changes) }; nil when it can't go anywhere or
-- its stats aren't known yet (second value true = waiting for the game; third "role" = a caster's item for a
-- spec that uses no caster stat, or ns.WrongKind's answer)
function ns.Compare(p, eq, base, baseValue, item)
	local kind = ns.WrongKind(p, eq, item)
	if kind then return nil, false, kind end
	local stats = ns.ItemStats(item)
	if not stats then return nil, true end
	if ns.WrongRole(p, stats) then return nil, false, "role" end
	local id, loc = ns.Instant(item)
	local slots = LOC[loc or ""]
	if not slots then return nil end
	local best
	for _, slot in ipairs(slots) do
		local ok = true
		if slot == 17 then
			if loc == "INVTYPE_WEAPON" and not DualWield(p) then ok = false end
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
			if not best or delta > best.delta then
				best = { slot = slot, delta = delta, diff = diff, pct = baseValue > 0 and delta / baseValue * 100 or 0,
					twoHand = loc == "INVTYPE_2HWEAPON" }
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
	local base, missing = ns.Totals(eq)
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

function ns.Upgrades(p)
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
		if (not e.faction or e.faction == p.faction) and (not e.class or e.class == p.class) and not tags[e.id] then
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
		elseif item and not equippedIDs[id] and (pvp or item.src.kind ~= "pvp") then
			-- the item's own required level is checked below
			local can, why = ns.CanWear(p, id, true)
			if why == "level" then later = later + 1 end
			if can then
				local minLevel = ns.ReqLevel(id)
				if not minLevel then
					ns.Request(id)
					waiting = waiting + 1
					waitKinds[item.src.kind or "drop"] = (waitKinds[item.src.kind or "drop"] or 0) + 1
				elseif minLevel > p.level + 5 then
					later = later + 1
				else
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

-- the "where to look" hints for this level (battlegrounds only when PvP items are on)
-- (a dungeon's set is named only to the classes or role it is for: a warrior was told about a mage set)
local function SetFor(set, p)
	if not (set and p and p.spec) then return false end
	if set.role and p.spec.role ~= set.role then return false end
	if set.classes and not set.classes[p.class] then return false end
	if set.specs and p.class == "DRUID" and not set.specs[p.spec.key] then return false end
	return true
end

-- second result: the next ones, for later levels
function ns.WhereHints(level, p)
	local out, later = {}, {}
	local pvp = ns.PvPOn()
	for _, h in ipairs(D.WHERE) do
		if level <= h.to and (pvp or not h.pvp) then
			local list = level >= h.from - 3 and out or later
			list[#list + 1] = h.text .. (SetFor(h.set, p) and (": " .. h.set.text) or "")
		end
	end
	return out, later
end

-- the places and reputations that give the most upgrades (list from ns.Upgrades, biggest gain first), one row each:
-- { place = name } or { rep = D.REP_NEED entry, place = the item's "where to get it" }, items = the upgrades there. In the order
-- of each place's biggest gain. Auction house, crafted and Tier 0.5 items aren't in a place to go to.
local NOWHERE = { world = true, craft = true, t05 = true }
function ns.WhereToGo(list)
	local out, byKey = {}, {}
	for _, u in ipairs(list) do
		local src = u.item.src
		local need = D.REP_NEED and D.REP_NEED[u.id]
		local key, place
		if need then
			key, place = "rep" .. need.faction .. ":" .. need.standing, src.text
		elseif not NOWHERE[src.kind] then
			-- the place named first in it ("Everlook (Winterspring)" before "Winterspring")
			local at
			for _, z in pairs(D.Z) do
				local i = src.text:find(z, 1, true)
				if i and (not at or i < at or (i == at and #z > #place)) then at, place = i, z end
			end
			key = place
		end
		if key then
			local row = byKey[key]
			if not row then
				row = { place = place, rep = need, items = {} }
				byKey[key] = row
				out[#out + 1] = row
			end
			row.items[#row.items + 1] = u
		end
	end
	return out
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

-- what an enchant costs: for sale, or its reagents when all have a price; the cheaper of both, nil when unknown
local function Cost(id)
	local def = D.ENCH[id]
	local sale = ns.EnchantAuction(id)
	local r = def and ((def.spell and D.ENCH_CRAFT and D.ENCH_CRAFT[id]) or (def.item and D.CRAFT and D.CRAFT[id]))
	local made, missing
	if r then made, missing = ns.MatsCost(r.mats) end
	if made and (missing > 0 or made <= 0) then made = nil end
	return (sale and made and math.min(sale, made)) or sale or made
end

-- does it go on the worn item, at the character's level?
local function Fits(p, id, worn)
	local def = D.ENCH[id]
	if not def or (def.level or 1) > p.level then return false end
	local itemLevel = worn and select(5, ns.Info(worn))
	return not (def.ilvl and itemLevel and itemLevel < def.ilvl)
end

-- the low-cost enchant of a slot: the first one that can be bought ready on the auction house, else the first one
-- the character's level and the worn item allow; never one that costs as much as the best (asked in game)
local function LowEnchant(p, list, best, worn)
	local top, first = Cost(best), nil
	for _, id in ipairs(list or {}) do
		if id ~= best and Fits(p, id, worn and worn.link) then
			local sale = ns.EnchantAuction(id)
			if sale and not (top and sale >= top) then return id end
			local cost = Cost(id)
			if not first and not (top and cost and cost >= top) then first = id end
		end
	end
	return first
end

-- one row per slot the spec enchants and the character wears there:
--   low = the low-cost suggestion (nil when the slot has none);
--   state = "none" (no enchant) | "best" | "low" (one of the low-cost ones) | "alt" (the list's other option) |
--   "other" (an enchant we don't recognize); text = its line;
--   now = the enchant it has, when recognized;
--   fromRole = the spec's list leaves this slot out (the role's best is used)
function ns.Enchants(p)
	local eq = ns.Equipped()
	local out = {}
	for _, e in ipairs(D.ENCHANTS[p.spec.key] or {}) do
		local key, best, alt = e[1], e[2], e[3]
		local lows = D.ENCH_LOW[p.spec.key] and D.ENCH_LOW[p.spec.key][key] or {}
		local slot = D.ENCH_SLOT[key]
		local worn = eq[slot]
		if Applies(key, eq) and (worn or not e[4]) then
			local row = { key = key, slot = slot, best = best, alt = alt, lows = lows, low = LowEnchant(p, lows, best, worn),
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
						if row.state == "other" and Matches(alt, row.text) then row.state, row.now = "alt", alt end
					end
				end
			end
			out[#out + 1] = row
		end
	end
	return out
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
			if e.state ~= "alt" and e.alt then ids[#ids + 1] = e.alt end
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

function ns.Consumables(p)
	local c = D.CONSUMABLES[p.spec.key] or { best = {}, low = {} }
	local function List(ids)
		local out = {}
		for _, id in ipairs(ids) do
			local def = D.CONS[id]
			if def then
				local name, _, quality = ns.Info(id)
				-- the level it is for: like gear, the game often gives no requirement here (Juju Power showed none)
				local minLevel = ns.ReqLevel(id)
				if not name then ns.Request(id) end
				local have, inBank = ns.Count(id)
				out[#out + 1] = { id = id, cat = def[1], fx = def[2], name = name, quality = quality, minLevel = minLevel, have = have, inBank = inBank }
			end
		end
		return out
	end
	return List(c.best), List(c.low)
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
