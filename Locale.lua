-- Well Geared languages: Portuguese (Brazil) and English. Every text the player reads is written in both,
-- side by side, so one is never left behind:
--   ns.T(pt, en)   in code that runs after login: picks the language now
--   ns.P(pt, en)   in Data.lua / Items.lua: a pair, set to one language by ns.ApplyLanguage (when the saved
--                  settings are read, and again whenever the player changes the language)
-- The language follows the game client (Portuguese for ptBR/ptPT, English for the rest) unless
-- settings.lang chooses one ("pt" | "en").
local _, ns = ...

local PAIR = {}

function ns.ClientLanguage()
	local locale = GetLocale and GetLocale()
	if not locale or locale == "ptBR" or locale == "ptPT" then return "pt" end
	return "en"
end

ns.lang = ns.ClientLanguage()

function ns.T(pt, en)
	if ns.lang == "en" then return en end
	return pt
end

function ns.P(pt, en)
	return setmetatable({ pt, en }, PAIR)
end

function ns.IsPair(v)
	return type(v) == "table" and getmetatable(v) == PAIR
end

-- every place a pair was put: { table, key, pair }. Collected once, before the first language is set,
-- so the language can be set again later.
local slots

local function Collect(t, seen)
	if seen[t] then return end
	seen[t] = true
	for k, v in pairs(t) do
		if type(v) == "table" then
			if getmetatable(v) == PAIR then
				slots[#slots + 1] = { t, k, v }
			else
				Collect(v, seen)
			end
		end
	end
end

function ns.ApplyLanguage(root)
	if not slots then
		slots = {}
		Collect(root, {})
	end
	local index = ns.lang == "en" and 2 or 1
	for _, s in ipairs(slots) do s[1][s[2]] = s[3][index] end
end

-- "pt", "en" or nil (follow the game)
function ns.SetLanguage(lang)
	local db = ns.DB and ns.DB()
	if db then db.settings.lang = lang end
	ns.lang = lang or ns.ClientLanguage()
	ns.ApplyLanguage(ns.Data)
	if ns.OnLanguageChanged then ns.OnLanguageChanged() end
	if ns.OnOptionsChanged then ns.OnOptionsChanged() end
end
