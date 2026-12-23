-- Gear from the auction house: what Auctionator saw on this realm in the last days that the character can wear now
-- and that beats what is worn. Auctionator keeps one entry per item ("12345") and per random suffix
-- ("gr:12345:4", 4 = "of the Owl", the bonus id in Auctionator.Utilities.SuffixBonusIDs), with the cheapest price
-- of its last scan. The list is built a few items per frame (there are thousands), kept until the gear, level,
-- spec or Auctionator's data change (it tells when a scan or search ends), or until ns.AuctionReload (the button on
-- the Equipamentos tab), and the window redraws when it is ready.
--   ns.AuctionUpgrades(p, skip, listsReady) list, state, progress
--     list: { link, id, key, slot, delta, pct, diff, price, age, minLevel }
--     state: nil (no Auctionator) | "lists" (waiting for the lists above to load) | "building" | "ready"
--     progress: { phase = "read" | "compare", done, total, pass }
local _, ns = ...

local DAYS = 7        -- seen on the auction house in the last 7 days
local KEYS_STEP = 400 -- Auctionator entries looked at per frame
local ITEMS_STEP = 40 -- items compared per frame
local MIN_QUALITY = 3 -- blue and up (with greens too the search took long and the list kept changing in game)
local RETRIES = 3     -- more passes for items the game sent late; the list shows after the last one
local LISTS_WAIT = 15 -- seconds to wait for the lists above before searching anyway (some items never load)

local function DB()
	local d = Auctionator and Auctionator.Database
	if d and type(d.db) == "table" then return d end
end

local function Call(d, method, ...)
	local fn = d[method]
	if type(fn) ~= "function" then return nil end
	local ok, v = pcall(fn, d, ...)
	if ok then return v end
end

-- suffix number in the key -> the bonus id that makes the game show that suffix
local suffixBonus
local function SuffixBonus(index)
	if not suffixBonus then
		suffixBonus = {}
		local t = Auctionator and Auctionator.Utilities and Auctionator.Utilities.SuffixBonusIDs
		for bonus, i in pairs(type(t) == "table" and t or {}) do suffixBonus[i] = suffixBonus[i] or bonus end
	end
	return suffixBonus[index]
end

