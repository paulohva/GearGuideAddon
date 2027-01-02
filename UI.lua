-- Well Geared window: header (character, spec, hit/Defense against the cap) + tabs
--   Início (what you have: swaps, enchants, worn) | Encantamentos | Equipamentos (upgrades) | Consumíveis |
--   Score (this character's points: CharTab.lua)
-- Works for a levelling character (its own stat order, items for the level) and at 60
-- (raid caps, the spec's pre-raid and raid lists). Our own frames only; nothing of Blizzard's UI is touched.
local _, ns = ...
local D = ns.Data
local T = ns.T
local CS = ns.CS

local window, header, scroll, content
local tab = "gear"
local tabButtons = {}
local rows, used = {}, 0
local WIDTH, HEIGHT = 740, 600
-- the addon's art: Icon (addon list, with the Zul's Toolkit corner mark) is set in the .toc; the window's
-- portrait, the minimap button and the minimap's addon menu use the logo without the mark
local MEDIA = "Interface\\AddOns\\WellGeared\\Media\\"

local COLOR = {
	good = { 0.25, 0.85, 0.25 }, easy = { 1, 0.82, 0 }, mid = { 0.45, 0.7, 1 }, hard = { 0.65, 0.4, 1 }, gray = { 0.5, 0.5, 0.5 },
	warn = { 1, 0.5, 0.25 },
}
local ICON_SLOT = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Chest"
local ICON_QUESTION = "Interface\\Icons\\INV_Misc_QuestionMark"

local function QualityColor(q)
	local c = q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
	if c and c.hex then return c.hex end
	return "|cffffffff"
end

local function ItemIcon(item)
	local _, _, icon = ns.Instant(item)
	return icon or ICON_QUESTION
end

-- the game's name when it has it, else the addon's
local function ItemName(id)
	local name, _, quality = ns.Info(id)
	if not name then ns.Request(id) end
	local fallback = D.ITEMS[id] and D.ITEMS[id].name
	return QualityColor(quality) .. (name or fallback or ("item " .. id)) .. "|r"
end

-- a crafted item's making lines, to add below its source: profession and skill, recipe, reagents' cost; the reagents
local function CraftText(r)
	local line, mats = ns.CraftLines(r)
	if not line then return "" end
	return "\n|cffc0c0c0" .. line .. "|r" .. (mats ~= "" and ("\n|cffa0a0a0" .. mats .. "|r") or "")
end

----------------------------------------------------------------------------------------------------
-- rows (pooled)

local function NewRow()
	local r = CreateFrame("Frame", nil, content)
	r.bar = r:CreateTexture(nil, "ARTWORK")
	r.bar:SetWidth(3)
	-- the box behind rows that go together: a quiet blue-gray, green was too strong (asked in game)
	r.panel = r:CreateTexture(nil, "BACKGROUND")
	r.panel:SetColorTexture(0.6, 0.7, 0.85, 0.07)
	r.icon = r:CreateTexture(nil, "ARTWORK")
	r.icon:SetSize(24, 24)
	r.title = r:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	r.title:SetJustifyH("LEFT")
	r.text = r:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	r.text:SetJustifyH("LEFT")
	r.text:SetSpacing(2)
	r.sub = r:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
	r.sub:SetJustifyH("LEFT")
	r.state = r:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
	r.state:SetPoint("TOPRIGHT", -10, -5)
	r.state:SetJustifyH("RIGHT")
	r.line = r:CreateTexture(nil, "ARTWORK")
	r.line:SetHeight(1)
	r.line:SetColorTexture(1, 0.82, 0, 0.35)
	r.check = CreateFrame("CheckButton", nil, r)
	r.check:SetSize(24, 24)
	r.check:SetNormalTexture("Interface\\Buttons\\UI-CheckBox-Up")
	r.check:SetPushedTexture("Interface\\Buttons\\UI-CheckBox-Down")
	r.check:SetHighlightTexture("Interface\\Buttons\\UI-CheckBox-Highlight", "ADD")
	r.check:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check")
	r.check:SetPoint("TOPRIGHT", -6, -2)
	-- a small button on the right (hide a Tier 0 / 0.5 piece, or show it again), with its own tooltip
	r.hide = CreateFrame("Button", nil, r)
	r.hide:SetSize(16, 16)
	r.hide:SetPoint("TOPRIGHT", -8, -4)
	r.hide:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
	r.hide:SetScript("OnEnter", function(self)
		if not self.tip then return end
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:SetText(self.tip, 1, 1, 1, 1, true)
		GameTooltip:Show()
	end)
	r.hide:SetScript("OnLeave", function() GameTooltip:Hide() end)
	-- the item's own tooltip on hover
	r:SetScript("OnEnter", function(self)
		if not self.link then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		if type(self.link) == "number" then GameTooltip:SetItemByID(self.link) else GameTooltip:SetHyperlink(self.link) end
		GameTooltip:Show()
	end)
	r:SetScript("OnLeave", function() GameTooltip:Hide() end)
	return r
end

local function Row()
	used = used + 1
	local r = rows[used]
	if not r then
		r = NewRow()
		rows[used] = r
	end
	r:Show()
	for _, k in ipairs({ "bar", "icon", "title", "text", "sub", "state", "line", "check", "hide", "panel" }) do r[k]:Hide() end
	r.bar:ClearAllPoints()
	r.bar:SetPoint("TOPLEFT", 0, -2)
	r.bar:SetPoint("BOTTOMLEFT", 0, 2)
	r.check:SetScript("OnClick", nil)
	r.hide:SetScript("OnClick", nil)
	r.state:ClearAllPoints()
	r.state:SetPoint("TOPRIGHT", -10, -5)
	r.link = nil
	r:EnableMouse(false)
	return r
end

local y = 0
local function Width() return content:GetWidth() end

local function Place(r, height)
	r:ClearAllPoints()
	r:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -y)
	r:SetPoint("RIGHT", content, "RIGHT")
	r:SetHeight(height)
	y = y + height
end

local function Section(title, note)
	local r = Row()
	r.title:SetFontObject(GameFontNormalLarge)
	r.title:SetWidth(Width() - 8)
	r.title:ClearAllPoints()
	r.title:SetPoint("TOPLEFT", 4, -10)
	r.title:SetText(title)
	r.title:Show()
	r.line:ClearAllPoints()
	r.line:SetPoint("TOPLEFT", 4, -30)
	r.line:SetPoint("TOPRIGHT", -4, -30)
	r.line:Show()
	local h = 36
	if note then
		r.sub:ClearAllPoints()
		r.sub:SetPoint("TOPLEFT", 4, -34)
		r.sub:SetWidth(Width() - 8)
		r.sub:SetText(note)
		r.sub:Show()
		h = h + r.sub:GetStringHeight() + 4
	end
	Place(r, h)
end

