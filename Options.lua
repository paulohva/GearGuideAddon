-- Well Geared options: Options > AddOns > Well Geared, or under Zul's Toolkit when it's installed
-- (levels of the suggested items, minimap button, PvP items in the upgrades, language). The panel is built once, in the language of
-- that moment: a new language shows in it after a /reload (the window changes at once).
-- No search tags or key binding rows: built from addon code they taint the Options search.

local _, ns = ...
local T = ns.T

local category

local function VarType(kind)
	local t = Settings.VarType
	if t then
		if kind == "boolean" then return t.Boolean end
		if kind == "string" then return t.String end
		return t.Number
	end
	return kind
end

local function Checkbox(key, name, tooltip, default, get, set)
	local setting = Settings.RegisterProxySetting(category, "WellGeared_" .. key, VarType("boolean"), name, default, get, set)
	Settings.CreateCheckbox(category, setting, tooltip)
end

-- the language: the game's (auto), Portuguese or English. Named in both languages, so it's found in either.
local function LanguageDropdown()
	local create = Settings.CreateDropdown or Settings.CreateDropDown
	if not (create and Settings.CreateControlTextContainer) then return end
	local setting = Settings.RegisterProxySetting(category, "WellGeared_lang", VarType("string"), "Idioma / Language", "auto",
		function() return ns.DB().settings.lang or "auto" end,
		function(value) ns.SetLanguage(value ~= "auto" and value or nil) end)
	local function Options()
		local container = Settings.CreateControlTextContainer()
		container:Add("auto", T("O do jogo", "The game's"))
		container:Add("pt", "Português (Brasil)")
		container:Add("en", "English")
		return container:GetData()
	end
	create(category, setting, Options,
		T("O idioma do Well Geared. A janela muda na hora; este painel, depois de um /reload. Também: /wellgeared idioma pt, en ou auto.",
			"Well Geared's language. The window changes at once; this panel, after a /reload. Also: /wellgeared language pt, en or auto."))
end

-- the levels of the suggested items while levelling
local function AboveSlider()
	if not (Settings.CreateSlider and Settings.CreateSliderOptions) then return end
	local setting = Settings.RegisterProxySetting(category, "WellGeared_above", VarType("number"),
		T("Itens até quantos níveis acima", "Items up to how many levels above"), ns.ABOVE_DEFAULT,
		ns.LevelsAbove, function(value) ns.SetLevels(value, nil) end)
	local options = Settings.CreateSliderOptions(0, 10, 1)
	if MinimalSliderWithSteppersMixin and MinimalSliderWithSteppersMixin.Label then
		options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, function(v) return string.format("%d", v) end)
	end
	Settings.CreateSlider(category, setting, options,
		T("Subindo de nível, até quantos níveis acima do seu a aba Equipamentos sugere itens. Com 0, só o que você já pode usar. O leilão mostra sempre só o que você já pode usar.",
			"While levelling, how many levels above yours the Gear tab suggests items for. With 0, only what you can already use. The auction house part always shows only what you can already use."))
end

local function BelowDropdown()
	local create = Settings.CreateDropdown or Settings.CreateDropDown
	if not (create and Settings.CreateControlTextContainer) then return end
	local setting = Settings.RegisterProxySetting(category, "WellGeared_below", VarType("number"),
		T("Itens até quantos níveis abaixo", "Items down to how many levels below"), 0,
		ns.LevelsBelow, function(value) ns.SetLevels(nil, value) end)
	local function Options()
		local container = Settings.CreateControlTextContainer()
		container:Add(0, T("Sem limite", "No limit"))
		for _, n in ipairs({ 5, 10, 15, 20 }) do container:Add(n, string.format(T("%d níveis", "%d levels"), n)) end
		return container:GetData()
	end
	create(category, setting, Options,
		T("Subindo de nível, esconde da aba Equipamentos (e do leilão) os itens de nível muito abaixo do seu, mesmo os que ganham do equipado. No nível 60 não muda nada.",
			"While levelling, hides from the Gear tab (and its auction house part) the items far below your level, even the ones that beat what you wear. At level 60 it changes nothing."))
end

local function Build()
	if not (Settings and Settings.RegisterVerticalLayoutCategory and Settings.RegisterAddOnCategory) then return end
	local layout
	-- under Zul's Toolkit's options when it's installed (it loads first: OptionalDeps in the
	-- .toc), on its own page otherwise; the addon never needs the toolkit
	local parent, nested = ZulsToolkit_SettingsCategory, false
	if parent and Settings.RegisterVerticalLayoutSubcategory then
		local ok, sub, subLayout = pcall(Settings.RegisterVerticalLayoutSubcategory, parent, "Well Geared")
		if ok and sub then category, layout, nested = sub, subLayout, true end
	end
	if not nested then category, layout = Settings.RegisterVerticalLayoutCategory("Well Geared") end
	local s = ns.DB().settings

	-- each piece on its own, so one API difference doesn't take the whole panel down
	local function Try(fn, ...) pcall(fn, ...) end

	Try(Checkbox, "minimap", T("Botão no minimapa", "Minimap button"),
		T("Clique abre o Início, botão direito abre os Equipamentos. Também: /wellgeared minimap.",
			"Click opens Home, right-click opens Gear. Also: /wellgeared minimap."), true,
		function() return not s.minimapHidden end, function(value) ns.SetMinimapShown(value and true or false) end)
	Try(AboveSlider)
	Try(BelowDropdown)
	Try(Checkbox, "pvp", T("Itens de JxJ nas sugestões", "PvP items in the suggestions"),
		T("Itens de reputação de campos de batalha e de patentes de honra na aba Equipamentos. É a mesma caixa da janela.",
			"Battleground reputation and honor rank items in the Gear tab. It's the same box as in the window."), true,
		function() return ns.PvPOn() end, function(value) ns.SetPvP(value and true or false) end)
	Try(LanguageDropdown)

	if not nested then Settings.RegisterAddOnCategory(category) end
end

ns.OnReady(function() pcall(Build) end)

-- the slash commands and the window change the same values: keep the panel in step
function ns.OnOptionsChanged()
	if not (Settings and Settings.NotifyUpdate) then return end
	for _, key in ipairs({ "minimap", "above", "below", "pvp", "lang" }) do pcall(Settings.NotifyUpdate, "WellGeared_" .. key) end
end

-- opens the panel; false when this client has none for addons
function ns.OpenOptions()
	if not (category and Settings and Settings.OpenToCategory) then return false end
	if InCombatLockdown and InCombatLockdown() then
		print(T("Well Geared: as opções não abrem em combate.", "Well Geared: the options don't open in combat."))
		return true
	end
	local id = category.GetID and category:GetID() or category.ID
	return pcall(Settings.OpenToCategory, id) and true or false
end
