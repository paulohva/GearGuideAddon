-- Score tab: from the stored facts to points. No game calls here, only sums.
--   CS.CharScore(c)   { total, sections = { { key, label, points, max, lines = { { text, value, points } } } }, byKey,
--                     gear }; max: the most points the section can give, when that is known
--   CS.AccountScore() the sum of every character seen, with the Legacy points (the account's, in
--                     every character's score) counted once; second result: the characters
local _, ns = ...
local T = ns.T
local CS = ns.CS
local W = CS.W

local function Round(n) return math.floor(n + 0.5) end

-- 12345: 12.345 in Portuguese, 12,345 in English
function CS.Thousands(n)
	local mark = ns.lang == "en" and "," or "."
	local s = tostring(Round(n or 0)):reverse():gsub("(%d%d%d)", "%1" .. mark):reverse()
	return (s:gsub("^[%.,]", ""))
end

function CS.Hours(seconds)
	if not seconds then return "?" end
	local h = math.floor(seconds / 3600)
	if h >= 24 then return string.format("%dd %dh", math.floor(h / 24), h % 24) end
	return string.format("%dh %dmin", h, math.floor(seconds % 3600 / 60))
end

function CS.Gold(copper)
	return CS.Thousands(math.floor((copper or 0) / 10000)) .. "g"
end

local function RepName(r)
	return r == 8 and T("Exaltado", "Exalted") or r == 7 and T("Reverenciado", "Revered") or T("Honrado", "Honored")
end

local function QualityName(q)
	if q == 5 then return T("lendários", "legendary") end
	if q == 4 then return T("épicos", "epic") end
	if q == 3 then return T("raros", "rare") end
	if q == 2 then return T("incomuns", "uncommon") end
	if q == 1 then return T("comuns", "common") end
	return T("cinza", "poor")
end

----------------------------------------------------------------------------------------------------
-- gear

local function Tier(item) return CS.TIER_ITEMS[item.id] or CS.TIER_SETS[item.set or 0] end

-- every different tier piece and spare epic or legendary of the character: worn, in the bags and in the bank (shown;
-- only what is worn gives points)
function CS.Gear(c)
	local g = { tier = {}, spare = {}, worn = {} }
	local seen = {}
	local function Own(item, worn)
		if seen[item.id] then return end
		seen[item.id] = true
		local tier = Tier(item)
		if tier then g.tier[tier] = (g.tier[tier] or 0) + 1 end
		if not worn and not tier and (item.q == 4 or item.q == 5) then g.spare[#g.spare + 1] = item end
	end
	for _, item in ipairs(c.worn or {}) do
		g.worn[item.q] = (g.worn[item.q] or 0) + 1
		Own(item, true)
	end
	for _, place in ipairs({ c.bags or {}, c.bank or {} }) do
		for _, item in ipairs(place.list or {}) do Own(item) end
	end
	return g
end

----------------------------------------------------------------------------------------------------
-- one character

-- the account's Legacy points, which every character's score has in full, and how many there are to earn
function CS.Legacy()
	local account = CS.Store() and CS.Store().account or {}
	return account.legacy or 0, account.legacyMax or #CS.LEGACY
end

function CS.CharScore(c)
	local out = { sections = {}, byKey = {}, total = 0 }
	local function Section(key, label)
		local s = { key = key, label = label, points = 0, lines = {} }
		out.sections[#out.sections + 1] = s
		out.byKey[key] = s
		return s
	end
	-- a line without points is only information
	local function Line(s, text, value, points)
		if points then s.points = s.points + points end
		s.lines[#s.lines + 1] = { text = text, value = value, points = points }
	end
	local stats = c.stats or {}
	local function Stat(name) return stats[CS.STAT[name]] or 0 end

	local s = Section("level", T("Nível e tempo de jogo", "Level and time played"))
	Line(s, T("Nível", "Level"), tostring(c.level or "?"), W.level * ((c.level or 0) / 60) ^ 2)
	local played = CS.Played(c)
	Line(s, T("Tempo jogado", "Time played"), CS.Hours(played), W.hour * math.sqrt((played or 0) / 3600))

	s = Section("gear", T("Equipamento", "Gear"))
	local g = CS.Gear(c)
	out.gear = g
	local worn, offhand = 0, false
	for _, item in ipairs(c.worn or {}) do if item.slot == 17 then offhand = true end end
	for _, item in ipairs(c.worn or {}) do
		-- a two-handed weapon fills both hands
		worn = worn + (item.lvl or 0) * (W.tierQuality[Tier(item)] or W.quality[item.q] or 0) * ((item.two and not offhand) and 2 or 1)
	end
	local parts = {}
	for q = 5, 0, -1 do if g.worn[q] then parts[#parts + 1] = g.worn[q] .. " " .. QualityName(q) end end
	Line(s, T("Equipado", "Worn"), #parts > 0 and table.concat(parts, ", ") or T("nada", "nothing"), worn)
	for _, tier in ipairs(CS.TIERS) do
		local n = g.tier[tier]
		if n then Line(s, string.format(T("Peças %s, com bolsas e banco", "%s pieces, with bags and bank"), CS.TIER_NAME[tier]), tostring(n)) end
	end
	if not c.bank then Line(s, T("Banco ainda não lido: abra o banco uma vez neste personagem", "Bank not read yet: open the bank once on this character")) end

	-- a dungeon or raid gives its points once, the first time; the repeats are only counted
	local function Runs(list, key, label)
		local section = Section(key, label)
		section.runs = 0
		for _, d in ipairs(list) do
			local n = CS.Runs(c, d)
			if n > 0 then
				section.runs = section.runs + n
				Line(section, T(d.pt or d.name, d.name), tostring(n), d.points or W.dungeon)
			end
		end
	end
	Runs(CS.RAIDS, "raids", T("Raides", "Raids"))
	Runs(CS.DUNGEONS, "dungeons", T("Masmorras nível 60", "Level 60 dungeons"))

	s = Section("profs", T("Profissões", "Professions"))
	for _, p in ipairs(c.skills or {}) do
		Line(s, p.name or "?", string.format("%d/%d", p.rank, p.max or 0), p.rank * (p.secondary and W.secondary or W.prof))
	end
	local recipes = 0
	for _, id in ipairs(CS.RECIPE_STATS) do recipes = recipes + (stats[id] or 0) end
	if recipes > 0 then Line(s, T("Receitas aprendidas", "Recipes learned"), CS.Thousands(recipes), recipes * W.recipe) end

	s = Section("reps", T("Reputações", "Reputations"))
	s.exalted = 0
	local reps = {}
	for _, r in ipairs(c.reps or {}) do
		if r.r >= 6 then reps[#reps + 1] = r end
		if r.r == 8 then s.exalted = s.exalted + 1 end
	end
	table.sort(reps, function(a, b)
		if a.r ~= b.r then return a.r > b.r end
		if (a.at or 0) ~= (b.at or 0) then return (a.at or 0) > (b.at or 0) end
		return a.id < b.id
	end)
	for _, r in ipairs(reps) do
		local value = RepName(r.r)
		if r.r < 8 and (r.of or 0) > 0 then value = string.format("%s %d%%", value, math.floor(r.at / r.of * 100)) end
		Line(s, r.name or "?", value, W.rep[r.r])
	end

	s = Section("legacy", "Legacy")
	local legacy, legacyMax = CS.Legacy()
	Line(s, T("Pontos da conta, partilhados por todos os personagens", "Account points, shared by all characters"), string.format("%d/%d", legacy, legacyMax), legacy * W.legacy)
	s.max = legacyMax * W.legacy

	s = Section("pvp", T("JxJ", "PvP"))
	if (c.pvpRank or 0) > 0 then Line(s, T("Maior patente", "Highest rank"), tostring(c.pvpRank), c.pvpRank * W.pvpRank) end
	if Stat("honorKills") > 0 then Line(s, T("Mortes honrosas", "Honorable kills"), CS.Thousands(Stat("honorKills")), W.honorKill * math.sqrt(Stat("honorKills"))) end
	if Stat("bgPlayed") > 0 then Line(s, T("Campos de batalha (vitórias)", "Battlegrounds (won)"), string.format("%d (%d)", Stat("bgPlayed"), Stat("bgWon"))) end

	s = Section("other", T("Ouro, montaria e mundo", "Gold, riding and the world"))
	Line(s, T("Ouro", "Gold"), CS.Gold(c.money))
	local earned = c.earned or {}
	for _, e in ipairs({
		{ "total", T("Ouro ganho até hoje", "Gold earned so far") },
		{ "loot", T("Ouro ganho: saques", "Gold earned: loot") },
		{ "quests", T("Ouro ganho: missões", "Gold earned: quests") },
		{ "vendors", T("Ouro ganho: vendedores", "Gold earned: vendors") },
		{ "auctions", T("Ouro ganho: leilões", "Gold earned: auctions") },
		{ "most", T("Máximo de ouro que já teve", "Most gold ever owned") },
	}) do
		local copper = earned[e[1]]
		if copper then Line(s, e[2], CS.Gold(copper), e[1] == "total" and math.floor(copper / 1000000) * W.earned or nil) end
	end
	local riding = c.riding or 0
	local ridingPoints = riding >= 150 and W.riding[150] or riding >= 75 and W.riding[75] or 0
	Line(s, T("Equitação", "Riding"), riding > 0 and tostring(riding) or T("não tem", "none"), ridingPoints)
	Line(s, T("Missões concluídas", "Quests completed"), CS.Thousands(Stat("quests")), Stat("quests") * W.quest)
	Line(s, T("Zonas exploradas", "Zones explored"), string.format("%d/%d", c.zones or 0, #CS.EXPLORE), (c.zones or 0) * W.zone)
	if Stat("deaths") > 0 then Line(s, T("Mortes", "Deaths"), CS.Thousands(Stat("deaths"))) end

	for _, section in ipairs(out.sections) do
		section.points = Round(section.points)
		out.total = out.total + section.points
	end
	return out
end

----------------------------------------------------------------------------------------------------
-- the account

-- the account's points, and its characters, the highest score first: { name, classFile, total }
function CS.AccountScore()
	local store = CS.Store()
	local total, list = 0, {}
	for _, c in pairs(store and store.chars or {}) do
		if c.name then
			local score = CS.CharScore(c)
			total = total + score.total - score.byKey.legacy.points
			list[#list + 1] = { name = c.full or c.name, classFile = c.classFile, total = score.total }
		end
	end
	table.sort(list, function(a, b)
		if a.total ~= b.total then return a.total > b.total end
		return a.name < b.name
	end)
	return total + (CS.Legacy()) * W.legacy, list
end