-- a smaller title inside a section (a dungeon's name)
local function SubSection(title, note)
	local r = Row()
	r.title:SetFontObject(GameFontNormal)
	r.title:SetWidth(Width() - 18)
	r.title:ClearAllPoints()
	r.title:SetPoint("TOPLEFT", 10, -10)
	r.title:SetText("|cffffd100" .. title .. "|r" .. (note and ("  |cffa0a0a0" .. note .. "|r") or ""))
	r.title:Show()
	r.line:ClearAllPoints()
	r.line:SetPoint("TOPLEFT", 10, -26)
	r.line:SetPoint("TOPRIGHT", -10, -26)
	r.line:Show()
	Place(r, 32)
end

-- { icon, title, text, sub, state (right side), color, link (tooltip), checked + onCheck (a box on the right),
--   onHide + hideTip + hideIcon (a small button on the right, the state moves left of it),
--   left (where the text starts, the icon just before it) }
local function Item(o)
	local r = Row()
	local right, left = (o.state or o.onCheck) and 90 or 8, o.left or 42
	if o.onHide then right = right + 20 end
	if o.onCheck then
		r.check:SetChecked(o.checked and true or false)
		r.check:SetScript("OnClick", o.onCheck)
		r.check:Show()
	end
	if o.onHide then
		r.hide:SetNormalTexture(o.hideIcon or "Interface\\Buttons\\UI-StopButton")
		r.hide.tip = o.hideTip
		r.hide:SetScript("OnClick", o.onHide)
		r.hide:Show()
		r.state:ClearAllPoints()
		r.state:SetPoint("TOPRIGHT", -30, -5)
	end
	local textWidth = Width() - left - 2 - right
	local top = -3
	if o.color then
		r.bar:SetColorTexture(o.color[1], o.color[2], o.color[3], 0.9)
		r.bar:Show()
	end
	if o.icon then
		r.icon:ClearAllPoints()
		r.icon:SetPoint("TOPLEFT", left - 32, -2)
		r.icon:SetTexture(o.icon)
		r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
		r.icon:Show()
	end
	for _, k in ipairs({ "title", "text", "sub" }) do
		if o[k] then
			local fs = r[k]
			if k == "title" then fs:SetFontObject(GameFontNormal) end
			fs:ClearAllPoints()
			fs:SetPoint("TOPLEFT", left, top)
			fs:SetWidth(textWidth)
			fs:SetText(o[k])
			fs:Show()
			top = top - fs:GetStringHeight() - 2
		end
	end
	if o.state then
		r.state:SetText(o.state)
		r.state:Show()
	end
	r.link = o.link
	r:EnableMouse(o.link ~= nil)
	Place(r, math.max(30, -top + 8))
	return r
end

local function Empty(text)
	Item({ text = "|cff808080" .. text .. "|r" })
end

local function Gain(pct)
	return "|cff40ff40+" .. ns.Num(pct) .. "%|r"
end

local function Where(where)
	return where == "bank" and T("no banco", "in the bank") or T("nas bolsas", "in your bags")
end

----------------------------------------------------------------------------------------------------
-- tabs

-- the set bonuses a change loses or gains, a line each; the ones that are no stat (effects, resistances) say so
local function SetLines(p, u)
	local lines = {}
	for _, k in ipairs({ "lost", "gained" }) do
		for _, b in ipairs(u[k] or {}) do
			local text = k == "lost" and T("|cffff6060Perde o bônus de %d peças de %s:|r %s", "|cffff6060Loses the %d-piece bonus of %s:|r %s")
				or T("|cff40ff40Ganha o bônus de %d peças de %s:|r %s", "|cff40ff40Gets the %d-piece bonus of %s:|r %s")
			lines[#lines + 1] = string.format(text, b.need, ns.SetLabel(b.set), "|cffd8d8d8" .. ns.BonusText(p, b) .. "|r")
				.. (ns.BonusCounts(p, b) and "" or T(" |cffa0a0a0(fora da conta)|r", " |cffa0a0a0(not counted)|r"))
		end
	end
	return lines
end

-- what a change gives: the stats, then its set bonuses
local function DiffLines(p, u)
	local lines = SetLines(p, u)
	table.insert(lines, 1, ns.DiffText(u.diff, p.spec, 5))
	return table.concat(lines, "\n")
end

-- one entry of the swaps: an item, or the ones that only pay off together, in a box with the gain and what they
-- change on top and a row each below (asked in game)
local function SwapRows(p, g)
	local n = #g.changes
	local lines = { ns.DiffText(g.diff, p.spec, 6) }
	for _, set in ipairs(g.sets) do
		local parts = {}
		for _, b in ipairs(set.bonuses) do if ns.BonusCounts(p, b) then parts[#parts + 1] = ns.BonusText(p, b) end end
		-- (nothing about a set none of whose pieces move)
		if #parts > 0 and set.moved then
			lines[#lines + 1] = string.format(set.n == set.was and T("|cffffd100%s:|r continua com %d peças e mantém o bônus: %s", "|cffffd100%s:|r still %d pieces, so the bonus stays: %s")
				or T("|cffffd100%s:|r fica com %d peças e mantém o bônus: %s", "|cffffd100%s:|r %d pieces now, the bonus stays: %s"), ns.SetLabel(set.set), set.n, table.concat(parts, ", "))
		end
	end
	for _, l in ipairs(SetLines(p, g)) do lines[#lines + 1] = l end
	local function InPlaceOf(c)
		return c.old and ("|cffa0a0a0" .. T("no lugar de ", "in place of ") .. "|r" .. c.old .. (c.old2 and ("|cffa0a0a0" .. T(" e ", " and ") .. "|r" .. c.old2) or "")) or nil
	end
	local box, last, same
	if n > 1 then
		-- all in place of the same item (a staff for a dagger and an off hand): said once
		same = InPlaceOf(g.changes[1])
		for _, c in ipairs(g.changes) do if InPlaceOf(c) ~= same then same = nil end end
		if same then table.insert(lines, 1, same) end
		box = Item({
			left = 12, color = COLOR.good, state = Gain(g.pct), sub = table.concat(lines, "\n"),
			title = n == 2 and T("Só valem juntas: troque as duas", "Only worth it together: swap both")
				or string.format(T("Só valem juntas: troque as %d", "Only worth it together: swap all %d"), n),
		})
	end
	for _, c in ipairs(g.changes) do
		local sub = not same and InPlaceOf(c) or nil
		if not box then sub = (sub and (sub .. "\n") or "") .. table.concat(lines, "\n") end
		last = Item({
			icon = ItemIcon(c.link), title = c.link, link = c.link, left = box and 54 or nil,
			color = not box and COLOR.good or nil, state = not box and Gain(g.pct) or nil,
			text = ns.SlotLabel(c) .. " · " .. (c.where == "worn" and T("já equipado, muda de mão", "worn, changes hands") or Where(c.where))
				.. (c.set and ns.Data.SET_BONUS[c.set] and (" · |cffffd100" .. string.format(T("peça de %s", "piece of %s"), ns.SetLabel(c.set)) .. "|r") or ""),
			sub = sub,
		})
	end
	if box then
		box.panel:ClearAllPoints()
		box.panel:SetPoint("TOPLEFT", box, "TOPLEFT", 0, -2)
		box.panel:SetPoint("BOTTOMRIGHT", last, "BOTTOMRIGHT", 0, 2)
		box.panel:Show()
		box.bar:ClearAllPoints()
		box.bar:SetPoint("TOPLEFT", box, "TOPLEFT", 0, -2)
		box.bar:SetPoint("BOTTOMLEFT", last, "BOTTOMLEFT", 0, 2)
	end
end

-- Início: only what the character already has (asked in game): swaps, enchants it can put on now, what it wears
local function GearTab(p)
	-- one list (asked in game): the best of what it has, in entries that pay off alone; items go in the same entry
	-- only when they need each other. The section only shows when there is something to swap, something still loading,
	-- or a bank not seen yet.
	local setup, _, waiting = ns.BestSetup(p), ns.Swaps(p)
	local groups = setup and setup.groups or {}
	if #groups > 0 or waiting > 0 or not ns.BankSeen() then
		Section(T("Trocas com o que você já tem", "Swaps from what you already have"),
			string.format(T("O melhor das bolsas e do banco para %s. Cada troca vale sozinha; as que estão no mesmo quadro só valem juntas. Conta os bônus de conjunto; não conta encantamentos: o do item antigo fica nele.",
				"The best of your bags and bank for %s. Each swap pays off alone; the ones in the same box only together. Set bonuses count; enchants don't: the old item keeps its enchant."), p.spec.name))
	end
	if not ns.BankSeen() then Empty(T("Abra o banco uma vez neste personagem para incluir o que está guardado.", "Open the bank once on this character to include what's stored there.")) end
	for _, g in ipairs(groups) do SwapRows(p, g) end
	if waiting > 0 then Empty(string.format(T("Esperando o jogo mandar %d itens...", "Waiting for the game to send %d items..."), waiting)) end

	-- kits, scrolls and reagents it has that go on what it wears
	local owned = ns.EnchantsOwned(p)
	if #owned > 0 then
		Section(T("Encantamentos com o que você tem", "Enchants with what you have"),
			T("Kits, pergaminhos e materiais das suas bolsas e do banco que servem no que você usa.", "Kits, scrolls and reagents in your bags and bank that go on what you wear."))
	end
	for _, o in ipairs(owned) do
		local how
		if o.use == "mats" then
			how = (o.known and T("Você sabe fazer e tem os materiais: ", "You can make it and have the reagents: ")
				or T("Você tem os materiais, leve a um encantador: ", "You have the reagents, take them to an enchanter: ")) .. ns.MatsText(o.mats)
		elseif o.use == "scroll" then how = T("Você tem o pergaminho pronto", "You have the ready scroll")
		else how = T("Você já tem", "You already have it") end
		if o.inBank then how = how .. T(" (no banco)", " (in the bank)") end
		Item({
			icon = ItemIcon(o.item or o.e.link), link = o.item or o.e.link, color = COLOR.good,
			title = "|cffffffff" .. ns.EnchantName(o.id) .. "|r  |cffa0a0a0" .. ns.SlotName(o.e.slot) .. "|r",
			text = "|cffd8d8d8" .. D.ENCH[o.id].fx .. "|r", sub = how,
		})
	end

	-- worn now, one row per slot, with the enchant it has (or "none") and a check when it's the ideal one; what to put
	-- there is on the Enchants tab only (asked in game)
	local bySlot = {}
	for _, e in ipairs(ns.Enchants(p)) do
		if e.link and not bySlot[e.slot] then bySlot[e.slot] = e end
	end
	Section(T("Equipado agora", "Worn now"), string.format(T("Cada espaço com o encantamento que tem; o visto marca os que já estão com o ideal para %s. As sugestões estão na aba Encantamentos.",
		"Each slot with the enchant it has; the check marks the ones that already have the ideal one for %s. The suggestions are on the Enchants tab."), p.spec.name))
	local eq = ns.Equipped()
	for _, slot in ipairs(ns.SLOTS) do
		local e, ench = eq[slot], bySlot[slot]
		local row = {
			icon = e and ItemIcon(e.link) or ICON_SLOT, link = e and e.link,
			title = e and (e.link .. "  |cffa0a0a0" .. ns.SlotName(slot) .. "|r")
				or ("|cffa0a0a0" .. ns.SlotName(slot) .. "|r  " .. T("|cff808080vazio|r", "|cff808080empty|r")),
		}
		if ench then
			local line = ns.EnchantStatus(ench)
			row.text, row.state = line.text, line.check
			row.color = (ench.state == "best" and COLOR.good) or ((ench.state == "low" or ench.state == "alt") and COLOR.easy) or COLOR.warn
		end
		Item(row)
	end
end

local CHECK = "|TInterface\\RaidFrame\\ReadyCheck-Ready:24:24|t"

-- the enchant a slot has: text = "Enchant: <its name, the item's own line, or none>"; check = the check mark when
-- it's the ideal one
function ns.EnchantStatus(e)
	local best = e.state == "best"
	local now = (e.now and ns.EnchantName(e.now) .. (e.state == "low" and T(" (de baixo custo)", " (low cost)") or ""))
		or (e.state == "other" and e.text)
		or (e.state == "other" and T("outro", "another"))
		or T("nenhum", "none")
	return {
		text = (best and "|cff40ff40" or "|cffff8040") .. T("Encantamento:", "Enchant:") .. "|r " .. (best and "|cffffffff" or "|cffd8d8d8") .. now .. "|r",
		check = best and CHECK or nil,
	}
end

-- groups by kind of source (item.src.kind), shown in this order, after the Tier 0 / 0.5 section (T05Section). main = the group's own kind: its rows
-- don't repeat it ("Dungeon: ..."); other kinds in the group keep their name in front. all = every item that
-- beats what is worn (no limit of PER_SLOT per slot). places = a title per dungeon in it (asked in game).
local GROUPS = {
	{ kinds = { drop = true, pvp = true }, main = "drop", places = true, color = COLOR.mid, title = function()
		if ns.PvPOn() then return T("Masmorras e JxJ", "Dungeons and PvP") end
		return T("Masmorras", "Dungeons")
	end },
	{ kinds = { vendor = true, rep = true, quest = true, craft = true }, color = COLOR.easy, title = function() return T("Vendedor, reputação, missão, profissão", "Vendor, reputation, quest, profession") end },
	{ kinds = { world = true }, main = "world", color = COLOR.mid, title = function()
		return ns.HasPrices() and T("Leilão e drops do mundo", "Auction house and world drops") or T("Drops do mundo", "World drops")
	end },
	{ kinds = { raid = true }, main = "raid", raid = true, color = COLOR.hard, title = function() return T("Raides (Barrow Deeps, Hyjal Summit, Onyxia)", "Raids (Barrow Deeps, Hyjal Summit, Onyxia)") end },
}
local PER_SLOT = 2

-- the items (biggest gain first) put together by dungeon: the dungeons in the order of their biggest gain, then the
-- ones with no known place, then PvP. Sets u.place (the title) and u.where (the boss, without the dungeon's name)
local function ByPlace(list)
	local groups, byKey = {}, {}
	for i, u in ipairs(list) do
		local src = u.item.src
		local place, where = ns.PlaceIn(src.text)
		u.place = place or (src.kind == "pvp" and T("JxJ", "PvP")) or T("Masmorra não informada", "Dungeon not known")
		u.where = where ~= "" and where or T("chefe não informado", "boss not known")
		local g = byKey[u.place]
		if not g then
			g = { rank = (src.kind == "pvp" and 2000 or not place and 1000 or 0) + i, items = {} }
			byKey[u.place] = g
			groups[#groups + 1] = g
		end
		g.items[#g.items + 1] = u
	end
	table.sort(groups, function(a, b) return a.rank < b.rank end)
	local out = {}
	for _, g in ipairs(groups) do
		for _, u in ipairs(g.items) do out[#out + 1] = u end
	end
	return out
end

-- a reputation item's source line in green when the character has the standing it needs, red when not, with
-- the character's standing (D.REP_NEED from Reps.lua)
local function RepColored(id, text)
	local need = D.REP_NEED and D.REP_NEED[id]
	if not need then return text end
	local have, label = ns.RepStanding(need.faction)
	local ok = have and have >= need.standing
	local you = label and string.format(T(" (você: %s)", " (you: %s)"), label) or T(" (você ainda não tem essa reputação)", " (you don't have this reputation yet)")
	return (ok and "|cff40ff40" or "|cffff6060") .. text .. "|r|cffa0a0a0" .. you .. "|r"
end

-- " (visto há 3 dias)", in grey: when Auctionator last saw it
local function SeenText(age)
	local when
	if age == 0 then when = T("visto hoje", "seen today")
	elseif age == 1 then when = T("visto ontem", "seen yesterday")
	elseif age then when = string.format(T("visto há %d dias", "seen %d days ago"), age) end
	return when and (" |cffa0a0a0(" .. when .. ")|r") or ""
end

-- "leilão 12g (visto há 3 dias)": the price Auctionator last saw
local function SeenPrice(price, age)
	if not price then return nil end
	return "|cffffd100" .. T("leilão ", "auction ") .. ns.Money(price) .. "|r" .. SeenText(age)
end

-- "Últimos preços: hoje às 14:32.": the list follows every scan by itself, this shows that it did
local function UpdatedText()
	local at = ns.AuctionUpdated()
	if not at then return "" end
	local today = date("%Y%m%d", at) == date("%Y%m%d")
	local day = today and T("hoje", "today") or date(T("%d/%m", "%b %d"), at)
	return "\n|cffffd100" .. string.format(T("Últimos preços: %s às %s.", "Latest prices: %s at %s."), day, date("%H:%M", at)) .. "|r"
end

-- the auction house section: the best item per slot that Auctionator saw in the last days, once its search is done
-- (list nil: no Auctionator, then only a line about it)
local function AuctionSection(p, list)
	if not list then
		Empty(T("Se você instalar o Auctionator, aparecem aqui também os itens à venda no leilão.",
			"If you install Auctionator, items for sale on the auction house show up here too."))
		return
	end
	Section(T("No leilão", "On the auction house"), T(
		"Itens azuis ou melhores que o Auctionator viu à venda nos últimos 7 dias, que você já pode usar: o melhor de cada espaço, com o menor preço da última varredura. Depois de cada varredura a lista se refaz sozinha.",
		"Blue or better items Auctionator saw for sale in the last 7 days that you can already use: the best per slot, with the lowest price of its last scan. After each scan the list is made again by itself.") .. UpdatedText())
	for _, u in ipairs(list) do
		local name, _, quality = ns.Info(u.link)
		if not name then name, _, quality = ns.Info(u.id) end
		Item({
			icon = ItemIcon(u.id), link = u.link, color = COLOR.mid, state = Gain(u.pct),
			title = QualityColor(quality) .. (name or ("item " .. u.id)) .. "|r  |cffa0a0a0" .. ns.SlotLabel(u) .. "|r",
			text = SeenPrice(u.price, u.age) or T("leilão", "auction house"),
			sub = DiffLines(p, u),
		})
	end
	if #list == 0 then
		Empty(T("Nada à venda nos últimos 7 dias é melhor que o equipado agora.", "Nothing for sale in the last 7 days beats what you wear now."))
	end
end

-- the whole tab waits while the lists load and the auction house is searched, with one loading panel: the
-- sections then show all at once and don't change while you read them (seen in game: items appearing and going).
-- The lists wait LISTS_WAIT seconds at most (some items never come).
local LISTS_WAIT = 10
local listsSince

local function LoadingPanel(waiting, listsDone, status, prog)
	Section(T("Carregando equipamentos...", "Loading gear..."))
	local lists = listsDone and T("|cff40ff40prontas|r", "|cff40ff40ready|r")
		or string.format(T("esperando o jogo mandar %d itens", "waiting for the game to send %d items"), waiting)
	local ah
	if status == "building" then
		prog = prog or {}
		ah = prog.phase == "compare"
			and string.format(T("comparando %d de %d itens que você pode usar", "comparing %d of %d items you can use"), prog.done or 0, prog.total or 0)
			or string.format(T("lendo %d de %d ofertas do Auctionator", "reading %d of %d Auctionator entries"), prog.done or 0, prog.total or 0)
		if (prog.pass or 1) > 1 then ah = ah .. string.format(T(" (passada %d: itens que o jogo mandou depois)", " (pass %d: items the game sent late)"), prog.pass) end
	elseif status == "lists" then
		ah = T("começa quando as listas estiverem prontas", "starts once the lists are ready")
	end
	Item({
		icon = "Interface\\Icons\\INV_Misc_PocketWatch_01", color = COLOR.easy,
		title = T("Montando as sugestões; tudo aparece de uma vez quando terminar.", "Putting the suggestions together; everything shows at once when it's done."),
		text = T("Listas: ", "Lists: ") .. lists .. (ah and ("\n" .. T("Leilão: ", "Auction house: ") .. ah) or ""),
	})
end

-- the Tier 0 / 0.5 section, first in the tab: every piece of the class's Tier 0.5 set the character doesn't have,
-- with the part of the chain that gives it and the Tier 0 piece it takes (green: you have it; red: where it drops).
-- Each piece can be hidden with its button (per character); "Mostrar ocultas" lists them again. Other Tier 0.5
-- quest items that beat what is worn (the paladin's hammer) follow. (asked in game)
local showHiddenT05 = false
local function T05Section(p, rows, extra)
	if #rows == 0 and #extra == 0 then return end
	local giver = p.faction == "Horde" and T("Mokvar, no Vale da Sabedoria de Orgrimmar", "Mokvar, Valley of Wisdom in Orgrimmar")
		or T("Deliana, no Grande Trono de Altaforja", "Deliana, The High Seat in Ironforge")
	Section(T("Conjuntos T0 e T0.5 (Tier 0 e 0.5)", "Tier 0 and 0.5 sets"), string.format(T(
		"As peças do T0.5 que você ainda não tem. A cadeia começa no nível 58 com %s, em 4 partes, e cada peça troca a mesma peça do T0, que cai nas masmorras.",
		"The Tier 0.5 pieces you don't have yet. The chain starts at level 58 with %s, in 4 parts, and each piece takes the same Tier 0 piece, which drops in dungeons."), giver))
	local hidden = 0
	for _, r in ipairs(rows) do
		if r.hidden then hidden = hidden + 1 end
		if not r.hidden or showHiddenT05 then
			local t0 = r.t0
			local t0Line
			if t0 and r.haveT0 then
				t0Line = "|cff40ff40" .. string.format(T("Troca o T0: %s (você tem)", "Takes Tier 0: %s (you have it)"), t0.name) .. "|r"
			elseif t0 then
				local from = t0.boss and (t0.trash and string.format(T("%s ou monstros comuns", "%s or trash"), t0.boss) or t0.boss) or T("monstros comuns", "trash")
				local bind = t0.bind == "BoE" and T("vinculado ao equipar, pode estar no leilão", "binds when equipped, may be on the auction house")
					or T("vinculado ao pegar", "binds when picked up")
				t0Line = "|cffff6060" .. string.format(T("Falta o T0: %s", "Missing Tier 0: %s"), t0.name) .. "|r|cffa0a0a0 · "
					.. from .. ", " .. T(t0.where[1], t0.where[2]) .. " (" .. bind .. ")|r"
				local price = t0.bind == "BoE" and SeenPrice(ns.AuctionPrice(t0.id))
				if price then t0Line = t0Line .. "\n" .. price end
			end
			local best = r.best
			local slot = r.slot
			Item({
				icon = ItemIcon(r.id), link = r.id, color = r.hidden and COLOR.gray or COLOR.mid,
				state = best and best.delta > 0 and Gain(best.pct) or nil,
				title = ItemName(r.id) .. "  |cffa0a0a0" .. ns.SlotName(r.invSlot) .. "|r",
				text = string.format(T("Parte %d da cadeia do T0.5", "Part %d of the Tier 0.5 chain"), r.part or 0) .. (t0Line and ("\n" .. t0Line) or ""),
				sub = best and best.delta > 0 and DiffLines(p, best)
					or T("|cffa0a0a0não melhora o que você usa agora, mas faz parte do conjunto|r", "|cffa0a0a0doesn't beat what you wear now, but it's part of the set|r"),
				onHide = function() ns.SetT05Hidden(slot, not r.hidden) end,
				hideIcon = r.hidden and "Interface\\Buttons\\UI-PlusButton-Up" or nil,
				hideTip = r.hidden and T("Mostrar esta peça de novo", "Show this piece again") or T("Ocultar esta peça", "Hide this piece"),
			})
		end
	end
	for _, u in ipairs(extra) do
		Item({
			icon = ItemIcon(u.id), link = u.id, color = COLOR.mid, state = Gain(u.pct),
			title = ItemName(u.id) .. "  |cffa0a0a0" .. ns.SlotLabel(u) .. "|r",
			text = u.item.src.text,
			sub = DiffLines(p, u),
		})
	end
	if hidden > 0 then
		Item({
			text = string.format(T("|cffa0a0a0Mostrar as peças ocultas (%d)|r", "|cffa0a0a0Show the hidden pieces (%d)|r"), hidden),
			checked = showHiddenT05,
			onCheck = function(self) showHiddenT05 = self:GetChecked() and true or false if ns.Refresh then ns.Refresh() end end,
		})
	end
end

local function UpgradesTab(p)
	local list, _, waiting = ns.Upgrades(p)
	local t05Rows, t05Wait = ns.T05Set(p)
	waiting = waiting + t05Wait
	local now = (GetTime and GetTime()) or time()
	if waiting > 0 then
		if not listsSince then
			listsSince = now
			C_Timer.After(LISTS_WAIT + 0.5, function() if ns.Refresh then ns.Refresh() end end)
		end
	else
		listsSince = nil
	end
	local listsDone = not (listsSince and now - listsSince < LISTS_WAIT)
	local inLists = {}
	for _, u in ipairs(list) do inLists[u.id] = true end
	-- the class's Tier 0 pieces are in the Tier 0 / 0.5 section, not in the auction house one too
	if ns.T05On(p) then
		for _, e in pairs(D.T0[p.class]) do inLists[e.id] = true end
	end
	local ahList, ahStatus, ahProg = ns.AuctionUpgrades(p, inLists, listsDone)
	if not listsDone or ahStatus == "lists" or ahStatus == "building" then
		LoadingPanel(waiting, listsDone, ahStatus, ahProg)
		return
	end

	local t05Extra = {}
	for _, u in ipairs(list) do
		if u.item.src.kind == "t05" then t05Extra[#t05Extra + 1] = u end
	end
	T05Section(p, t05Rows, t05Extra)

	for _, g in ipairs(GROUPS) do
		local perSlot, shown = {}, {}
		for _, u in ipairs(list) do
			if g.kinds[u.item.src.kind or "drop"] then
				local key = ns.SlotGroup(u)
				perSlot[key] = (perSlot[key] or 0) + 1
				if g.all or perSlot[key] <= PER_SLOT then shown[#shown + 1] = u end
			end
		end
		if #shown > 0 then
			Section(g.title(), g.raid and T("Os raides abriram em 9/12/2026. Os bônus de mundo não valem dentro deles.", "The raids opened on Dec 9, 2026. World buffs don't work inside them.") or nil)
			table.sort(shown, function(a, b) return a.delta > b.delta end)
			if g.places then shown = ByPlace(shown) end
			local last
			for _, u in ipairs(shown) do
				local where = u.item.src.text
				if g.places then
					if u.place ~= last then SubSection(u.place) last = u.place end
					where = u.where
				end
				local tags = {}
				-- "levelling" says nothing at 60: the where-to-get line already names the reputation or quest
				for _, s in ipairs(u.sets) do
					if not (s == "level" and p.level >= 60) then tags[#tags + 1] = ns.SET_NAME[s]() end
				end
				if u.owned then tags[#tags + 1] = T("|cff40ff40você já tem|r", "|cff40ff40you have it|r") end
				if u.minLevel and u.minLevel > p.level then tags[#tags + 1] = string.format(T("|cffff8040nível %d|r", "|cffff8040level %d|r"), u.minLevel) end
				if u.item.unverified then tags[#tags + 1] = T("número a confirmar", "id to confirm") end
				-- what Auctionator last saw it sold for (only items that can be traded have one)
				local price = SeenPrice(ns.AuctionPrice(u.id))
				Item({
					icon = ItemIcon(u.id), link = u.id, color = g.color, state = Gain(u.pct),
					title = ItemName(u.id) .. "  |cffa0a0a0" .. ns.SlotLabel(u) .. "|r",
					text = RepColored(u.id, (u.item.src.kind == g.main and "" or ((D.KIND_NAME[u.item.src.kind] or "") .. ": ")) .. where)
						.. (price and ("\n" .. price) or "")
						.. CraftText(D.CRAFT and D.CRAFT[u.id]),
					sub = table.concat(tags, " · ") .. "\n" .. DiffLines(p, u),
				})
			end
		end
	end
	if #list == 0 and #t05Rows == 0 then
		Section(T("Equipamentos", "Gear"))
		Empty(T("Nenhum item das listas é melhor que o equipado agora.", "No item from the lists beats what you wear now."))
	end

	AuctionSection(p, ahList)

	Empty(string.format(T("Listas conferidas em %s.", "Lists checked on %s."), D.CHECKED))
end

-- auction price of an enchant that is an item (arcanum, armor kit, scope); enchanting spells have none
local function EnchantPrice(id)
	local def = D.ENCH[id]
	local price = def and def.item and ns.Price(id)
	return price and ("  |cffffd100" .. T("leilão ", "auction ") .. ns.Money(price) .. "|r") or ""
end

-- one enchant on one line: colored label, white name, light-grey effect, then how to get it and the price
-- buy: when it's for sale on the auction house for a low-cost price, only its price there, without how to make it
-- (the low-cost one); applied: it's the one on the item, nothing to buy or make
local function EnchantLine(label, color, id, buy, applied)
	if not id then return nil end
	local def = D.ENCH[id]
	if not def then return color .. label .. "|r " .. id end
	if applied then
		return color .. label .. "|r |cffffffff" .. ns.EnchantName(id) .. "|r: |cffd8d8d8" .. def.fx .. "|r  |cff40ff40" .. T("aplicado", "applied") .. "|r"
	end
	local price, age
	if buy then price, age = ns.EnchantAuction(id) end
	if price and price <= ns.LOW_MAX then
		return color .. label .. "|r |cffffffff" .. ns.EnchantName(id) .. "|r: |cffd8d8d8" .. def.fx .. "|r\n|cffffd100"
			.. (def.spell and T("Pergaminho pronto no leilão: ", "Ready scroll on the auction house: ") or T("Pronto no leilão: ", "Ready on the auction house: "))
			.. ns.Money(price) .. "|r" .. SeenText(age)
	end
	local line, mats = ns.EnchantCraft(id)
	return color .. label .. "|r |cffffffff" .. ns.EnchantName(id) .. "|r: |cffd8d8d8" .. def.fx .. "|r"
		.. (def.how and ("  |cffa0a0a0(" .. def.how .. ")|r") or "") .. EnchantPrice(id)
		-- how to make it, below, in grey: profession and skill, recipe, reagents' cost, the ready scroll; the reagents
		.. (line and ("\n|cffc0c0c0" .. line .. "|r") or "")
		.. (mats and mats ~= "" and ("\n|cffa0a0a0" .. mats .. "|r") or "")
end

-- until the game sends the items a list would show without names and change a moment later (seen in game), so the tab
-- (key) waits for them, ITEMS_WAIT seconds at most (some never come), once per spec
local ITEMS_WAIT = 6
local waitFor, waitSince = {}, {}
local function ItemsLoading(key, p, waiting, total, title, text)
	if waiting == 0 then return false end
	local now = (GetTime and GetTime()) or time()
	if waitFor[key] ~= p.spec.key then
		waitFor[key], waitSince[key] = p.spec.key, now
		C_Timer.After(ITEMS_WAIT + 0.5, function() if ns.Refresh then ns.Refresh() end end)
	end
	if now - waitSince[key] >= ITEMS_WAIT then return false end
	Section(title)
	Item({
		icon = "Interface\\Icons\\INV_Misc_PocketWatch_01", color = COLOR.easy, title = text,
		text = string.format(T("O jogo já mandou %d de %d itens.", "The game has sent %d of %d items."), total - waiting, total),
	})
	return true
end

local function EnchantTab(p)
	local list = ns.Enchants(p)
	local waiting, total = ns.EnchantsWaiting(list)
	if ItemsLoading("enchants", p, waiting, total, T("Carregando encantamentos...", "Loading enchants..."),
		T("Vendo o que você usa, os materiais e os preços.", "Checking what you wear, the reagents and the prices.")) then return end
	local note = ns.HasPrices() and T("Ótimo: o melhor para a especialização. Baixo custo: um menor, de até 2 de ouro; de preferência um que esteja à venda pronto no leilão.",
		"Best: the top pick for the spec. Low cost: a smaller one, up to 2 gold; one for sale ready on the auction house when there is any.")
		or T("Ótimo: o melhor para a especialização. Baixo custo: um menor, com materiais simples.",
			"Best: the top pick for the spec. Low cost: a smaller one, with simple reagents.")
	if D.ENCHANTS_NOTE[p.spec.key] then note = note .. " " .. D.ENCHANTS_NOTE[p.spec.key] end
	if p.level < 60 then
		note = note .. " " .. T("A lista pensa no nível 60: subindo de nível, o baixo custo basta, porque o item vai ser trocado logo.",
			"The list plans for level 60: while levelling, the low-cost one is enough, as the item will be replaced soon.")
	end
	Section(string.format(T("Encantamentos para %s", "Enchants for %s"), p.spec.name), note)
	if #list == 0 then Empty(T("Ainda não há encantamentos para esta especialização.", "No enchants for this spec yet.")) end
	for _, e in ipairs(list) do
		local state = (e.state == "best" and T("|cff40ff40ideal|r", "|cff40ff40ideal|r"))
			or (e.state == "low" and T("|cff66b3ffbaixo custo aplicado|r", "|cff66b3fflow cost applied|r"))
			or (e.state == "alt" and T("|cffffd100boa alternativa|r", "|cffffd100good alternative|r"))
			or (e.state == "other" and (T("|cffff8040outro|r", "|cffff8040another|r") .. (e.text and (" |cffa0a0a0(" .. e.text .. ")|r") or "")))
			or (e.state == "none" and T("|cffff8040falta|r", "|cffff8040missing|r"))
			or T("|cff808080nada equipado|r", "|cff808080nothing worn|r")
		if e.fromRole then state = state .. " |cffa0a0a0" .. T("(fora da lista da especialização: o melhor do papel)", "(not on the spec's list: the role's best)") .. "|r" end
		Item({
			icon = e.link and ItemIcon(e.link) or ICON_SLOT, link = e.link,
			color = (e.state == "low" and COLOR.easy) or ((e.link and e.state ~= "best") and COLOR.warn) or COLOR.gray,
			title = ns.SlotName(e.slot) .. "  " .. state,
			-- both on the same font size, told apart by the label's color (green best, blue low cost)
			-- the best one takes a reagent that binds when picked up: a second one without it (asked in game)
			text = (EnchantLine(T("Ótimo:", "Best:"), "|cff40ff40", e.best) or "")
				.. (e.unbound and ("\n" .. EnchantLine(T("Ótimo sem material vinculado:", "Best without soulbound reagents:"), "|cff40ff40", e.unbound, false, e.now == e.unbound)) or "")
				.. "\n" .. (EnchantLine(T("Baixo custo:", "Low cost:"), "|cff66b3ff", e.state == "low" and e.now or e.low, true, e.state == "low")
					or ("|cff66b3ff" .. T("Baixo custo:", "Low cost:") .. "|r |cff808080"
						.. (#e.lows > 0 and (ns.HasPrices() and T("nenhum até 2 de ouro para este item", "none up to 2 gold for this item") or T("nenhum que sirva neste item", "none that goes on this item")) or T("nenhum para este espaço", "none for this slot")) .. "|r")),
		})
	end
end

-- one list, a line per kind of consumable (asked in game): what the character has with how many, or, when it has none,
-- the best one and a low-cost one
local function ConsName(c) return QualityColor(c.quality) .. (c.name or ("item " .. c.id)) .. "|r" end
-- marks the recommended kinds in the list; not on the box above it, where it was confusing (asked in game)
local STAR = "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_1:14:14|t "
local ICON_REC = "Interface\\Icons\\INV_Misc_Bag_10"
-- the ones to have at least, on top of the tab (asked in game): the minimum while levelling, what to take to raids at 60
local function ConsRecommended(p, rows, stack, groups)
	local list, have, raid = ns.ConsRecommended(p, rows, stack, groups)
	if #list == 0 then return end
	local lines = {}
	for _, e in ipairs(list) do
		local row, name = e.row, ns.ConsFamilyName(e.row.key)
		if e.by then
			lines[#lines + 1] = "|cff40ff40" .. name .. ":|r |cffd8d8d8" .. string.format(T("coberto por %s", "covered by %s"), ConsName(e.by.have[1])) .. "|r"
		elseif e.ok then
			local n = 0
			for _, c in ipairs(row.have) do n = n + c.count end
			lines[#lines + 1] = "|cff40ff40" .. name .. ":|r |cffd8d8d8" .. string.format(T("tem %d", "have %d"), n) .. "|r"
		else
			-- the minimum is the low-cost one when there is one; for raids, the best
			local low = row.low and row.low.price and row.low
			local c = not raid and low or row.best
			local function Name(x) return ConsName(x) .. (x.price and ("  |cffffd100" .. ns.Money(x.price) .. "|r") or "") end
			lines[#lines + 1] = "|cffff8040" .. name .. ":|r " .. Name(c) .. (raid and low and (T(" ou ", " or ") .. Name(low)) or "")
		end
	end
	local all = have == #list
	Item({
		icon = ICON_REC, color = all and COLOR.good or COLOR.mid, state = all and CHECK or nil,
		title = (raid and T("Recomendado para levar às raides", "Recommended to take to raids") or string.format(T("Mínimo recomendado no nível %d", "Recommended minimum at level %d"), p.level))
			.. "  |cffd8d8d8" .. string.format(T("tem %d de %d", "have %d of %d"), have, #list) .. "|r",
		text = table.concat(lines, "\n"),
		sub = raid and T("O resto da lista é um ganho a mais.", "The rest of the list is a bonus on top.")
			or p.level >= 60 and T("O resto da lista é um ganho a mais.", "The rest of the list is a bonus on top.")
			or T("O resto da lista é um ganho a mais. Comida que deixa 'Bem alimentado' também dá 5% a mais de experiência ao matar.", "The rest of the list is a bonus on top. Food that gives Well Fed also gives 5% more experience from kills."),
	})
end

-- covered: another one of its group, of which only one counts, is in the bags already
local function ConsRow(row, covered)
	local lines = {}
	local function Offer(label, color, c)
		lines[#lines + 1] = color .. label .. "|r " .. ConsName(c) .. ": |cffd8d8d8" .. c.fx .. "|r"
			.. (c.price and ("  |cffffd100" .. ns.Money(c.price) .. "|r") or "")
	end
	local function Has(c)
		return ConsName(c) .. ": |cffd8d8d8" .. c.fx .. "|r  |cff40ff40" .. string.format(T("você tem %d", "you have %d"), c.count) .. "|r"
			.. (c.inBank > 0 and (" |cffa0a0a0" .. string.format(T("(%d no banco)", "(%d in the bank)"), c.inBank) .. "|r") or "")
	end
	local ok = #row.have > 0
	if ok then
		for _, c in ipairs(row.have) do lines[#lines + 1] = Has(c) end
	else
		if row.bestCheap then
			Offer(T("Ótimo e baixo custo:", "Best and low cost:"), "|cff40ff40", row.best)
		else
			Offer(T("Ótimo:", "Best:"), "|cff40ff40", row.best)
			-- a weaker one of unknown price isn't called low cost
			if row.low then Offer(row.low.price and T("Baixo custo:", "Low cost:") or T("Mais simples:", "Simpler:"), "|cff66b3ff", row.low) end
		end
		for _, c in ipairs(row.weak) do lines[#lines + 1] = "|cffa0a0a0" .. T("Fraco para o seu nível:", "Weak for your level:") .. "|r " .. Has(c) end
	end
	local shown = row.have[1] or row.best
	local n = 0
	for _, c in ipairs(row.have) do n = n + c.count end
	Item({
		icon = ItemIcon(shown.id), link = shown.id, color = ok and COLOR.good or covered and COLOR.gray or COLOR.warn,
		title = (row.rec and STAR or "") .. ns.ConsFamilyName(row.key) .. "  " .. (ok and ("|cff40ff40" .. string.format(T("tem %d", "have %d"), n) .. "|r")
			or covered and T("|cffa0a0a0opcional: já tem outro deste grupo|r", "|cffa0a0a0optional: you have another of this group|r")
			or T("|cffff8040não tem|r", "|cffff8040none|r")),
		text = table.concat(lines, "\n"),
		state = ok and CHECK or nil,
	})
end

local function ConsTab(p)
	local rows, later, waiting, total = ns.Consumables(p)
	if ItemsLoading("cons", p, waiting, total, T("Carregando consumíveis...", "Loading consumables..."),
		T("Vendo quais servem para o seu nível.", "Checking which ones your level can use.")) then return end
	local stack, groups, have, kinds = ns.ConsGroups(rows)
	local note = string.format(T("Você tem %d de %d tipos.", "You have %d of %d kinds."), have, kinds)
	if ns.HasPrices() then
		note = note .. " " .. string.format(T("Baixo custo: até %s cada; comida e bebida, até %s.", "Low cost: up to %s each; food and drink, up to %s."),
			ns.Money(ns.ConsLimit(p)), ns.Money(ns.ConsLimit(p, "food")))
	end
	if not ns.BankSeen() then note = note .. " " .. T("Abra o banco uma vez para contar o que está guardado.", "Open the bank once to count what's stored there.") end
	if not ns.HasPrices() then note = note .. " " .. T("Se você instalar o Auctionator, aparecem os preços e a opção de baixo custo.", "If you install Auctionator, prices and the low-cost option show up.") end
	Section(string.format(T("Consumíveis para %s", "Consumables for %s"), p.spec.name), note .. "\n" .. D.CONS_NOTE)
	if #rows == 0 then Empty(T("Nada para o seu nível ainda.", "Nothing for your level yet.")) end
	ConsRecommended(p, rows, stack, groups)
	-- what adds up first, then what takes each other's place, grouped (asked in game)
	if #stack > 0 and #groups > 0 then SubSection(T("Somam entre si: pode usar todos", "These add up: use them all")) end
	for _, row in ipairs(stack) do ConsRow(row) end
	for _, g in ipairs(groups) do
		SubSection(g.def.name, g.def.note)
		for _, row in ipairs(g.rows) do ConsRow(row, g.have and not g.def.cooldown) end
	end
	if #later > 0 then
		local parts = {}
		for _, l in ipairs(later) do parts[#parts + 1] = string.format(T("%s (nível %d)", "%s (level %d)"), ns.ConsFamilyName(l.key), l.level) end
		Empty(T("Mais tarde: ", "Later: ") .. table.concat(parts, ", ") .. ".")
	end
end

----------------------------------------------------------------------------------------------------
-- header: character, spec (click to choose), what the stats look like against the caps

local function CapLine(p)
	local eq = ns.Equipped()
	local total, missing = ns.Totals(eq, p)
	local parts = {}
	local hitCap = ns.Cap(p, "hit")
	if hitCap then
		local hit = total.hit or 0
		local color = hit + 0.05 >= hitCap and "|cff40ff40" or "|cffff8040"
		if p.talentHit then
			-- one goal on the screen, the same number as in the priority line: gear and talents together
			parts[#parts + 1] = string.format(p.outside and T("Acerto contra chefes de masmorra: %s%s%%|r de %s%% (%s%% do equipamento + %s%% dos talentos)", "Hit against dungeon bosses: %s%s%%|r of %s%% (%s%% from gear + %s%% from talents)")
				or T("Acerto contra chefes de raide: %s%s%%|r de %s%% (%s%% do equipamento + %s%% dos talentos)", "Hit against raid bosses: %s%s%%|r of %s%% (%s%% from gear + %s%% from talents)"),
				color, ns.Num(hit + p.talentHit), ns.Num(ns.HitGoal(p)), ns.Num(hit), ns.Num(p.talentHit))
		else
			parts[#parts + 1] = string.format(p.outside and T("Acerto do equipamento: %s%s%%|r de %s%% (chefes de masmorra)", "Hit from gear: %s%s%%|r of %s%% (dungeon bosses)")
				or T("Acerto do equipamento: %s%s%%|r de %s%% (chefes de raide)", "Hit from gear: %s%s%%|r of %s%% (raid bosses)"), color, ns.Num(hit), ns.Num(hitCap))
			if (p.talentOff or 0) > 0 then
				parts[#parts + 1] = string.format(T("Mão secundária: +%s%% dos talentos", "Off hand: +%s%% from talents"), ns.Num(p.talentOff))
			end
		end
	end
	local defCap = ns.Cap(p, "def")
	if defCap then
		local def = total.def or 0
		local color = def >= defCap and "|cff40ff40" or "|cffff8040"
		parts[#parts + 1] = string.format(T("Defesa do equipamento: %s%d|r de %d", "Defense from gear: %s%d|r of %d"), color, def, defCap)
	end
	if missing > 0 then parts[#parts + 1] = string.format(T("|cffa0a0a0(%d itens carregando)|r", "|cffa0a0a0(%d items loading)|r"), missing) end
	return table.concat(parts, "   ·   ")
end

local function UpdateHeader(p)
	local _, classFile = UnitClass("player")
	local c = classFile and RAID_CLASS_COLORS and RAID_CLASS_COLORS[classFile]
	local name = (c and c.colorStr and ("|c" .. c.colorStr) or "|cffffffff") .. (UnitName("player") or "?") .. "|r"
	local mode = string.format(T("nível %d", "level %d"), p.level)
	-- the Gear tab says which levels it shows (options page)
	if tab == "upgrades" and p.level < 60 then
		local top, below = math.min(60, p.level + ns.LevelsAbove()), ns.LevelsBelow()
		mode = below > 0 and string.format(T("nível %d: itens do nível %d ao %d", "level %d: items from level %d to %d"), p.level, math.max(1, p.level - below), top)
			or string.format(T("nível %d: itens até o nível %d", "level %d: items up to level %d"), p.level, top)
	end
	header.name:SetText(string.format("%s  |cffc0c0c0%s|r", name, mode))
	header.spec:SetText(string.format(T("%s · %s%s", "%s · %s%s"), p.spec.name, D.ROLE_NAME[p.spec.role] or "",
		not p.auto and T(" (escolhida)", " (chosen)")
			or p.points[1] + p.points[2] + p.points[3] > 0 and T(" (pelos talentos)", " (from talents)")
			-- no points spent yet: the class's usual one
			or T(" (padrão: sem pontos de talento)", " (default: no talent points)")))
	-- with the tank box on, the line says whose order it is: the two orders can be nearly the same
	header.order:SetText((p.spec.statsOf and string.format(T("Prioridade de %s: ", "%s priority: "), p.spec.statsOf) or T("Prioridade: ", "Priority: ")) .. ((p.level < 60 and D.LEVEL_ORDER[p.spec.key]) or (p.outside and D.OUTSIDE.order[p.spec.key]) or D.STAT_ORDER[p.spec.key] or "?"))
	header.caps:SetText(CapLine(p))
	local showPvp = tab == "upgrades"
	header.pvp:SetShown(showPvp)
	header.pvp.label:SetShown(showPvp)
	header.pvp:SetChecked(ns.PvPOn())
	header.pvp.label:SetText(T("Itens de JxJ", "PvP items"))
	local dps = p.spec.role == "tank" and (p.spec.statsOf or (D.TANK_DPS[p.spec.key] and D.TANK_DPS[p.spec.key].statsOf))
	header.tank:SetShown(dps and true or false)
	header.tank.label:SetShown(dps and true or false)
	header.tank:SetChecked(ns.TankDps())
	header.tank.label:SetText(dps and string.format(T("Atributos de %s", "%s stats"), dps) or "")
	-- under the tank box when there is one: the line has no room for both
	local choice = ns.RaidChoice(p.class, p.level)
	header.raid:SetShown(choice)
	header.raid.label:SetShown(choice)
	header.raid:SetChecked(not p.outside)
	header.raid.label:SetText(T("Itens de raide", "Raid gear"))
	header.raid:ClearAllPoints()
	header.raid:SetPoint("TOPRIGHT", -110, dps and -47 or -27)
end

local function SpecMenu(owner)
	local _, class = UnitClass("player")
	local me = ns.Me()
	local current = me and me.spec
	local specs = D.SPECS[class] or {}
	if MenuUtil and MenuUtil.CreateContextMenu then
		MenuUtil.CreateContextMenu(owner, function(_, root)
			root:CreateTitle(T("Especialização", "Spec"))
			local function Radio(label, key)
				if root.CreateRadio then
					root:CreateRadio(label, function() return current == key end, function() ns.SetSpec(key) end)
				else
					root:CreateButton(label, function() ns.SetSpec(key) end)
				end
			end
			Radio(T("Automático (pelos talentos)", "Automatic (from talents)"), nil)
			for _, s in ipairs(specs) do Radio(s.name .. " · " .. (D.ROLE_NAME[s.role] or ""), s.key) end
		end)
	else
		-- no menu API: go to the next spec, then back to automatic
		local nextKey
		if not current then nextKey = specs[1] and specs[1].key
		else
			for i, s in ipairs(specs) do if s.key == current then nextKey = specs[i + 1] and specs[i + 1].key end end
		end
		ns.SetSpec(nextKey)
	end
end

-- the options page; closes the window only when they open
function ns.OptionsFromWindow()
	if InCombatLockdown and InCombatLockdown() then ns.OpenOptions() return end
	if ns.OpenOptions() then
		if window then window:Hide() end
	else
		print(T("Well Geared: este cliente não tem painel de opções para addons; use /wellgeared minimap e /wellgeared idioma.",
			"Well Geared: this client has no options panel for addons; use /wellgeared minimap and /wellgeared language."))
	end
end

local function BuildHeader()
	header = CreateFrame("Frame", nil, window)
	header:SetPoint("TOPLEFT", window.hasPortrait and 62 or 14, -28)
	header:SetPoint("TOPRIGHT", -14, -28)
	header:SetHeight(84)
	header.name = header:CreateFontString(nil, "ARTWORK", "GameFontHighlightLarge")
	header.name:SetPoint("TOPLEFT", 2, -4)
	header.specButton = CreateFrame("Button", nil, header, "UIPanelButtonTemplate")
	header.specButton:SetSize(110, 22)
	header.specButton:SetPoint("TOPLEFT", 0, -26)
	header.specButton:SetScript("OnClick", function(self) SpecMenu(self) end)
	header.spec = header:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	header.spec:SetPoint("LEFT", header.specButton, "RIGHT", 8, 0)
	header.order = header:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	header.order:SetPoint("TOPLEFT", 2, -54)
	header.order:SetPoint("RIGHT", -2, 0)
	header.order:SetJustifyH("LEFT")
	header.caps = header:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	header.caps:SetPoint("TOPLEFT", 2, -70)
	header.caps:SetPoint("RIGHT", -2, 0)
	header.caps:SetJustifyH("LEFT")
	-- PvP items on or off: a small box on the right of the spec line, on the Equipamentos tab only
	local pvp = CreateFrame("CheckButton", nil, header)
	pvp:SetSize(20, 20)
	pvp:SetPoint("TOPRIGHT", -2, -27)
	pvp:SetNormalTexture("Interface\\Buttons\\UI-CheckBox-Up")
	pvp:SetPushedTexture("Interface\\Buttons\\UI-CheckBox-Down")
	pvp:SetHighlightTexture("Interface\\Buttons\\UI-CheckBox-Highlight", "ADD")
	pvp:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check")
	pvp:SetScript("OnClick", function(self) ns.SetPvP(self:GetChecked() and true or false) end)
	pvp:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:SetText(T("Itens de JxJ nas sugestões: reputação de Vale Alterac e Bacia Arathi, patentes de honra.",
			"PvP items in the upgrades: Alterac Valley and Arathi Basin reputation, honor ranks."), 1, 1, 1, 1, true)
		GameTooltip:Show()
	end)
	pvp:SetScript("OnLeave", function() GameTooltip:Hide() end)
	pvp.label = header:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	pvp.label:SetPoint("RIGHT", pvp, "LEFT", -2, 0)
	header.pvp = pvp
	-- tanks: damage stats on or off, on the same line, on every tab (asked in game)
	local tank = CreateFrame("CheckButton", nil, header)
	tank:SetSize(20, 20)
	tank:SetPoint("TOPRIGHT", -110, -27)
	tank:SetNormalTexture("Interface\\Buttons\\UI-CheckBox-Up")
	tank:SetPushedTexture("Interface\\Buttons\\UI-CheckBox-Down")
	tank:SetHighlightTexture("Interface\\Buttons\\UI-CheckBox-Highlight", "ADD")
	tank:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check")
	tank:SetScript("OnClick", function(self) ns.SetTankDps(self:GetChecked() and true or false) end)
	tank:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:SetText(T("Continua tanque (com escudo, se a classe usa), mas os itens, encantamentos e consumíveis seguem os atributos de dano. O escudo é escolhido pela armadura.",
			"Still a tank (with a shield, if the class uses one), but items, enchants and consumables follow the damage stats. The shield is picked by its armor."), 1, 1, 1, 1, true)
		GameTooltip:Show()
	end)
	tank:SetScript("OnLeave", function() GameTooltip:Hide() end)
	tank.label = header:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	tank.label:SetPoint("RIGHT", tank, "LEFT", -2, 0)
	header.tank = tank
	-- raid gear or not, on the same line, on every tab (asked in game): Core.lua, ns.SetRaid
	local raid = CreateFrame("CheckButton", nil, header)
	raid:SetSize(20, 20)
	raid:SetPoint("TOPRIGHT", -110, -27)
	raid:SetNormalTexture("Interface\\Buttons\\UI-CheckBox-Up")
	raid:SetPushedTexture("Interface\\Buttons\\UI-CheckBox-Down")
	raid:SetHighlightTexture("Interface\\Buttons\\UI-CheckBox-Highlight", "ADD")
	raid:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check")
	raid:SetScript("OnClick", function(self) ns.SetRaid(self:GetChecked() and true or false) end)
	raid:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:SetText(T("Marcado: prioridades contra chefes de raide, itens que caem em raides e os consumíveis para levar.\nDesmarcado: masmorras e mundo. Basta 6% de acerto, então os outros atributos decidem, e os itens de raide ficam de fora.",
			"On: priorities against raid bosses, items that drop in raids and the consumables to take there.\nOff: dungeons and the world. 6% hit is enough, so the other stats decide, and raid items are left out."), 1, 1, 1, 1, true)
		GameTooltip:Show()
	end)
	raid:SetScript("OnLeave", function() GameTooltip:Hide() end)
	raid.label = header:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	raid.label:SetPoint("RIGHT", raid, "LEFT", -2, 0)
	header.raid = raid
	-- a small, quiet gear at the top right, as in the sister addons: the options page. It closes the window, which
	-- would cover them. Not in the title bar: its art covers it there.
	local gear = CreateFrame("Button", nil, header)
	gear:SetSize(20, 20)
	gear:SetPoint("TOPRIGHT", -2, -3)
	gear:SetFrameLevel(header:GetFrameLevel() + 5)
	local gearIcon = gear:CreateTexture(nil, "ARTWORK")
	gearIcon:SetAllPoints()
	local okAtlas, setAtlas = false, nil
	if gearIcon.SetAtlas then okAtlas, setAtlas = pcall(gearIcon.SetAtlas, gearIcon, "QuestLog-icon-setting") end
	if not okAtlas or setAtlas == false or (gearIcon.GetAtlas and not gearIcon:GetAtlas()) then
		gearIcon:SetTexture("Interface\\Buttons\\UI-OptionsButton")
	end
	gearIcon:SetDesaturated(true)
	gear:SetAlpha(0.75)
	gear:SetScript("OnClick", ns.OptionsFromWindow)
	gear:SetScript("OnEnter", function(self)
		self:SetAlpha(1)
		gearIcon:SetDesaturated(false)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:AddLine(T("Opções", "Options"), 1, 1, 1)
		GameTooltip:AddLine(T("Níveis dos itens sugeridos, itens de JxJ, minimapa, idioma", "Levels of the suggested items, PvP items, minimap, language"), 0.7, 0.7, 0.7)
		GameTooltip:Show()
	end)
	gear:SetScript("OnLeave", function(self)
		self:SetAlpha(0.75)
		gearIcon:SetDesaturated(true)
		GameTooltip:Hide()
	end)
	header.gear = gear
end

----------------------------------------------------------------------------------------------------
-- window

local TABS = { "gear", "enchants", "upgrades", "cons", "score" }
local function TabLabel(key)
	if key == "gear" then return T("Início", "Home") end
	if key == "upgrades" then return T("Equipamentos", "Gear") end
	if key == "enchants" then return T("Encantamentos", "Enchants") end
	if key == "score" then return "Score" end
	return T("Consumíveis", "Consumables")
end

local function Relabel()
	for key, b in pairs(tabButtons) do b:SetText(TabLabel(key)) end
	header.specButton:SetText(T("Especialização", "Spec"))
end

function ns.OnLanguageChanged()
	if window then Relabel() end
	ns.OnDataChanged()
end

local drawing, again = false, false
local Refresh
function Refresh()
	if not window or not window:IsShown() then return end
	if drawing then again = true return end
	ns.ScanCharacter()
	local p = ns.Player()
	if not p.spec then return end
	UpdateHeader(p)
	for key, b in pairs(tabButtons) do
		if key == tab then b:LockHighlight() else b:UnlockHighlight() end
	end
	drawing = true
	ns.debug.redraws = ns.debug.redraws + 1
	used, y = 0, 4
	CS.HideAll()
	local ok, err = pcall(function()
		if tab == "gear" then GearTab(p)
		elseif tab == "upgrades" then UpgradesTab(p)
		elseif tab == "enchants" then EnchantTab(p)
		elseif tab == "score" then y = CS.Draw(content)
		else ConsTab(p) end
	end)
	drawing = false
	if not ok then
		CS.HideAll()
		geterrorhandler()(err)
		-- the game hides errors by default: say it here, or the tab only looks empty
		pcall(Item, { icon = ICON_QUESTION, color = COLOR.warn,
			title = T("Não consegui montar esta aba", "This tab couldn't be drawn"),
			text = T("Feche e abra a janela. Se continuar, este é o erro:", "Close and open the window. If it goes on, this is the error:"), sub = tostring(err) })
	end
	for i = used + 1, #rows do rows[i]:Hide() end
	local height = math.max(1, y + 8)
	content:SetHeight(height)
	-- a shorter list than before stays in view. By the height just set: the game's own scroll range is still the old
	-- list's until the next frame, and the tab came up empty (seen in game)
	local bottom = math.max(0, height - (scroll:GetHeight() or 0))
	if scroll:GetVerticalScroll() > bottom then scroll:SetVerticalScroll(bottom) end
	if again then
		again = false
		C_Timer.After(0, Refresh)
	end
end
ns.Refresh = Refresh

-- opens a tab at its top; the score is read again when its tab opens
local function OpenTab(key)
	if key ~= tab then scroll:SetVerticalScroll(0) end
	tab = key
	if key == "score" then CS.Scan(true) end
	Refresh()
end

function CS.IsShown() return window ~= nil and window:IsShown() and tab == "score" end
function CS.OnChanged() if CS.IsShown() then Refresh() end end

local function Create()
	window = CreateFrame("Frame", "WellGearedFrame", UIParent, "ButtonFrameTemplate")
	window:SetSize(WIDTH, HEIGHT)
	window:SetPoint("CENTER")
	window:SetFrameStrata("HIGH")
	window:SetToplevel(true)
	window:SetClampedToScreen(true)
	window:SetMovable(true)
	window:EnableMouse(true)
	window:RegisterForDrag("LeftButton")
	window:SetScript("OnDragStart", window.StartMoving)
	window:SetScript("OnDragStop", window.StopMovingOrSizing)
	-- the round portrait at the top left: the header starts to its right
	if window.SetPortraitToAsset and pcall(window.SetPortraitToAsset, window, MEDIA .. "Portrait") then window.hasPortrait = true
	elseif ButtonFrameTemplate_HidePortrait then pcall(ButtonFrameTemplate_HidePortrait, window) end
	if ButtonFrameTemplate_HideButtonBar then pcall(ButtonFrameTemplate_HideButtonBar, window) end
	if window.SetTitle then window:SetTitle(ns.VERSION and ("Well Geared " .. ns.VERSION) or "Well Geared") end
	tinsert(UISpecialFrames, "WellGearedFrame")
	-- the X hides the window itself (the template's goes through HideUIPanel, which combat can block)
	local close = window.CloseButton or _G["WellGearedFrameCloseButton"]
	if close then close:SetScript("OnClick", function() window:Hide() end) end

	BuildHeader()

	local last
	for _, key in ipairs(TABS) do
		local b = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
		b:SetSize(138, 24)
		if last then b:SetPoint("LEFT", last, "RIGHT", 6, 0) else b:SetPoint("TOPLEFT", window, "TOPLEFT", 14, -116) end
		b:SetScript("OnClick", function() scroll:SetVerticalScroll(0) OpenTab(key) end)
		tabButtons[key] = b
		last = b
	end

	local inset = window.Inset or window
	inset:ClearAllPoints()
	inset:SetPoint("TOPLEFT", window, "TOPLEFT", 8, -146)
	inset:SetPoint("BOTTOMRIGHT", window, "BOTTOMRIGHT", -8, 10)

	scroll = CreateFrame("ScrollFrame", nil, inset)
	scroll:SetPoint("TOPLEFT", inset, "TOPLEFT", 8, -6)
	scroll:SetPoint("BOTTOMRIGHT", inset, "BOTTOMRIGHT", -8, 6)
	scroll:EnableMouseWheel(true)
	scroll:SetScript("OnMouseWheel", function(self, delta)
		self:SetVerticalScroll(math.min(self:GetVerticalScrollRange(), math.max(0, self:GetVerticalScroll() - delta * 50)))
	end)
	content = CreateFrame("Frame", nil, scroll)
	content:SetSize(WIDTH - 40, 1)
	scroll:SetScrollChild(content)
	scroll:SetScript("OnSizeChanged", function(_, w)
		if w and w > 100 and math.abs(w - content:GetWidth()) > 0.5 then
			content:SetWidth(w)
			C_Timer.After(0, Refresh)
		end
	end)
	Relabel()
end

function ns.Show(which)
	if not window then Create() end
	window:Show()
	OpenTab(which or tab)
end

function ns.Toggle(which)
	if window and window:IsShown() and (not which or which == tab) then window:Hide() else ns.Show(which) end
end

-- (an item's stats don't change: the stats already read stay; /wellgeared stats reads one again)
function ns.OnDataChanged()
	if window and window:IsShown() then Refresh() end
end

local function MinimapTooltip(owner)
	GameTooltip:SetOwner(owner, "ANCHOR_LEFT")
	GameTooltip:AddLine("Well Geared")
	GameTooltip:AddLine(ns.Describe(), 1, 1, 1)
	GameTooltip:AddLine(T("Clique: início · Botão direito: equipamentos", "Click: home · Right-click: gear"), 0.5, 0.5, 0.5)
	GameTooltip:Show()
end

-- the minimap's addon menu (AddonCompartment), registered here so it shows the logo without the corner mark
function WellGeared_OnCompartmentClick(_, mouseButton)
	ns.Toggle(mouseButton == "RightButton" and "upgrades" or nil)
end
function WellGeared_OnCompartmentEnter(_, button)
	MinimapTooltip(button)
end
function WellGeared_OnCompartmentLeave()
	GameTooltip:Hide()
end
if AddonCompartmentFrame and AddonCompartmentFrame.RegisterAddon then
	AddonCompartmentFrame:RegisterAddon({
		text = "Well Geared",
		icon = MEDIA .. "Compartment",
		notCheckable = true,
		registerForAnyClick = true,
		func = function(_, input) WellGeared_OnCompartmentClick(nil, type(input) == "table" and input.buttonName or input) end,
		funcOnEnter = function(button) WellGeared_OnCompartmentEnter(nil, button) end,
		funcOnLeave = function() WellGeared_OnCompartmentLeave() end,
	})
end

----------------------------------------------------------------------------------------------------
-- minimap button (as in GoldGuide): click opens, right-click opens Equipamentos, drag moves it around the map

local minimapButton
local RING_X, RING_Y, ICON_SIZE = 17.8, -16.7, 22

local function SetAngle(angle)
	ns.DB().settings.minimapAngle = angle
	local rad = math.rad(angle)
	local radius = (Minimap:GetWidth() / 2) + 5
	minimapButton:ClearAllPoints()
	minimapButton:SetPoint("CENTER", Minimap, "CENTER", math.cos(rad) * radius, math.sin(rad) * radius)
end

local function BuildMinimap()
	if not Minimap or minimapButton then return end
	minimapButton = CreateFrame("Button", "WellGearedMinimapButton", Minimap)
	local b = minimapButton
	b:SetSize(31, 31)
	b:SetFrameStrata("MEDIUM")
	b:SetFrameLevel(8)
	b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
	b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	b:RegisterForDrag("LeftButton")
	local background = b:CreateTexture(nil, "BACKGROUND")
	background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
	background:SetSize(ICON_SIZE + 2, ICON_SIZE + 2)
	background:SetPoint("CENTER", b, "TOPLEFT", RING_X, RING_Y)
	local icon = b:CreateTexture(nil, "ARTWORK")
	icon:SetTexture(MEDIA .. "Minimap")
	icon:SetSize(ICON_SIZE, ICON_SIZE)
	icon:SetPoint("CENTER", b, "TOPLEFT", RING_X, RING_Y)
	if icon.SetMask then pcall(icon.SetMask, icon, "Interface\\CharacterFrame\\TempPortraitAlphaMask") end
	local border = b:CreateTexture(nil, "OVERLAY")
	border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
	border:SetSize(53, 53)
	border:SetPoint("TOPLEFT")
	b:SetScript("OnClick", function(_, mouse) ns.Toggle(mouse == "RightButton" and "upgrades" or nil) end)
	b:SetScript("OnDragStart", function(self)
		GameTooltip:Hide()
		self:SetScript("OnUpdate", function()
			local mx, my = Minimap:GetCenter()
			local scale = Minimap:GetEffectiveScale()
			local cx, cy = GetCursorPosition()
			local dx, dy = cx / scale - mx, cy / scale - my
			local angle = math.deg(math.atan2 and math.atan2(dy, dx) or math.atan(dy, dx))
			SetAngle(angle)
		end)
	end)
	b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
	b:SetScript("OnEnter", MinimapTooltip)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	SetAngle(ns.DB().settings.minimapAngle or 220)
end

function ns.SetMinimapShown(shown)
	ns.DB().settings.minimapHidden = not shown
	if shown then BuildMinimap() end
	if minimapButton then minimapButton:SetShown(shown) end
	if ns.OnOptionsChanged then ns.OnOptionsChanged() end
end

ns.OnReady(function()
	if not ns.DB().settings.minimapHidden then BuildMinimap() end
end)

----------------------------------------------------------------------------------------------------
-- checks for the data and the stats (in the game)

-- every id of the data: does the game know it? In an English client, is the name the addon's?
local function Verify()
	local items, spells, bad = {}, {}, {}
	for id, it in pairs(D.ITEMS) do items[id] = it end
	for id in pairs(D.CONS) do items[id] = items[id] or {} end
	for id, def in pairs(D.ENCH) do
		if def.item then items[id] = items[id] or { name = def.en } else spells[id] = def.en end
	end
	local n = 0
	for id in pairs(items) do
		n = n + 1
		if not ns.Instant(id) then bad[#bad + 1] = id .. " (" .. (items[id].name or "?") .. ")" else ns.Request(id) end
	end
	local badSpells = {}
	for id, en in pairs(spells) do
		local name = C_Spell and C_Spell.GetSpellName and ns.Plain(ns.Try(C_Spell.GetSpellName, id))
		if not name then badSpells[#badSpells + 1] = id .. " (" .. en .. ")" end
	end
	print(string.format(T("Well Geared: %d itens conferidos, %d que o jogo não conhece.", "Well Geared: %d items checked, %d the game doesn't know."), n, #bad))
	if #bad > 0 then print("  " .. table.concat(bad, ", ")) end
	print(string.format(T("Well Geared: %d feitiços de encantamento, %d que o jogo não conhece.", "Well Geared: %d enchanting spells, %d the game doesn't know."), (function() local c = 0 for _ in pairs(spells) do c = c + 1 end return c end)(), #badSpells))
	if #badSpells > 0 then print("  " .. table.concat(badSpells, ", ")) end
	local locale = GetLocale and GetLocale() or ""
	if not locale:find("^en") then
		print(T("Well Geared: nomes só são comparados num cliente em inglês.", "Well Geared: names are only compared in an English client."))
		return
	end
	C_Timer.After(4, function()
		local diff, waiting = {}, 0
		for id, it in pairs(D.ITEMS) do
			if it.name and not it.nameGuess and ns.Instant(id) then
				local name = ns.Info(id)
				if not name then waiting = waiting + 1
				elseif name ~= it.name then diff[#diff + 1] = string.format("%d: %s / %s", id, it.name, name) end
			end
		end
		print(string.format("Well Geared: %d names differ from the addon's data (addon / game), %d still loading.", #diff, waiting))
		for i = 1, math.min(40, #diff) do print("  " .. diff[i]) end
	end)
end

-- what the addon reads from an item: the game's stat table, the tooltip lines, and the result
local function StatsOf(link)
	local raw = ns.Try((C_Item and C_Item.GetItemStats) or GetItemStats, link)
	local parts = {}
	for k, v in pairs(type(raw) == "table" and raw or {}) do parts[#parts + 1] = tostring(k) .. "=" .. tostring(v) end
	table.sort(parts)
	print("Well Geared " .. link)
	print(T("  tabela do jogo: ", "  game's table: ") .. (#parts > 0 and table.concat(parts, ", ") or "-"))
	local tip = ns.TooltipStats(link)
	parts = {}
	for k, v in pairs(tip) do parts[#parts + 1] = k .. "=" .. v end
	print(T("  linhas do item: ", "  item lines: ") .. (#parts > 0 and table.concat(parts, ", ") or "-"))
	ns.ForgetStats()
	local s = ns.ItemStats(link) or {}
	parts = {}
	for k, v in pairs(s) do parts[#parts + 1] = k .. "=" .. v end
	table.sort(parts)
	print(T("  usado: ", "  used: ") .. (#parts > 0 and table.concat(parts, ", ") or "-"))
end

-- the worn sets: pieces, and each bonus with what the addon counts of it
local function StatsOfSets()
	local p = ns.Player()
	local list = {}
	for set, n in pairs(ns.WornSets(ns.Equipped())) do list[#list + 1] = { set = set, n = n } end
	table.sort(list, function(a, b) return a.n > b.n or (a.n == b.n and a.set < b.set) end)
	for _, s in ipairs(list) do
		print("Well Geared: " .. string.format(T("%s (%d), %d peças", "%s (%d), %d pieces"), ns.SetLabel(s.set), s.set, s.n))
		for _, b in ipairs(ns.SetBonuses(s.set)) do
			print(string.format("  (%d) %s: %s", b.need, s.n >= b.need and T("ativo", "active") or T("inativo", "not active"), ns.BonusText(p, b))
				.. (ns.BonusCounts(p, b) and "" or T(" (fora da conta)", " (not counted)")))
		end
	end
end

-- why an item is or isn't on the Equipamentos tab: its lists, whether it can be worn, and the comparison
local function Why(id)
	local p = ns.Player()
	local item = D.ITEMS[id]
	local name = ns.Info(id) or (item and item.name) or ("item:" .. id)
	print("Well Geared: " .. name .. " (" .. id .. ")")
	if not item then
		print(T("  fora das listas do addon.", "  not on the addon's lists."))
	else
		local lists = {}
		for _, s in ipairs(D.SPECS[p.class] or {}) do
			for set, ids in pairs(D.BIS[s.key] or {}) do
				for _, x in ipairs(ids) do if x == id then lists[#lists + 1] = s.key .. "/" .. set end end
			end
		end
		print(T("  listas: ", "  lists: ") .. (#lists > 0 and table.concat(lists, ", ") or "-") .. T("  origem: ", "  origin: ") .. item.src.kind)
		if p.outside and item.src.kind == "raid" then print(T("  cai em raide, e a caixa Itens de raide está desmarcada: fica de fora.", "  drops in a raid, and the Raid gear box is off: left out.")) end
	end
	local can, why = ns.CanWear(p, id, true, ns.LevelsAbove())
	print(T("  pode usar: ", "  can wear: ") .. (can and T("sim", "yes") or (T("não (", "no (") .. tostring(why) .. ")")))
	local name, _, _, minLevel, itemLevel = ns.Info(id)
	if not name then
		ns.Request(id)
		print(T("  dados do item ainda carregando; tente de novo.", "  item data still loading; try again."))
		return
	end
	print(string.format(T("  nível exigido pelo jogo: %s; nível do item: %s; o addon usa: %d", "  game's required level: %s; item level: %s; the addon uses: %d"),
		tostring(minLevel), tostring(itemLevel), ns.ReqLevel(id)))
	if ns.ReqLevel(id) > p.level + ns.LevelsAbove() or ns.TooLow(p, ns.ReqLevel(id)) then
		print(T("  fora dos níveis escolhidos nas opções.", "  outside the levels chosen in the options."))
	end
	local eq, base, value = ns.Base(p)
	for _, e in pairs(eq) do
		if e.id == id then print(T("  já equipado.", "  already worn.")) return end
	end
	local best, wait, why = ns.Compare(p, eq, base, value, id)
	if wait then print(T("  atributos ainda carregando; tente de novo.", "  stats still loading; try again.")) return end
	if why == "role" then
		print(string.format(T("  item de conjurador (Intelecto, Espírito, dano mágico ou cura), e %s não usa nenhum desses: fica de fora.",
			"  a caster's item (Intellect, Spirit, spell damage or healing), and %s uses none of these: left out."), p.spec.name))
		return
	end
	if why == "twohand" then
		print(string.format(p.spec.shield and T("  arma de duas mãos, e %s luta com escudo: fica de fora.", "  a two-hander, and %s fights with a shield: left out.")
			or T("  arma de duas mãos, e %s luta com duas armas: fica de fora.", "  a two-hander, and %s fights with two weapons: left out."), p.spec.name))
		return
	end
	if why == "armor" then
		print(string.format(T("  tecido ou couro: para %s só malha, ou placas a partir do nível 40.", "  cloth or leather: for %s only mail, or plate from level 40."), p.spec.name))
		return
	end
	if not best then print(T("  sem espaço para comparar.", "  no slot to compare with.")) return end
	local worn = eq[best.slot]
	local against = worn and worn.link or T("espaço vazio", "empty slot")
	-- a two-hander replaces the off hand too
	if best.twoHand and eq[17] then against = against .. " + " .. eq[17].link end
	print(string.format(T("  contra %s: %+.1f%% (%s)", "  against %s: %+.1f%% (%s)"),
		against, best.pct, ns.DiffText(best.diff, p.spec) ~= "" and ns.DiffText(best.diff, p.spec) or "-"))
	for _, line in ipairs(SetLines(p, best)) do print("  " .. line) end
	local ah = ns.AuctionWhy and ns.AuctionWhy(id)
	if ah then print(ah) end
end

----------------------------------------------------------------------------------------------------
-- slash

SLASH_WELLGEARED1 = "/wellgeared"
SLASH_WELLGEARED2 = "/gearguide" -- the name before 1.3.0

local COMMAND = {
	-- (the tabs' keys are the names before 1.4.0: gear = Início, upgrades = Equipamentos)
	[""] = "gear", inicio = "gear", ["início"] = "gear", home = "gear",
	equipamentos = "upgrades", equipamento = "upgrades", gear = "upgrades", melhorias = "upgrades", upgrades = "upgrades",
	encantamentos = "enchants", enchants = "enchants",
	score = "score", pontos = "score", points = "score",
	consumiveis = "cons", ["consumíveis"] = "cons", consumables = "cons",
	spec = "spec", especializacao = "spec", ["especialização"] = "spec",
	stats = "stats", atributos = "stats",
	verificar = "verify", verify = "verify",
	idioma = "language", language = "language", lang = "language",
	minimap = "minimap", minimapa = "minimap",
	porque = "why", ["porquê"] = "why", why = "why",
	diag = "diag",
	opcoes = "options", ["opções"] = "options", options = "options", config = "options",
}

SlashCmdList.WELLGEARED = function(msg)
	msg = (msg or ""):gsub("^%s+", ""):gsub("%s+$", "")
	local word, rest = msg:match("^(%S*)%s*(.-)$")
	local cmd = COMMAND[(word or ""):lower()]
	local arg = (rest or ""):lower()
	if cmd == "gear" then
		ns.Toggle("gear")
	elseif cmd == "upgrades" or cmd == "enchants" or cmd == "cons" then
		ns.Show(cmd)
	elseif cmd == "score" then
		if not CS.Command(rest) then ns.Show("score") end
	elseif cmd == "spec" then
		local _, class = UnitClass("player")
		if arg == "auto" or arg == "automatico" or arg == "automático" then
			ns.SetSpec(nil)
		elseif arg ~= "" then
			local found
			for _, s in ipairs(D.SPECS[class] or {}) do
				if s.key == arg or s.name:lower() == arg then found = s.key end
			end
			if found then ns.SetSpec(found) else
				local keys = {}
				for _, s in ipairs(D.SPECS[class] or {}) do keys[#keys + 1] = s.key end
				print(T("Well Geared: especializações: ", "Well Geared: specs: ") .. table.concat(keys, ", ") .. ", auto")
			end
		end
		print("Well Geared: " .. ns.Describe())
	elseif cmd == "stats" then
		local link = rest:match("(item:[%d:%-]+)")
		if link then
			StatsOf(link)
		else
			-- no link: every worn item
			for _, slot in ipairs(ns.SLOTS) do
				local e = ns.Equipped()[slot]
				if e then StatsOf(e.link) end
			end
			StatsOfSets()
		end
	elseif cmd == "verify" then
		Verify()
	elseif cmd == "why" then
		local id = tonumber(rest:match("item:(%d+)") or rest:match("(%d+)"))
		if id then Why(id) else
			print(T("Well Geared: /wellgeared porque <número ou link do item>", "Well Geared: /wellgeared why <item number or link>"))
		end
	elseif cmd == "diag" then
		-- what keeps the window busy: redraws since login, items that arrived (and the ones that didn't redraw),
		-- and the auction house search
		local d = ns.debug
		print(string.format("Well Geared diag: %d redraws, %d items arrived (%d without redraw), auction: %d searches, %d candidates, %d waiting, %d in the list",
			d.redraws, d.arrived, d.arrivedSkipped, d.ahBuilds or 0, d.ahCandidates or 0, d.ahWaiting or 0, d.ahResults or 0))
	elseif cmd == "options" then
		if not ns.OpenOptions() then
			print(T("Well Geared: este cliente não tem painel de opções para addons; use /wellgeared minimap e /wellgeared idioma.",
				"Well Geared: this client has no options panel for addons; use /wellgeared minimap and /wellgeared language."))
		end
	elseif cmd == "minimap" then
		local hidden = ns.DB().settings.minimapHidden == true
		ns.SetMinimapShown(hidden)
		print(hidden and T("Well Geared: botão do minimapa ligado.", "Well Geared: minimap button on.")
			or T("Well Geared: botão do minimapa desligado (/wellgeared minimap liga de novo).", "Well Geared: minimap button off (/wellgeared minimap turns it back on)."))
	elseif cmd == "language" then
		if arg == "pt" or arg == "en" then ns.SetLanguage(arg)
		elseif arg == "auto" or arg == "automatico" or arg == "automático" then ns.SetLanguage(nil) end
		print(string.format(T("Well Geared: idioma %s. /wellgeared idioma pt, en ou auto (o do jogo).", "Well Geared: language %s. /wellgeared language pt, en or auto (the game's)."),
			ns.lang == "en" and "English" or "português (Brasil)"))
	else
		print(T("Well Geared: /wellgeared (início) | encantamentos | equipamentos | consumiveis | score | spec [nome|auto] | stats [link] | porque <item> | verificar | minimap | idioma [pt|en|auto] | opcoes",
			"Well Geared: /wellgeared (home) | enchants | gear | consumables | score | spec [name|auto] | stats [link] | why <item> | verify | minimap | language [pt|en|auto] | options"))
	end
end
