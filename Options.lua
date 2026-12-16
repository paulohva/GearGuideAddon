-- Well Geared options: Options > AddOns > Well Geared, or under Zul's Toolkit when it's installed
-- (minimap button, PvP items in the upgrades, language). The panel is built once, in the language of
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
		T("Clique abre o Equipamento, botão direito abre as Melhorias. Também: /wellgeared minimap.",
			"Click opens Gear, right-click opens Upgrades. Also: /wellgeared minimap."), true,
		function() return not s.minimapHidden end, function(value) ns.SetMinimapShown(value and true or false) end)
	Try(Checkbox, "pvp", T("Itens de JxJ nas melhorias", "PvP items in the upgrades"),
		T("Itens de reputação de campos de batalha e de patentes de honra na aba Melhorias. É a mesma caixa da janela.",
			"Battleground reputation and honor rank items in the Upgrades tab. It's the same box as in the window."), true,
		function() return ns.PvPOn() end, function(value) ns.SetPvP(value and true or false) end)
	Try(LanguageDropdown)

	if not nested then Settings.RegisterAddOnCategory(category) end
end

ns.OnReady(function() pcall(Build) end)

-- the slash commands and the window change the same values: keep the panel in step
function ns.OnOptionsChanged()
	if not (Settings and Settings.NotifyUpdate) then return end
	for _, key in ipairs({ "minimap", "pvp", "lang" }) do pcall(Settings.NotifyUpdate, "WellGeared_" .. key) end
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
