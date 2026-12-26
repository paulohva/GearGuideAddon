-- Score tab: reads the character that is playing and keeps the facts in WellGearedDB.score:
--   chars[guid]  what each character has (gear, professions, reputations, runs, time played...)
--   account      what belongs to the whole account (Legacy)
-- Only reads: nothing here changes the game's settings, and nothing runs in combat.
local _, ns = ...
local CS = ns.CS
local Plain = ns.Plain

local store, me
local bankOpen = false

----------------------------------------------------------------------------------------------------
-- helpers

-- every value the function gives (ns.Try stops at 11: an achievement's 13th and an item's 16th are needed here)
local function Try(fn, ...)
	if type(fn) ~= "function" then return nil end
	return (function(ok, ...) if ok then return ... end end)(pcall(fn, ...))
end
CS.Try = Try

local function Number(v)
	v = Plain(v)
	if type(v) == "string" then v = v:gsub("[,%.%s]", "") end
	return tonumber(v)
end

-- a gold statistic is a text with the coins' icons ("12|T...UI-GoldIcon...|t 34|T...UI-SilverIcon...|t"): in copper
local function Money(v)
	v = Plain(v)
	if type(v) ~= "string" then return tonumber(v) end
	v = v:gsub("(%d)[%.,](%d%d%d)", "%1%2")
	local total, amounts = nil, {}
	for amount, icon in v:gmatch("(%d+)%s*|[TA](.-)|[ta]") do
		icon = icon:lower()
		local unit = icon:find("gold") and 10000 or icon:find("silver") and 100 or icon:find("copper") and 1
		amounts[#amounts + 1] = tonumber(amount)
		if unit then total = (total or 0) + tonumber(amount) * unit end
	end
	if not total and #amounts == 3 then total = amounts[1] * 10000 + amounts[2] * 100 + amounts[3] end
	return total
end
CS.Money = Money

function CS.Store() return store end
function CS.Me() return me end

-- seconds played, counting this session for the character that is playing
function CS.Played(c)
	if not c.played then return nil end
	if c == me and CS.playedAt then return c.played + (GetTime() - CS.playedAt) end
	return c.played
end

----------------------------------------------------------------------------------------------------
-- items

local GetInfo = C_Item and C_Item.GetItemInfo or GetItemInfo
local GetInstant = C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
local GetLevel = C_Item and C_Item.GetDetailedItemLevelInfo or GetDetailedItemLevelInfo

-- what's worn; second result true when the game hasn't loaded an item yet
local function ScanEquipment()
	local out, missing = {}, false
	for _, slot in ipairs(ns.SLOTS) do
		local link = Plain(Try(GetInventoryItemLink, "player", slot))
		if link then
			local name, _, quality, level, _, _, _, _, equip, icon, _, _, _, _, _, set = Try(GetInfo, link)
			local id = Try(GetInstant, link)
			if name and id then
				out[#out + 1] = { id = id, slot = slot, name = name, q = quality or 1, lvl = Number((Try(GetLevel, link))) or level or 0,
					link = link, icon = icon, set = set, two = equip == "INVTYPE_2HWEAPON" or nil }
			else
				missing = true
			end
		end
	end
	return out, missing
end

-- the gear in these bags worth remembering: tier pieces, epics, legendaries
local function ScanGear(bags)
	local out = { list = {} }
	local CC = C_Container
	if not CC then return nil end
	local slots = 0
	for _, bag in ipairs(bags) do
		local size = Try(CC.GetContainerNumSlots, bag) or 0
		slots = slots + size
		for slot = 1, size do
			local info = Try(CC.GetContainerItemInfo, bag, slot)
			local id = info and Plain(info.itemID)
			if id then
				local _, _, _, _, _, class = Try(GetInstant, id)
				local quality = Plain(info.quality) or 0
				if class == 2 or class == 4 then -- weapon, armor
					local set = select(16, Try(GetInfo, id))
					if quality >= 4 or CS.TIER_ITEMS[id] or CS.TIER_SETS[set or 0] then
						local link = Plain(info.hyperlink)
						out.list[#out.list + 1] = { id = id, set = set, q = quality, link = link, icon = Plain(info.iconFileID),
							name = Plain(info.itemName) or (link and link:match("%[(.-)%]")), lvl = Number((Try(GetLevel, link or id))) }
					end
				end
			end
		end
	end
	return slots > 0 and out or nil -- no slots at all: the bags aren't there yet
end

local function ScanBank()
	if not (me and bankOpen) then return end
	local gear = ScanGear(ns.BankBagIDs())
	if gear then me.bank, me.bankAt = gear, time() end
end

----------------------------------------------------------------------------------------------------
-- skills, reputations, Legacy, statistics

local function ScanSkills()
	local get = C_SkillInfo and C_SkillInfo.GetSkillLineInfoByID
	local list = {}
	local function Add(ids, secondary)
		for _, id in ipairs(ids) do
			local info = Try(get, id)
			local rank = info and Plain(info.rank)
			if rank and rank > 0 then
				list[#list + 1] = { id = id, name = Plain(info.name), rank = rank, max = Plain(info.maxRank), secondary = secondary }
			end
		end
	end
	Add(CS.PROFS)
	Add(CS.SECONDARY, true)
	-- the list can be empty right after a loading screen: keep the last one then
	if #list > 0 or not me.skills then me.skills = list end

	local info = Try(get, CS.RIDING)
	local riding = info and Plain(info.rank) or 0
	for spell, rank in pairs(CS.RIDING_SPELLS) do
		if Try(IsPlayerSpell or IsSpellKnown, spell) then riding = math.max(riding, rank) end
	end
	me.riding = math.max(me.riding or 0, riding)
end

local function ScanReputations()
	local get = C_Reputation and C_Reputation.GetFactionDataByID
	if not get then return end
	local list = {}
	for _, id in ipairs(CS.FACTIONS) do
		local f = Try(get, id)
		local reaction = f and Plain(f.reaction)
		if reaction and reaction >= 5 then
			list[#list + 1] = { id = id, name = Plain(f.name), r = reaction,
				at = (Plain(f.currentStanding) or 0) - (Plain(f.currentReactionThreshold) or 0),
				of = (Plain(f.nextReactionThreshold) or 0) - (Plain(f.currentReactionThreshold) or 0) }
		end
	end
	if #list > 0 or not me.reps then me.reps = list end
end

local function EarnedByMe(ids)
	local n = 0
	for _, id in ipairs(ids) do
		if Plain((select(13, Try(GetAchievementInfo, id)))) then n = n + 1 end
	end
	return n
end

local function ScanTracks()
	-- what is earned is never lost: a read before the data arrives (0) doesn't erase anything
	me.zones = math.max(me.zones or 0, EarnedByMe(CS.EXPLORE))
	local renown = C_MajorFactions and C_MajorFactions.GetCurrentRenownLevel
	-- the Legacy points are the account's, shared by its characters (the achievements that give them: one point each);
	-- the PvP rank is the character's, and it goes down between seasons
	store.account.legacy = math.max(store.account.legacy or 0, Number((Try(renown, CS.LEGACY_FACTION))) or 0, EarnedByMe(CS.LEGACY))
	-- how many there are to earn, as the game's own Legacy window counts them (65 at launch)
	local most = Number((Try(C_Traits and C_Traits.GetMaxAvailableTraitCurrency, CS.LEGACY_CURRENCY, false)))
	if most and most > 0 then store.account.legacyMax = most end
	me.pvpRank = math.max(me.pvpRank or 0, Number((Try(renown, CS.PVP_FACTION))) or 0)
end

local function ScanStatistics()
	if not GetStatistic then return end
	me.stats = me.stats or {}
	local function Read(id)
		local value = Number((Try(GetStatistic, id)))
		if value and value > (me.stats[id] or 0) then me.stats[id] = value end
	end
	for _, id in pairs(CS.STAT) do Read(id) end
	me.earned = me.earned or {}
	for key, id in pairs(CS.GOLD_STAT) do
		local copper = Money((Try(GetStatistic, id)))
		if copper and copper > (me.earned[key] or 0) then me.earned[key] = copper end
	end
	for _, id in ipairs(CS.RECIPE_STATS) do Read(id) end
	for _, list in ipairs({ CS.DUNGEONS, CS.RAIDS }) do
		for _, d in ipairs(list) do
			for _, id in ipairs(d.stat or {}) do Read(id) end
		end
	end
end

-- the finished runs in the dungeon journal addon's log of this character, when the player has it
local function ScanJournal()
	local journal = ForeverDungeonJournal_NS
	local log = journal and journal.RunLog
	local runs = log and Try(log.Runs)
	if type(runs) ~= "table" then return end
	local count = {}
	for _, run in ipairs(runs) do
		if type(run) == "table" and run.dungeon and (run.completed or run.finalKill) and not run.test then
			count[run.dungeon] = (count[run.dungeon] or 0) + 1
		end
	end
	me.journal = me.journal or {}
	-- its log keeps the last 150 runs: a count never goes down
	for name, n in pairs(count) do me.journal[name] = math.max(me.journal[name] or 0, n) end
end

----------------------------------------------------------------------------------------------------
-- our own count of final bosses

local BY_BOSS = {}
for _, list in ipairs({ CS.DUNGEONS, CS.RAIDS }) do
	for _, d in ipairs(list) do
		for _, id in ipairs(d.boss or {}) do BY_BOSS[id] = d end
	end
end

-- times finished: the highest of the three counts
function CS.Runs(c, d)
	local n = math.max(c.runs and c.runs[d.name] or 0, c.journal and c.journal[d.name] or 0)
	for _, id in ipairs(d.stat or {}) do n = math.max(n, c.stats and c.stats[id] or 0) end
	return n
end

local lastKill = {}
local function OnBoss(encounterID)
	local d = BY_BOSS[Plain(encounterID) or 0]
	if not (d and me) then return end
	-- the game says it twice (BOSS_KILL and ENCOUNTER_END)
	local now = GetTime()
	if lastKill[d] and now - lastKill[d] < 120 then return end
	lastKill[d] = now
	me.runs = me.runs or {}
	-- one more than what was known before this kill, so the count goes on from the other sources
	me.runs[d.name] = CS.Runs(me, d) + 1
end

----------------------------------------------------------------------------------------------------
-- the whole character

local pending, retries, scanLater = false, 0, false
local Schedule

-- quiet: no redraw at the end (the window calls it right before drawing)
function CS.Scan(quiet)
	if not me then return end
	if InCombatLockdown and InCombatLockdown() then scanLater = true return end
	local name, surname = UnitName("player")
	name, surname = Plain(name), Plain(surname)
	if name then
		me.name = name
		me.full = (surname and surname ~= "") and (name .. " " .. surname) or name
	end
	me.class, me.classFile = UnitClass("player")
	me.level = Plain(UnitLevel("player")) or me.level
	me.money = Plain(Try(GetMoney)) or me.money
	me.ilvl = Number((Try(GetAverageItemLevel))) or me.ilvl

	local worn, missing = ScanEquipment()
	if not missing then
		me.worn, retries = worn, 0
	elseif retries < 5 then -- an item still loading: keep the last list and look again
		retries = retries + 1
		C_Timer.After(2, function() Schedule() end)
	end
	me.bags = ScanGear({ 0, 1, 2, 3, 4, 5 }) or me.bags
	ScanBank()
	ScanSkills()
	ScanReputations()
	ScanTracks()
	ScanStatistics()
	ScanJournal()
	me.seen = time()
	if not quiet and CS.OnChanged then CS.OnChanged() end
end

function Schedule(delay)
	if pending then return end
	pending = true
	C_Timer.After(delay or 2, function() pending = false CS.Scan() end)
end

----------------------------------------------------------------------------------------------------
-- time played: asked once per login; its two lines are kept out of the chat

local muted = {}
local function Unmute()
	for _, frame in ipairs(muted) do pcall(frame.RegisterEvent, frame, "TIME_PLAYED_MSG") end
	muted = {}
end

local function AskPlayed()
	if not RequestTimePlayed or #muted > 0 then return end
	for i = 1, NUM_CHAT_WINDOWS or 10 do
		local frame = _G["ChatFrame" .. i]
		if frame and frame.IsEventRegistered and frame:IsEventRegistered("TIME_PLAYED_MSG") then
			frame:UnregisterEvent("TIME_PLAYED_MSG")
			muted[#muted + 1] = frame
		end
	end
	RequestTimePlayed()
	C_Timer.After(10, Unmute) -- the answer never came
end

----------------------------------------------------------------------------------------------------
-- events

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(self, event, arg1, _, _, _, arg5)
	if event == "PLAYER_LOGIN" then
		local db, guid = ns.DB(), Plain(UnitGUID("player"))
		if not (db and guid) then return end
		db.score = db.score or {}
		store = db.score
		store.chars, store.account = store.chars or {}, store.account or {}
		store.chars[guid] = store.chars[guid] or {}
		me = store.chars[guid]
		for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_LEVEL_UP", "PLAYER_EQUIPMENT_CHANGED", "BAG_UPDATE_DELAYED",
			"PLAYER_MONEY", "SKILL_LINES_CHANGED", "UPDATE_FACTION", "ACHIEVEMENT_EARNED", "QUEST_TURNED_IN", "PLAYER_REGEN_ENABLED",
			"BANKFRAME_OPENED", "BANKFRAME_CLOSED", "BOSS_KILL", "ENCOUNTER_END", "TIME_PLAYED_MSG", "PLAYER_LOGOUT" }) do
			pcall(self.RegisterEvent, self, e)
		end
		Schedule(3)
		C_Timer.After(8, AskPlayed)
	elseif event == "TIME_PLAYED_MSG" then
		local total = Number(arg1)
		if total then me.played, CS.playedAt = total, GetTime() end
		C_Timer.After(0, Unmute)
		if CS.OnChanged then CS.OnChanged() end
	elseif event == "PLAYER_LOGOUT" then
		-- only the clock: at this point the game already answers 0 to the rest
		me.played = CS.Played(me)
	elseif event == "BOSS_KILL" then
		OnBoss(arg1)
		Schedule(5)
	elseif event == "ENCOUNTER_END" then
		if Plain(arg5) == 1 then OnBoss(arg1) end
	elseif event == "BANKFRAME_OPENED" then
		bankOpen = true
		Schedule(1)
	elseif event == "BANKFRAME_CLOSED" then
		bankOpen = false
	elseif event == "PLAYER_REGEN_ENABLED" then
		if scanLater then scanLater = false Schedule() end
	else
		-- bags, money and reputation change all the time while playing: one read every 20 s is enough
		Schedule((event == "PLAYER_ENTERING_WORLD" or (CS.IsShown and CS.IsShown())) and 2 or 20)
	end
end)
