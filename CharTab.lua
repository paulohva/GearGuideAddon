-- Score tab: this character's score, the main numbers, where the points come from and the details, with the
-- account's score at the top as a number, each character's on hover (another one's details are seen on it).
-- UI.lua calls CS.Draw(content) to draw it (it returns the height) and CS.HideAll() for the other tabs.
local _, ns = ...
local T = ns.T
local CS = ns.CS

local BAR_TEXTURE = "Interface\\TargetingFrame\\UI-StatusBar"
local COLOR = {
	level = { 0.55, 0.75, 1 }, gear = { 0.7, 0.4, 0.95 }, raids = { 1, 0.5, 0.15 }, dungeons = { 0.25, 0.65, 1 },
	profs = { 0.9, 0.75, 0.35 }, reps = { 0.4, 0.85, 0.75 }, legacy = { 1, 0.82, 0 },
	pvp = { 0.9, 0.3, 0.3 }, other = { 0.7, 0.7, 0.7 },
}

local content
local pools, used = {}, {}
local y = 0

----------------------------------------------------------------------------------------------------
-- the pieces, kept and used again on every drawing

local function Take(kind, make)
	pools[kind] = pools[kind] or {}
	used[kind] = (used[kind] or 0) + 1
	local f = pools[kind][used[kind]]
	if not f then
		f = make()
		pools[kind][used[kind]] = f
	end
	f:Show()
	return f
end

local function Text(parent, font, justify)
	local t = parent:CreateFontString(nil, "ARTWORK", font)
	t:SetJustifyH(justify or "LEFT")
	if t.SetWordWrap then t:SetWordWrap(false) end
	return t
end

local function Put(f, x, width, height)
	f:ClearAllPoints()
	f:SetPoint("TOPLEFT", content, "TOPLEFT", x, -y)
	f:SetSize(width, height)
end

local function Width() return content:GetWidth() end

local TIP_MAX = 10 -- characters listed in the account's tooltip

-- this character's score, large, and the account's on the right (hover: each character's score)
local function Heading(total, account, list)
	local f = Take("heading", function()
		local f = CreateFrame("Frame", nil, content)
		f.score = Text(f, "GameFontNormalLarge")
		if GameFontNormalHuge then f.score:SetFontObject(GameFontNormalHuge) end
		f.score:SetPoint("TOPLEFT", 4, -6)
		f.label = Text(f, "GameFontHighlightSmall")
		f.label:SetPoint("TOPLEFT", 4, -32)
		f.account = Text(f, "GameFontNormalLarge", "RIGHT")
		f.account:SetPoint("TOPRIGHT", -4, -10)
		f:EnableMouse(true)
		f:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
			GameTooltip:SetText(T("Personagens", "Characters"))
			for i = 1, math.min(#self.list, TIP_MAX) do
				local c = self.list[i]
				local color = c.classFile and RAID_CLASS_COLORS and RAID_CLASS_COLORS[c.classFile]
				local name = color and color.colorStr and ("|c" .. color.colorStr .. c.name .. "|r") or c.name
				GameTooltip:AddDoubleLine(name, CS.Thousands(c.total), 1, 1, 1, 1, 0.82, 0)
			end
			GameTooltip:Show()
		end)
		f:SetScript("OnLeave", function() GameTooltip:Hide() end)
		return f
	end)
	f.score:SetText(CS.Thousands(total))
	f.label:SetText(T("pontos deste personagem", "this character's points"))
	f.account:SetText("|cffffffff" .. T("Conta:", "Account:") .. "|r " .. CS.Thousands(account))
	f.list = list
	Put(f, 0, Width(), 48)
	y = y + 54
end

local function Title(left, right)
	local f = Take("title", function()
		local f = CreateFrame("Frame", nil, content)
		f.left = Text(f, "GameFontNormalLarge")
		f.left:SetPoint("BOTTOMLEFT", 4, 5)
		f.right = Text(f, "GameFontHighlight", "RIGHT")
		f.right:SetPoint("BOTTOMRIGHT", -4, 5)
		f.line = f:CreateTexture(nil, "ARTWORK")
		f.line:SetColorTexture(1, 0.82, 0, 0.35)
		f.line:SetHeight(1)
		f.line:SetPoint("BOTTOMLEFT", 4, 0)
		f.line:SetPoint("BOTTOMRIGHT", -4, 0)
		return f
	end)
	f.left:SetText(left)
	f.right:SetText(right or "")
	Put(f, 0, Width(), 36)
	y = y + 40
end

local function Note(text)
	local f = Take("note", function()
		local f = CreateFrame("Frame", nil, content)
		f.text = f:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
		f.text:SetJustifyH("LEFT")
		f.text:SetPoint("TOPLEFT", 4, -1)
		return f
	end)
	f.text:SetWidth(Width() - 8)
	f.text:SetText(text)
	local h = f.text:GetStringHeight() + 6
	Put(f, 0, Width(), h)
	y = y + h
end

-- the main numbers: { { value, label } }, side by side
local function Tiles(list)
	local gap = 6
	local w = (Width() - gap * (#list - 1)) / #list
	for i, tile in ipairs(list) do
		local f = Take("tile", function()
			local f = CreateFrame("Frame", nil, content)
			f.bg = f:CreateTexture(nil, "BACKGROUND")
			f.bg:SetAllPoints()
			f.bg:SetColorTexture(0, 0, 0, 0.45)
			f.value = Text(f, "GameFontNormalLarge", "CENTER")
			f.value:SetPoint("TOPLEFT", 2, -9)
			f.value:SetPoint("TOPRIGHT", -2, -9)
			f.label = Text(f, "GameFontHighlightSmall", "CENTER")
			f.label:SetPoint("BOTTOMLEFT", 2, 7)
			f.label:SetPoint("BOTTOMRIGHT", -2, 7)
			return f
		end)
		f.value:SetText(tile[1])
		f.label:SetText(tile[2])
		Put(f, (i - 1) * (w + gap), w, 50)
	end
	y = y + 56
end

-- where the points come from: one bar per section. One with a known maximum (Legacy) fills up to it; the others are
-- compared with each other, the largest one full
local function Bars(sections)
	local top = 1
	for _, s in ipairs(sections) do if not s.max then top = math.max(top, s.points) end end
	for _, s in ipairs(sections) do
		local f = Take("bar", function()
			local f = CreateFrame("Frame", nil, content)
			f.label = Text(f, "GameFontHighlight")
			f.label:SetPoint("LEFT", 4, 0)
			f.points = Text(f, "GameFontNormal", "RIGHT")
			f.points:SetPoint("RIGHT", -4, 0)
			f.bar = CreateFrame("StatusBar", nil, f)
			f.bar:SetStatusBarTexture(BAR_TEXTURE)
			f.bar:SetPoint("LEFT", 200, 0)
			f.bar:SetPoint("RIGHT", -70, 0)
			f.bar:SetHeight(12)
			f.bg = f.bar:CreateTexture(nil, "BACKGROUND")
			f.bg:SetAllPoints()
			f.bg:SetColorTexture(0, 0, 0, 0.45)
			return f
		end)
		local c = COLOR[s.key] or COLOR.other
		f.label:SetText(s.label)
		f.points:SetText(CS.Thousands(s.points))
		f.bar:SetStatusBarColor(c[1], c[2], c[3])
		f.bar:SetMinMaxValues(0, s.max or top)
		f.bar:SetValue(s.points)
		Put(f, 0, Width(), 18)
		y = y + 19
	end
end

-- lines in columns: { text, value, points }
local function Lines(lines, columns)
	columns = columns or 2
	local gap = 18
	local w = (Width() - gap * (columns - 1)) / columns
	local perColumn = math.ceil(#lines / columns)
	local start = y
	for i, line in ipairs(lines) do
		local f = Take("line", function()
			local f = CreateFrame("Frame", nil, content)
			f.text = Text(f, "GameFontHighlightSmall")
			f.points = Text(f, "GameFontDisableSmall", "RIGHT")
			f.points:SetPoint("RIGHT", -4, 0)
			f.points:SetWidth(42)
			f.value = Text(f, "GameFontNormalSmall", "RIGHT")
			f.value:SetPoint("RIGHT", -50, 0)
			f.text:SetPoint("LEFT", 4, 0)
			f.text:SetPoint("RIGHT", f.value, "LEFT", -6, 0)
			return f
		end)
		local column = math.floor((i - 1) / perColumn)
		y = start + ((i - 1) % perColumn) * 16
		f.text:SetText(line.text)
		f.value:SetText(line.value or "")
		f.points:SetText(line.points and ("+" .. CS.Thousands(line.points)) or "")
		Put(f, column * (w + gap), w, 16)
	end
	y = start + perColumn * 16 + 2
end

-- item icons with their level; the game's own tooltip on hover
local function Icons(items)
	local size, gap = 34, 5
	local perRow = math.max(1, math.floor((Width() - 4 + gap) / (size + gap)))
	local start = y
	for i, item in ipairs(items) do
		local f = Take("icon", function()
			local f = CreateFrame("Button", nil, content)
			f.border = f:CreateTexture(nil, "BACKGROUND")
			f.border:SetAllPoints()
			f.icon = f:CreateTexture(nil, "ARTWORK")
			f.icon:SetPoint("TOPLEFT", 2, -2)
			f.icon:SetPoint("BOTTOMRIGHT", -2, 2)
			f.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
			f.level = f:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
			f.level:SetPoint("BOTTOMRIGHT", -2, 3)
			f:SetScript("OnEnter", function(self)
				if not self.link then return end
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				GameTooltip:SetHyperlink(self.link)
				GameTooltip:Show()
			end)
			f:SetScript("OnLeave", function() GameTooltip:Hide() end)
			return f
		end)
		f.link = item.link
		f.icon:SetTexture(item.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
		f.level:SetText(item.lvl and tostring(math.floor(item.lvl)) or "")
		local q = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[item.q or 1]
		f.border:SetColorTexture(q and q.r or 1, q and q.g or 1, q and q.b or 1, 1)
		y = start + math.floor((i - 1) / perRow) * (size + gap)
		Put(f, 4 + ((i - 1) % perRow) * (size + gap), size, size)
	end
	y = start + math.ceil(#items / perRow) * (size + gap) + 2
end

----------------------------------------------------------------------------------------------------
-- the whole tab

local function TierText(tier)
	local parts = {}
	for _, t in ipairs(CS.TIERS) do if tier[t] then parts[#parts + 1] = tier[t] .. "x " .. CS.TIER_NAME[t] end end
	return table.concat(parts, " · ")
end

local function Page(c)
	local score = CS.CharScore(c)
	local s = score.byKey
	Heading(score.total, CS.AccountScore())
	Tiles({
		{ tostring(c.level or "?"), T("nível", "level") },
		{ CS.Hours(CS.Played(c)), T("tempo jogado", "time played") },
		{ c.ilvl and ns.Num(math.floor(c.ilvl * 10) / 10) or "?", T("nível de item", "item level") },
		{ tostring(s.dungeons.runs), T("masmorras 60", "60 dungeons") },
		{ tostring(s.raids.runs), T("raides", "raids") },
		{ string.format("%d/%d", CS.Legacy()), "Legacy" },
		{ c.earned and c.earned.total and CS.Gold(c.earned.total) or "?", T("ouro ganho", "gold earned") },
	})

	Title(T("De onde vêm os pontos", "Where the points come from"))
	Bars(score.sections)

	local function Points(section) return "+" .. CS.Thousands(section.points) end
	local tiers = TierText(score.gear.tier)
	Title(s.gear.label .. (tiers ~= "" and (": " .. tiers) or ""), Points(s.gear))
	if #(c.worn or {}) > 0 then Icons(c.worn) end
	Lines(s.gear.lines, 1)
	if #score.gear.spare > 0 then
		Note(T("Épicos e lendários guardados:", "Epics and legendaries kept:"))
		Icons(score.gear.spare)
	end

	local function Section(section, title, empty, columns)
		Title(title, Points(section))
		if #section.lines > 0 then Lines(section.lines, columns) else Note(empty) end
	end
	local function Times(section) return string.format(T("%s: %d vezes", "%s: %d times"), section.label, section.runs) end
	Section(s.raids, Times(s.raids), T("Nenhuma raide concluída.", "No raid finished."))
	Section(s.dungeons, Times(s.dungeons), T("Nenhuma masmorra de nível 60 concluída.", "No level 60 dungeon finished."))
	Note(T("Cada raide e cada masmorra dá pontos só na primeira vez.", "Each raid and each dungeon gives points only the first time."))
	Section(s.profs, s.profs.label, T("Nenhuma profissão.", "No profession."))
	Section(s.reps, string.format(T("%s: %d no Exaltado", "%s: %d at Exalted"), s.reps.label, s.reps.exalted),
		T("Nenhuma reputação honrada ou melhor.", "No reputation at Honored or better."))
	Section(s.legacy, s.legacy.label, "", 1)
	Section(s.pvp, s.pvp.label, T("Nada de JxJ.", "No PvP yet."))
	Section(s.other, s.other.label, "")
	Section(s.level, s.level.label, "")
end

function CS.HideAll()
	for kind, pool in pairs(pools) do
		used[kind] = 0
		for _, f in ipairs(pool) do f:Hide() end
	end
end

function CS.Draw(parent)
	content = parent
	CS.HideAll()
	y = 4
	local c = CS.Me()
	if c and c.name then Page(c) else
		Note(T("Lendo o personagem... em combate a leitura espera a luta acabar.", "Reading the character... in combat it waits for the fight to end."))
	end
	return y
end

----------------------------------------------------------------------------------------------------
-- /wellgeared score forget <name>, /wellgeared score diag

local function Say(text) print("Well Geared: " .. text) end

-- a character deleted in the game stays in the account's sum until it is forgotten here
local function Forget(name)
	local store, found = CS.Store(), nil
	for guid, c in pairs(store and store.chars or {}) do
		if c ~= CS.Me() and (c.full or c.name or ""):lower() == name:lower() then found = guid end
	end
	if not found then
		Say(string.format(T("nenhum outro personagem chamado %s (use o nome e o sobrenome).", "no other character called %s (use the name and the surname)."), name))
		return
	end
	store.chars[found] = nil
	Say(string.format(T("%s não conta mais na conta.", "%s no longer counts in the account."), name))
	if CS.OnChanged then CS.OnChanged() end
end

-- what the game answers, to check a number that looks wrong
local function Diag()
	local c = CS.Me()
	if not c then return end
	local function Raw(fn, ...) return tostring((CS.Try(fn, ...))) end
	Say(string.format("score diag: %s, played %s, items %d, bags %s, bank %s", c.full or "?", tostring(c.played), #(c.worn or {}),
		tostring(c.bags ~= nil), tostring(c.bank ~= nil)))
	print(string.format("  Legacy: account %s; rank %s; zones %s; reputations %d; quests %s", string.format("%d/%d", CS.Legacy()),
		tostring(c.pvpRank), tostring(c.zones), #(c.reps or {}), Raw(GetStatistic, CS.STAT.quests)))
	for _, list in ipairs({ CS.RAIDS, CS.DUNGEONS }) do
		for _, d in ipairs(list) do
			local n = CS.Runs(c, d)
			if n > 0 then
				local stats = {}
				for _, id in ipairs(d.stat or {}) do stats[#stats + 1] = Raw(GetStatistic, id) end
				print(string.format("  %s: %d (game %s, journal %s, own %s)", d.name, n, #stats > 0 and table.concat(stats, "/") or "-",
					tostring(c.journal and c.journal[d.name]), tostring(c.runs and c.runs[d.name])))
			end
		end
	end
end

-- true when the text after "score" was one of these
function CS.Command(text)
	local word, rest = (text or ""):match("^(%S*)%s*(.-)%s*$")
	word = word:lower()
	if word == "diag" then Diag() return true end
	if (word == "forget" or word == "esquecer") and rest ~= "" then Forget(rest) return true end
	return false
end