-- an Auctionator key -> item id and what to read the stats from (nil for keys that aren't items). The suffix
-- link is the one Auctionator itself builds to name the suffix.
local function KeyLink(key)
	local id = tonumber(key)
	if id then return id, id end
	local gid, index = tostring(key):match("^gr:(%d+):(%d+)$")
	if not gid then return nil end
	local bonus = SuffixBonus(tonumber(index))
	if not bonus then return nil end
	return tonumber(gid), "item:" .. gid .. string.rep(":", 12) .. "1:" .. bonus
end

-- items this search looked up; their arrival doesn't redraw the window unless the lists asked for them too
local asked = {}
function ns.AuctionOnly(id)
	return id ~= nil and asked[id] and not ns.Requested(id) or false
end

-- gear by item string without the name: the name in a link is empty while the game has the item out of its
-- memory, and that made the search start over and over (seen in game)
-- what the last search did with each item it looked at, for /wellgeared porque: "old" (days), "missing",
-- "quality", "level", "role", "twohand", "offhand", "armor", "worse" (pct), "better" (pct)
local reasons = {}
local function Note(id, why, n) reasons[id] = { why = why, n = n } end

-- goes up when Auctionator's prices change: a scan of items it already knew keeps the number of entries (seen in game)
local dataVersion = 0

local function Signature(p, eq, d)
	local parts = { p.spec.key, p.level, dataVersion, ns.LevelsBelow() }
	for slot = 1, 19 do
		local link = eq[slot] and eq[slot].link
		parts[#parts + 1] = link and (link:match("item:[%-%d:]+") or link) or ""
	end
	local n = 0
	for _ in pairs(d.db) do n = n + 1 end
	parts[#parts + 1] = n
	return table.concat(parts, "|")
end

-- sig: what the list is for; building: the sig of the build under way (an older build stops by itself);
-- who: spec and level the list is for (another spec or level starts from an empty list; new gear or new
-- auction data keep the old list on screen until the new one is ready); retries: passes for items the game sent late
local state = { sig = nil, who = nil, list = nil, building = nil, retries = 0, progress = {}, waitSince = nil, ticking = false }

local function Now() return (GetTime and GetTime()) or time() end

-- while searching (or waiting for the lists), a redraw every second for the progress line
local function Tick()
	if state.ticking then return end
	state.ticking = true
	C_Timer.After(1, function()
		state.ticking = false
		if (state.building or state.waitSince) and ns.Refresh then ns.Refresh() end
	end)
end

local Eval
-- the end of a pass: items the game hadn't sent get another pass a little later, only them (Auctionator's data
-- isn't read again); after the last pass the new list replaces the one on screen, once
local function Finish(p, d, sig, list, missing)
	ns.debug.ahWaiting, ns.debug.ahResults = #missing, #list
	if state.sig ~= sig then return end
	if #missing > 0 and state.retries < RETRIES then
		state.retries = state.retries + 1
		C_Timer.After(3, function() if state.sig == sig then Eval(p, d, sig, missing, list) end end)
		return
	end
	state.building = nil
	table.sort(list, function(a, b) return a.delta > b.delta end)
	state.list = list
	if ns.Refresh then ns.Refresh() end
end

-- compares the candidates with what is worn, a few per frame; the ones the game hasn't sent go to missing
function Eval(p, d, sig, candidates, list)
	local eq, base, value = ns.Base(p)
	local minGain = math.max(0.5, value * 0.002)
	local missing, j = {}, 0
	local prog = { phase = "compare", done = 0, total = #candidates, pass = state.retries + 1 }
	state.progress = prog
	local function Step()
		if state.sig ~= sig then return end
		for _ = 1, ITEMS_STEP do
			j = j + 1
			local c = candidates[j]
			prog.done = j - 1
			if not c then return Finish(p, d, sig, list, missing) end
			-- quality and level from the base item: the same for every suffix, one request per item instead of one
			-- per suffix (seen in game: 3500 suffix versions never came); only the stats need the suffix version
			local name, _, quality = ns.Info(c.id)
			if not name then
				if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, c.id) end
				missing[#missing + 1] = c
				Note(c.id, "missing")
			elseif (quality or 0) < MIN_QUALITY then
				Note(c.id, "quality")
			else
				local minLevel = ns.ReqLevel(c.id)
				if not (minLevel and minLevel <= p.level) then
					Note(c.id, "level", minLevel)
				elseif ns.TooLow(p, minLevel) then
					Note(c.id, "low", minLevel)
				else
					local best, wait, why = ns.Compare(p, eq, base, value, c.link)
					if wait then
						missing[#missing + 1] = c
						Note(c.id, "missing")
					elseif why then
						Note(c.id, why)
					elseif best and best.delta > minGain then
						best.link, best.id, best.key, best.minLevel, best.age = c.link, c.id, c.key, minLevel, c.age
						best.price = Call(d, "GetPrice", c.key)
						list[#list + 1] = best
						Note(c.id, "better", best.pct)
					else
						Note(c.id, "worse", best and best.pct)
					end
				end
			end
		end
		C_Timer.After(0, Step)
	end
	C_Timer.After(0, Step)
end

-- reads Auctionator's entries once, a few hundred per frame: the items this character can wear, seen lately
local function Build(p, d, sig)
	state.building = sig
	ns.debug.ahBuilds = (ns.debug.ahBuilds or 0) + 1
	local keys = {}
	for key in pairs(d.db) do keys[#keys + 1] = key end
	local candidates, i = {}, 0
	local prog = { phase = "read", done = 0, total = #keys, pass = 1 }
	state.progress = prog
	local function Step()
		if state.sig ~= sig then return end
		for _ = 1, KEYS_STEP do
			i = i + 1
			prog.done = i - 1
			local key = keys[i]
			if not key then
				ns.debug.ahCandidates = #candidates
				return Eval(p, d, sig, candidates, {})
			end
			local id, link = KeyLink(key)
			if id then
				local _, loc, _, classID = ns.Instant(id)
				if ns.LOC[loc or ""] and (classID == 2 or classID == 4) and ns.CanWear(p, id, true) then
					local age = Call(d, "GetPriceAge", key)
					if age and age <= DAYS then
						candidates[#candidates + 1] = { key = key, id = id, link = link, age = age }
						asked[id] = true
					else
						Note(id, "old", age)
					end
				end
			end
		end
		C_Timer.After(0, Step)
	end
	C_Timer.After(0, Step)
end

-- searches again with Auctionator's data of now (a search under way goes on instead)
function ns.AuctionReload()
	if not DB() or state.building then return end
	dataVersion = dataVersion + 1
	if ns.Refresh then ns.Refresh() end
end

-- Auctionator says when a scan or a search on the auction house changed its prices; a page of results after the
-- other counts once, 2 seconds after the last
local updates = 0
local function PricesChanged()
	updates = updates + 1
	local mine = updates
	C_Timer.After(2, function()
		if mine ~= updates then return end
		dataVersion = dataVersion + 1
		if ns.Refresh then ns.Refresh() end
	end)
end
ns.OnReady(function()
	local v1 = Auctionator and Auctionator.API and Auctionator.API.v1
	if v1 and v1.RegisterForDBUpdate then pcall(v1.RegisterForDBUpdate, "Well Geared", PricesChanged) end
end)

-- is there Auctionator data to search?
function ns.HasAuctionData() return DB() ~= nil end

-- one line for /wellgeared porque: what the auction house search did with the item
function ns.AuctionWhy(id)
	local T = ns.T
	local d = DB()
	if not d then return nil end
	local price, age = ns.AuctionPrice(id)
	local seen = price and string.format(T("visto há %d dias por %s", "seen %d days ago for %s"), age or 0, ns.Money(price))
		or T("sem preço do item base (pode estar só com sufixo)", "no price for the base item (it may only have suffix versions)")
	local r = reasons[id]
	local what
	if not r then what = T("a busca não olhou o item (fora dos dados do Auctionator, ou você não pode usá-lo)", "the search didn't look at it (not in Auctionator's data, or you can't wear it)")
	elseif r.why == "old" then what = string.format(T("ficou de fora: visto há %s dias, o limite é %d", "left out: seen %s days ago, the limit is %d"), tostring(r.n), DAYS)
	elseif r.why == "missing" then what = T("ficou de fora: o jogo não mandou os dados a tempo", "left out: the game didn't send its data in time")
	elseif r.why == "quality" then what = T("ficou de fora: abaixo de azul", "left out: below blue")
	elseif r.why == "level" then what = string.format(T("ficou de fora: nível %s", "left out: level %s"), tostring(r.n))
	elseif r.why == "low" then what = string.format(T("ficou de fora: nível %s, abaixo do limite das opções", "left out: level %s, below the limit in the options"), tostring(r.n))
	elseif r.why == "role" then what = T("ficou de fora: item de conjurador", "left out: a caster's item")
	elseif r.why == "twohand" then what = T("ficou de fora: arma de duas mãos", "left out: a two-hander")
	elseif r.why == "offhand" then what = T("ficou de fora: a mão secundária é do escudo", "left out: the off hand is for the shield")
	elseif r.why == "armor" then what = T("ficou de fora: tecido ou couro", "left out: cloth or leather")
	elseif r.why == "worse" then what = string.format(T("ficou de fora: não ganha do equipado (%s)", "left out: doesn't beat what you wear (%s)"), r.n and string.format("%+.1f%%", r.n) or "-")
	else what = string.format(T("entrou na busca: %+.1f%% (no leilão aparece o melhor de cada espaço)", "made the search: %+.1f%% (the auction section shows the best per slot)"), r.n or 0) end
	return T("  leilão: ", "  auction house: ") .. seen .. "; " .. what
end

-- an item's cheapest price in Auctionator's last scan of it, and how many days ago that was (nil when never seen;
-- not the vendor price ns.Price falls back to)
function ns.AuctionPrice(id)
	local d = DB()
	if not (d and id) then return nil end
	local price = Call(d, "GetPrice", tostring(id))
	if type(price) ~= "number" or price <= 0 then return nil end
	return price, Call(d, "GetPriceAge", tostring(id))
end

-- the best per slot (rings and trinkets count as one slot); items in skip (already in the lists) left out
-- listsReady: the lists above have every item; the search waits for them (it asks the game for many items and
-- theirs would come in late), up to LISTS_WAIT seconds
function ns.AuctionUpgrades(p, skip, listsReady)
	local d = DB()
	if not d then return nil end
	local sig = Signature(p, ns.Equipped(), d)
	local defer = false
	if sig ~= state.sig and not listsReady then
		state.waitSince = state.waitSince or Now()
		defer = Now() - state.waitSince < LISTS_WAIT
		if defer then Tick() end
	end
	if defer then
		-- another spec or level: the old list doesn't apply
		if state.who ~= p.spec.key .. "|" .. p.level then state.list = nil end
	elseif sig ~= state.sig then
		state.waitSince = nil
		local who = p.spec.key .. "|" .. p.level
		if who ~= state.who then state.list, state.who = nil, who end
		state.sig, state.retries = sig, 0
		Build(p, d, sig)
	end
	if state.building then Tick() end
	if not state.list then return {}, state.building and "building" or "lists", state.progress end
	local out, perSlot = {}, {}
	for _, u in ipairs(state.list) do
		local slotKey = ns.SlotGroup(u)
		if not (skip and skip[u.id]) and not perSlot[slotKey] then
			perSlot[slotKey] = true
			out[#out + 1] = u
		end
	end
	return out, state.building and "building" or "ready", state.progress
end

