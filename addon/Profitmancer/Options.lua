-- Profitmancer: options window (right-click the minimap button, or /pfm options).
-- Every setting is saved in ProfitmancerDB; "off" flags default to nil so a new install has everything on.
local FR = GetLocale() == "frFR"
local T = FR and {
	title = "Profitmancer · Options",
	pages = { tip = "Infobulles", prof = "Métiers", price = "Prix", ah = "Hôtel des ventes", sale = "Alertes de vente", cd = "Cooldowns", misc = "Général" },
	desc = { tip = "Ce que Profitmancer ajoute quand tu survoles un objet.", prof = "Ce qui s'affiche dans la fenêtre de métier.", price = "Fraîcheur des prix et rappels.", ah = "Onglets, taille des fenêtres et historique.", sale = "Ce qui se passe quand un objet se vend.", cd = "Alertes et suivi des cooldowns de craft.", misc = "Minicarte, liens et données." },
	gShow = "Affichage", gList = "Liste des recettes", gButtons = "Boutons", gData = "Prix actuels", gRemind = "Rappels et messages", gWin = "Fenêtres", gHist = "Historique", gChat = "Dans le chat", gPop = "Notification à l'écran", gAlert = "Alerte", gMin = "Seuils de la notification",
	lRpMin = "Profit affiché à partir de", lAfter = "Prix considérés anciens après", lDur = "Durée d'affichage", lScale = "Taille des fenêtres", lKeep = "Garder les ventes", lChat = "Texte des ventes", lQty = "Quantité à partir de", lMoney = "Montant à partir de", lPos = "Position",
	chatV = { chat = "Chat général", tab = "Onglet Profitmancer", off = "Aucun" }, none = "aucune",
	tipOn = "Prix Profitmancer dans les infobulles", tipVendor = "Ligne PNJ (prix d'achat / de rachat)", tipAH = "Ligne HV (prix du marché, ventes par jour)", tipCraft = "Ligne Craft (coût et profit)", tipDetail = "Toujours le détail (sinon : maintenir Maj)",
	rp = "Profit à côté de chaque recette", chance = "% de chance de monter le métier", cdRow = "État des cooldowns dans la liste", export = "Bouton Export (liste Auctionator)", charBtn = "Bouton « Export recipes » (pour le site)",
	reload = "Recharger les prix", nag = "Me rappeler quand les prix sont anciens", never = "jamais", quiet = "Messages d'information dans le chat", setupWin = "Proposer l'installation des prix automatiques",
	priceNote = "Blizzard publie les prix une fois par heure ; le programme de mise à jour (Windows) les télécharge en moins de 15 min. Le jeu les lit au chargement : clic gauche sur le bouton de la minicarte (ou /reload) pour prendre les plus récents.",
	noPrices = "Pas encore de prix cloud", from = "%s · prix d'il y a %s",
	toast = "Notification quand un cooldown est prêt", sound = "Son de la notification", test = "Tester", move = "Déplacer", resetPos = "Position par défaut", badge = "Compteur sur le bouton minimap",
	saleToast = "Afficher une notification à l'écran", minNote = "Notification si la vente atteint l'un des deux seuils (ou si sa valeur est inconnue).", moneyNote = "Tape un montant (0,5|TInterface\\MoneyFrame\\UI-GoldIcon:12:12:2:0|t = 50|TInterface\\MoneyFrame\\UI-SilverIcon:12:12:2:0|t). Vide : pas de seuil.",
	secMm = "Bouton de la minicarte", mm = "Afficher le bouton (sinon : /pfm minimap)",
	secLinks = "Liens", lSite = "Site Profitmancer", lUpdater = "Installer les prix auto", lCF = "Page CurseForge", lGit = "GitHub (code et données)", copy = "Copier", copyHint = "Ctrl+C pour copier, puis colle l'adresse dans ton navigateur",
	all = "tous",
	salesTab = "Onglet Sales (historique des ventes)", shopTab = "Onglet Shop lists (listes de courses)", keepAll = "tout", days = "%d j",
	secChars = "Personnages (cooldowns)", noChars = "Aucun personnage avec des cooldowns pour l'instant.", del = "Suppr.", cds = "%d cooldown(s)", rsName = { PvP = "JcJ", PvE = "Normal", RP = "RP", RPPvP = "RP-JcJ", HC = "Hardcore" }, otherRs = "autre type de serveur", otherPrices = "Prix d'un autre type de serveur : relance l'installation du programme de mise à jour.", rsUnknown = "type de serveur inconnu (connecte-le une fois)",
	secData = "Données", guide = "Revoir le guide", session = "Nouvelle session HV", clearSales = "Effacer l'historique des ventes", forgetCd = "Oublier les cooldowns", sure = "Confirmer ?", done = "C'est fait.",
} or {
	title = "Profitmancer · Options",
	pages = { tip = "Tooltips", prof = "Professions", price = "Prices", ah = "Auction house", sale = "Sale alerts", cd = "Cooldowns", misc = "General" },
	desc = { tip = "What Profitmancer adds when you hover an item.", prof = "What shows in the profession window.", price = "How fresh prices are, and reminders.", ah = "Tabs, window size and history.", sale = "What happens when an item sells.", cd = "Craft cooldown alerts and tracking.", misc = "Minimap, links and data." },
	gShow = "Display", gList = "Recipe list", gButtons = "Buttons", gData = "Current prices", gRemind = "Reminders and messages", gWin = "Windows", gHist = "History", gChat = "In the chat", gPop = "On-screen notification", gAlert = "Alert", gMin = "Notification minimums",
	lRpMin = "Show profit from", lAfter = "Prices are old after", lDur = "Shown for", lScale = "Window size", lKeep = "Keep sales", lChat = "Sale text", lQty = "Quantity from", lMoney = "Amount from", lPos = "Position",
	chatV = { chat = "General chat", tab = "Profitmancer tab", off = "None" }, none = "none",
	tipOn = "Profitmancer prices in tooltips", tipVendor = "Vendor line (buy / sell price)", tipAH = "AH line (market price, sales per day)", tipCraft = "Craft line (cost and profit)", tipDetail = "Always show details (else: hold Shift)",
	rp = "Profit next to each recipe", chance = "% chance of a skill point", cdRow = "Cooldown status in the list", export = "Export button (Auctionator list)", charBtn = "\"Export recipes\" button (for the website)",
	reload = "Load the latest prices", nag = "Remind me when prices are old", never = "never", quiet = "Information messages in the chat", setupWin = "Offer to install automatic prices",
	priceNote = "Blizzard publishes prices once an hour; the price updater (Windows) downloads them within 15 min. The game reads them when it loads: left-click the minimap button (or /reload) to take the latest.",
	noPrices = "No cloud prices yet", from = "%s · prices from %s ago",
	toast = "Notification when a cooldown is ready", sound = "Notification sound", test = "Test", move = "Move", resetPos = "Default position", badge = "Counter on the minimap button",
	saleToast = "Show a notification on screen", minNote = "Notification when a sale reaches either minimum (or its value is unknown).", moneyNote = "Type an amount (0.5|TInterface\\MoneyFrame\\UI-GoldIcon:12:12:2:0|t = 50|TInterface\\MoneyFrame\\UI-SilverIcon:12:12:2:0|t). Empty: no minimum.",
	secMm = "Minimap button", mm = "Show the button (else: /pfm minimap)",
	secLinks = "Links", lSite = "Profitmancer website", lUpdater = "Install automatic prices", lCF = "CurseForge page", lGit = "GitHub (code and data)", copy = "Copy", copyHint = "Ctrl+C to copy, then paste the address in your web browser",
	all = "all",
	salesTab = "Sales tab (sales history)", shopTab = "Shop lists tab (shopping lists)", keepAll = "all", days = "%d d",
	secChars = "Characters (cooldowns)", noChars = "No character with cooldowns yet.", del = "Delete", cds = "%d cooldown(s)", rsName = { PvP = "PvP", PvE = "Normal", RP = "RP", RPPvP = "RP-PvP", HC = "Hardcore" }, otherRs = "other server type", otherPrices = "Prices from another server type: run the price updater install again.", rsUnknown = "server type unknown (log it in once)",
	secData = "Data", guide = "Open the guide again", session = "New AH session", clearSales = "Clear the sales history", forgetCd = "Forget the cooldowns", sure = "Sure?", done = "Done.",
}
-- texts of the "Recipes" page (recipes window and guidance arrow)
T.pages.rec = FR and "Recettes" or "Recipes"
T.desc.rec = FR and "La fenêtre des recettes et le guidage vers les PNJ." or "The recipes window and the guidance to NPCs."
T.gRecWin = FR and "Fenêtre" or "Window"
T.recTab = FR and "Onglet Recipes sous la fenêtre de métier" or "Recipes tab under the profession window"
T.recHide = FR and "Masquer les PNJ de la faction adverse" or "Hide the other faction's NPCs"
T.recSize = FR and "Taille de la fenêtre" or "Window size"
T.recOpen = FR and "Ouvrir les recettes" or "Open the recipes"
T.gNav = FR and "Guidage" or "Guidance"
T.navSize = FR and "Taille de la flèche" or "Arrow size"
T.navArrive = FR and "Distance d'arrivée" or "Arrival distance"
T.navLock = FR and "Verrouiller la flèche" or "Lock the arrow"
T.navPin = FR and "Pin sur la carte du monde" or "Pin on the world map"
T.navTT = FR and "Envoyer le point à TomTom" or "Send the point to TomTom"
T.navTTArrow = FR and "Utiliser la flèche de TomTom au lieu de celle de Profitmancer" or "Use TomTom's arrow instead of Profitmancer's"
T.noTT = FR and "TomTom non chargé" or "TomTom not loaded"
T.navReset = FR and "Replacer la flèche" or "Reset the arrow position"
T.navStop = FR and "Arrêter le guidage" or "Stop the guidance"
-- AH cut taken off craft profits ("Auction house" page)
T.gCut = FR and "Profit des crafts" or "Craft profit"
T.lCut = FR and "Taxe HV" or "AH cut"
T.cut5 = FR and "5 % (faction)" or "5% (faction)"
T.cut15 = FR and "15 % (neutre)" or "15% (neutral)"
local LINKS = {
	{ T.lSite, "https://doublevb.github.io/grimoire-ah/" },
	{ T.lUpdater, "https://doublevb.github.io/grimoire-ah/#updater" },
	{ T.lCF, "https://www.curseforge.com/wow/addons/profitmancer" },
	{ T.lGit, "https://github.com/DoubleVB/grimoire-ah" },
}
local function say(m) print("|cffb48cffProfitmancer|r: " .. m) end
local DB = function() ProfitmancerDB = ProfitmancerDB or {}; return ProfitmancerDB end

-- After a change that affects the profession window: redraw its rows
local function touchProf()
	DB().optStamp = (DB().optStamp or 0) + 1
	if ProfitmancerChar and ProfitmancerChar.refreshButtons then ProfitmancerChar.refreshButtons() end
end

local win, refreshers = nil, {}
local function refreshAll() for _, f in ipairs(refreshers) do pcall(f) end end

local GOLD = "|TInterface\\MoneyFrame\\UI-GoldIcon:12:12:2:0|t"
local SILVER = "|TInterface\\MoneyFrame\\UI-SilverIcon:12:12:2:0|t"
local COPPER = "|TInterface\\MoneyFrame\\UI-CopperIcon:12:12:2:0|t"
local function coins(c)
	if c == false then return T.all end
	if c >= 10000 then return (c / 10000) .. GOLD end
	if c >= 100 then return (c / 100) .. SILVER end
	return c .. COPPER
end
local TEMPLATE = BackdropTemplateMixin and "BackdropTemplate" or nil
local CARD_W = 466
local function box(f, r, g, b, a)
	if not f.SetBackdrop then return end
	f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
	f:SetBackdropColor(r, g, b, a); f:SetBackdropBorderColor(0.55, 0.44, 0.24, 0.8)
end

local function button(parent, text, wdt, onClick)
	local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate"); b:SetSize(wdt, 22); b:SetText(text)
	b:SetScript("OnClick", onClick); return b
end
local function label(parent, text, font)
	local fs = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
	fs:SetJustifyH("LEFT"); fs:SetText(text or ""); return fs
end
-- a button that asks once more before doing something that can't be undone
local function confirmButton(parent, text, wdt, action)
	local b
	b = button(parent, text, wdt, function()
		if b.armed then b.armed = nil; b:SetText(text); action(); say(T.done)
		else b.armed = true; b:SetText(T.sure); C_Timer.After(4, function() if b.armed then b.armed = nil; b:SetText(text) end end) end
	end)
	return b
end

-- ——— A page is a stack of cards; each card is a titled group of rows ———
local function newCard(pg, title)
	local c = CreateFrame("Frame", nil, pg, TEMPLATE)
	c:SetPoint("TOPLEFT", 0, pg.y); c:SetWidth(CARD_W)
	box(c, 0.07, 0.055, 0.04, 0.75)
	local fs = label(c, title, "GameFontNormal"); fs:SetPoint("TOPLEFT", 14, -10); fs:SetTextColor(0.78, 0.66, 1)
	local line = c:CreateTexture(nil, "ARTWORK"); line:SetHeight(1); line:SetPoint("TOPLEFT", 14, -27); line:SetPoint("TOPRIGHT", -14, -27); line:SetColorTexture(0.71, 0.55, 1, 0.3)
	c.y, c.pg = -34, pg
	return c
end
-- reserve h pixels in the card, returns the top of the row
local function row(c, h) local y = c.y; c.y = y - h; return y end
local function endCard(c) local h = 8 - c.y; c:SetHeight(h); c.pg.y = c.pg.y - h - 8 end

-- a check box: get() says if it is ticked, set(v) saves it; enabled() greys it out, indent shows it depends on the one above
local function check(c, text, get, set, enabled, indent)
	local y = row(c, 26)
	local b = CreateFrame("CheckButton", nil, c, "UICheckButtonTemplate")
	b:SetSize(24, 24); b:SetPoint("TOPLEFT", 10 + (indent or 0), y)
	local fs = label(c, text); fs:SetPoint("LEFT", b, "RIGHT", 4, 1)
	b:SetHitRectInsets(0, -math.min(390, (fs:GetStringWidth() or 0) + 4), 0, 0) -- the text is clickable too
	fs:SetWidth(CARD_W - 60 - (indent or 0))
	b:SetScript("OnClick", function(self) set(self:GetChecked() and true or false); refreshAll() end)
	table.insert(refreshers, function()
		local on = not enabled or enabled()
		b:SetChecked(get() and true or false); b:SetEnabled(on)
		if on then fs:SetTextColor(1, 1, 1) else fs:SetTextColor(0.5, 0.5, 0.5) end
	end)
end
-- a setting row: its name on the left, room for the control on the right
local function field(c, text, enabled)
	local y = row(c, 30)
	local fs = label(c, text); fs:SetPoint("TOPLEFT", 14, y - 5)
	if enabled then
		table.insert(refreshers, function()
			if enabled() then fs:SetTextColor(1, 1, 1) else fs:SetTextColor(0.5, 0.5, 0.5) end
		end)
	end
	return y
end
-- a button that goes through the values on each click (right click: backwards)
local function cycle(c, text, values, get, set, show, enabled)
	local y = field(c, text, enabled)
	local b = button(c, "", 180, nil)
	b:SetPoint("TOPRIGHT", -14, y)
	b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	b:SetScript("OnClick", function(_, mouse)
		local cur, i = get(), nil
		for j, v in ipairs(values) do if v == cur then i = j end end
		local step = mouse == "RightButton" and -1 or 1
		set(values[i and ((i - 1 + step) % #values + 1) or 1]); refreshAll()
	end)
	table.insert(refreshers, function() b:SetText(show(get())); b:SetEnabled(not enabled or enabled()) end)
end
-- buttons side by side: { text, width, action, confirm = true to ask once more }
local function buttons(c, list)
	local y = row(c, 30)
	local x = 14
	for _, d in ipairs(list) do
		local b = d.confirm and confirmButton(c, d[1], d[2], d[3]) or button(c, d[1], d[2], d[3])
		b:SetPoint("TOPLEFT", x, y); x = x + d[2] + 8
	end
end
local function note(c, text, h, font)
	local y = row(c, h)
	local fs = label(c, text, font or "GameFontDisableSmall"); fs:SetPoint("TOPLEFT", 14, y - 2); fs:SetWidth(CARD_W - 28)
	return fs
end

-- a slider row: saved in steps of "step"; show(v) writes the value next to it
local function slider(c, text, lo, hi, step, get, set, show)
	local y = field(c, text)
	local val = label(c, "", "GameFontHighlightSmall"); val:SetPoint("TOPRIGHT", -14, y - 5); val:SetWidth(46); val:SetJustifyH("RIGHT")
	local s = CreateFrame("Slider", nil, c, TEMPLATE)
	s:SetOrientation("HORIZONTAL"); s:SetSize(180, 17); s:SetPoint("TOPRIGHT", -66, y - 2); s:EnableMouse(true)
	if s.SetBackdrop then
		s:SetBackdrop({ bgFile = "Interface\\Buttons\\UI-SliderBar-Background", edgeFile = "Interface\\Buttons\\UI-SliderBar-Border", tile = true, tileSize = 8, edgeSize = 8, insets = { left = 3, right = 3, top = 6, bottom = 6 } })
	end
	s:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
	s:SetMinMaxValues(lo, hi); s:SetValueStep(step)
	if s.SetObeyStepOnDrag then s:SetObeyStepOnDrag(true) end
	local busy
	s:SetScript("OnValueChanged", function(_, v)
		if busy then return end
		v = math.floor(v / step + 0.5)
		v = step < 1 and v / math.floor(1 / step + 0.5) or v * step -- 11 / 10, not 11 * 0.1
		v = math.max(lo, math.min(hi, v))
		val:SetText(show(v))
		if v ~= get() then set(v) end
	end)
	table.insert(refreshers, function()
		local v = get()
		busy = true; s:SetValue(math.max(lo, math.min(hi, v))); busy = nil
		val:SetText(show(v))
	end)
end
local function percent(v) return math.floor(v * 100 + 0.5) .. " %" end
-- the recipes window and the guidance arrow live in their own files: tell them after a change
local function applyRec() local R = ProfitmancerRecipes; if R and R.applyOptions then pcall(R.applyOptions) end end
local function applyNav() local N = ProfitmancerNav; if N and N.applyOptions then pcall(N.applyOptions) end end

-- ——— The pages ———
local PAGES = {}
local function page(key, icon, fill) PAGES[#PAGES + 1] = { key = key, icon = "Interface\\Icons\\" .. icon, fill = fill } end

page("tip", "INV_Misc_Book_09", function(pg)
	local c = newCard(pg, T.gShow)
	local on = function() return not DB().off end
	check(c, T.tipOn, on, function(v) DB().off = not v or nil end)
	check(c, T.tipVendor, function() return not DB().noVendor end, function(v) DB().noVendor = not v or nil end, on, 20)
	check(c, T.tipAH, function() return not DB().noAH end, function(v) DB().noAH = not v or nil end, on, 20)
	check(c, T.tipCraft, function() return not DB().noCraft end, function(v) DB().noCraft = not v or nil end, on, 20)
	check(c, T.tipDetail, function() return DB().detail end, function(v) DB().detail = v or nil end, on, 20)
	endCard(c)
end)

page("prof", "Trade_Alchemy", function(pg)
	local c = newCard(pg, T.gList)
	check(c, T.rp, function() return not DB().rpOff end, function(v) DB().rpOff = not v or nil; touchProf() end)
	cycle(c, T.lRpMin, { false, 0, 1000, 10000, 50000 }, function() return DB().rpMin or false end, function(v) DB().rpMin = v or nil; touchProf() end,
		coins, function() return not DB().rpOff end)
	check(c, T.chance, function() return not DB().chanceOff end, function(v) DB().chanceOff = not v or nil; touchProf() end)
	check(c, T.cdRow, function() return not DB().cdRowOff end, function(v) DB().cdRowOff = not v or nil; touchProf() end)
	endCard(c)
	c = newCard(pg, T.gButtons)
	check(c, T.export, function() return not DB().exportOff end, function(v) DB().exportOff = not v or nil; touchProf() end)
	check(c, T.charBtn, function() return not DB().charBtnOff end, function(v) DB().charBtnOff = not v or nil; touchProf() end)
	endCard(c)
end)

page("rec", "INV_Scroll_03", function(pg)
	local c = newCard(pg, T.gRecWin)
	check(c, T.recTab, function() return not DB().recTabOff end, function(v) DB().recTabOff = not v or nil; touchProf(); applyRec() end)
	check(c, T.recHide, function() return DB().recHideOther end, function(v) DB().recHideOther = v or nil; applyRec() end)
	slider(c, T.recSize, 0.7, 1.3, 0.05, function() return DB().recScale or 1 end, function(v) DB().recScale = (v ~= 1) and v or nil; applyRec() end, percent)
	buttons(c, { { T.recOpen, 200, function() if ProfitmancerRecipes and ProfitmancerRecipes.open then win:Hide(); ProfitmancerRecipes.open() end end } })
	endCard(c)
	c = newCard(pg, T.gNav)
	slider(c, T.navSize, 0.6, 1.8, 0.1, function() return DB().navScale or 1 end, function(v) DB().navScale = (v ~= 1) and v or nil; applyNav() end, percent)
	slider(c, T.navArrive, 3, 50, 1, function() return DB().navArrive or 10 end, function(v) DB().navArrive = (v ~= 10) and v or nil; applyNav() end,
		function(v) return v .. (FR and " m" or " yd") end)
	check(c, T.navLock, function() return DB().navLock end, function(v) DB().navLock = v or nil; applyNav() end)
	check(c, T.navPin, function() return not DB().navPinOff end, function(v) DB().navPinOff = not v or nil; applyNav() end)
	local hasTT = function() return type(TomTom) == "table" end
	check(c, T.navTT, function() return not DB().navTomTomOff end, function(v) DB().navTomTomOff = not v or nil; applyNav() end, hasTT)
	local missing = label(c, T.noTT, "GameFontDisableSmall"); missing:SetPoint("TOPRIGHT", -14, c.y + 20)
	table.insert(refreshers, function() missing:SetShown(not hasTT()) end)
	check(c, T.navTTArrow, function() return DB().navTomTomArrow end, function(v) DB().navTomTomArrow = v or nil; applyNav() end,
		function() return hasTT() and not DB().navTomTomOff end, 20)
	buttons(c, {
		{ T.navReset, 200, function() if ProfitmancerNav and ProfitmancerNav.resetPosition then ProfitmancerNav.resetPosition() end end },
		{ T.navStop, 200, function() if ProfitmancerNav and ProfitmancerNav.stop then ProfitmancerNav.stop() end end },
	})
	endCard(c)
end)

page("price", "INV_Misc_Coin_01", function(pg)
	local c = newCard(pg, T.gData)
	local st = note(c, "", 44, "GameFontHighlightSmall")
	table.insert(refreshers, function()
		local A, D = ProfitmancerAPI, ProfitmancerData
		local a = A and A.dataAge and A.dataAge()
		if D and a then
			local old = a > (DB().nagAfter or 9000)
			st:SetText(T.from:format((A.market and A.market()) or D.ah or "?", (old and "|cffff5a4a" or "|cff3ec46d") .. A.ageShort(a) .. "|r") .. ((A.otherMarket and A.otherMarket()) and ("\n|cffff5a4a" .. T.otherPrices .. "|r") or ""))
		else st:SetText("|cffff5a4a" .. T.noPrices .. "|r") end
	end)
	buttons(c, { { T.reload, 200, function() if ProfitmancerAPI and ProfitmancerAPI.reload then ProfitmancerAPI.reload() end end } })
	note(c, T.priceNote, 44)
	endCard(c)
	c = newCard(pg, T.gRemind)
	local nag = function() return not DB().noNag end
	check(c, T.nag, nag, function(v) DB().noNag = not v or nil end)
	cycle(c, T.lAfter, { 3600, 9000, 21600 }, function() return DB().nagAfter or 9000 end, function(v) DB().nagAfter = v end,
		function(v) return ((math.floor(v / 360) / 10 .. " h"):gsub("%.", FR and "," or ".")) end, nag)
	check(c, T.quiet, function() return not DB().quiet end, function(v) DB().quiet = not v or nil end)
	check(c, T.setupWin, function() return not DB().noSetup end, function(v) DB().noSetup = not v or nil end)
	endCard(c)
end)

local function replaceAH() if ProfitmancerAH and ProfitmancerAH.place then pcall(ProfitmancerAH.place) end end
page("ah", "INV_Hammer_15", function(pg)
	local c = newCard(pg, T.gWin)
	check(c, T.salesTab, function() return not DB().salesTabOff end, function(v) DB().salesTabOff = not v or nil; if not v and ProfitmancerSales then ProfitmancerSales.hide() end; replaceAH() end)
	check(c, T.shopTab, function() return not DB().shopTabOff end, function(v) DB().shopTabOff = not v or nil; if not v and ProfitmancerShopping and ProfitmancerShopping.hide then ProfitmancerShopping.hide() end; replaceAH() end)
	cycle(c, T.lScale, { 0.8, 0.9, 1, 1.1, 1.2 }, function() return DB().panelScale or 1 end, function(v) DB().panelScale = (v ~= 1) and v or nil end,
		function(v) return math.floor(v * 100 + 0.5) .. " %" end)
	endCard(c)
	c = newCard(pg, T.gHist)
	cycle(c, T.lKeep, { false, 30, 90, 365 }, function() return DB().salesKeep or false end, function(v) DB().salesKeep = v or nil; if v and ProfitmancerGains and ProfitmancerGains.prune then ProfitmancerGains.prune() end end,
		function(v) return v and T.days:format(v) or T.keepAll end)
	endCard(c)
	c = newCard(pg, T.gCut)
	cycle(c, T.lCut, { 0, 5, 15 }, function() return DB().ahCut or 5 end, function(v) DB().ahCut = (v ~= 5) and v or nil; touchProf(); applyRec() end,
		function(v) return v == 0 and T.none or v == 15 and T.cut15 or T.cut5 end)
	endCard(c)
end)

page("sale", "INV_Misc_Coin_02", function(pg)
	local c = newCard(pg, T.gChat)
	cycle(c, T.lChat, { "chat", "tab", "off" }, function() return DB().saleChat or (DB().saleTab and "tab") or "chat" end,
		function(v) DB().saleChat = v; DB().saleTab = nil; if ProfitmancerSaleTab then ProfitmancerSaleTab(v == "tab") end end,
		function(v) return T.chatV[v] end)
	endCard(c)
	c = newCard(pg, T.gPop)
	local on = function() return not DB().saleToastOff end
	check(c, T.saleToast, on, function(v) DB().saleToastOff = not v or nil end)
	check(c, T.sound, function() return not DB().saleSoundOff end, function(v) DB().saleSoundOff = not v or nil end, on, 20)
	do
		local y = field(c, T.lPos)
		local r = button(c, T.resetPos, 150, function() if ProfitmancerSaleResetPos then ProfitmancerSaleResetPos() end end)
		r:SetPoint("TOPRIGHT", -14, y)
		local m = button(c, T.move, 100, function() if ProfitmancerSaleMove then ProfitmancerSaleMove() end end)
		m:SetPoint("RIGHT", r, "LEFT", -8, 0)
		local t = button(c, T.test, 80, function() if ProfitmancerSaleTest then ProfitmancerSaleTest() end end)
		t:SetPoint("RIGHT", m, "LEFT", -8, 0)
	end
	endCard(c)
	c = newCard(pg, T.gMin)
	cycle(c, T.lQty, { false, 5, 10, 20, 50, 100, 200 }, function() return DB().saleMinQty or false end, function(v) DB().saleMinQty = v or nil end,
		function(v) return v and tostring(v) or T.none end, on)
	do -- the amount is typed in gold, saved in copper as you type
		local y = field(c, T.lMoney, on)
		local coin = label(c, "|TInterface\\MoneyFrame\\UI-GoldIcon:14:14|t"); coin:SetPoint("TOPRIGHT", -14, y - 4)
		local eb = CreateFrame("EditBox", nil, c, "InputBoxTemplate")
		eb:SetSize(152, 22); eb:SetPoint("TOPRIGHT", -36, y); eb:SetAutoFocus(false); eb:SetMaxLetters(9); eb:SetJustifyH("RIGHT"); eb:SetTextInsets(0, 6, 0, 0)
		local function shown()
			local v = DB().saleMinMoney
			local t = v and ("%.4f"):format(v / 10000):gsub("0+$", ""):gsub("%.$", "") or ""
			return FR and (t:gsub("%.", ",")) or t
		end
		eb:SetScript("OnTextChanged", function(self, user)
			if not user then return end
			local text = (self:GetText() or ""):gsub(",", "."):gsub("%s", "")
			local g = tonumber(text)
			if g and g > 0 and g < 1e8 then DB().saleMinMoney = math.max(1, math.floor(g * 10000 + 0.5))
			elseif text == "" or g == 0 then DB().saleMinMoney = nil end
		end)
		eb:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
		eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
		-- leaving the box shows what was kept (an unreadable entry goes back to the last amount)
		eb:SetScript("OnEditFocusLost", function(self) self:SetText(shown()); self:HighlightText(0, 0) end)
		eb:SetScript("OnHide", function(self) self:ClearFocus() end)
		table.insert(refreshers, function()
			if not eb:HasFocus() then eb:SetText(shown()); eb:SetCursorPosition(0) end
			eb:SetEnabled(on()); eb:SetAlpha(on() and 1 or 0.4)
		end)
	end
	note(c, T.minNote .. "\n" .. T.moneyNote, 44)
	endCard(c)
end)

page("cd", "INV_Misc_PocketWatch_01", function(pg)
	local c = newCard(pg, T.gAlert)
	check(c, T.toast, function() return DB().cdToast ~= false end, function(v) if v then DB().cdToast = nil else DB().cdToast = false end end)
	check(c, T.sound, function() return not DB().cdSoundOff end, function(v) DB().cdSoundOff = not v or nil end)
	check(c, T.badge, function() return not DB().cdBadgeOff end, function(v) DB().cdBadgeOff = not v or nil; if ProfitmancerCooldowns then ProfitmancerCooldowns.badge() end end)
	cycle(c, T.lDur, { 4, 6, 8, 10, 15 }, function() return DB().cdToastDur or 6 end, function(v) DB().cdToastDur = v end,
		function(v) return v .. " s" end)
	buttons(c, {
		{ T.test, 90, function() if ProfitmancerCooldowns then ProfitmancerCooldowns.test() end end },
		{ T.move, 110, function() if ProfitmancerCooldowns then ProfitmancerCooldowns.unlock() end end },
		{ T.resetPos, 150, function() if ProfitmancerCooldowns then ProfitmancerCooldowns.resetPos(); ProfitmancerCooldowns.test() end end },
	})
	endCard(c)
	c = newCard(pg, T.secChars)
	local list = {}
	local empty = label(c, T.noChars, "GameFontDisableSmall")
	for i = 1, 6 do
		local y = row(c, 24)
		if i == 1 then empty:SetPoint("TOPLEFT", 14, y - 4) end
		local cb = CreateFrame("CheckButton", nil, c, "UICheckButtonTemplate"); cb:SetSize(24, 24); cb:SetPoint("TOPLEFT", 10, y)
		local fs = label(c, "", "GameFontHighlightSmall"); fs:SetPoint("LEFT", cb, "RIGHT", 4, 1); fs:SetWidth(320)
		local del
		del = button(c, T.del, 80, function()
			if not del.key then return end
			if del.armed then del.armed = nil; ProfitmancerCooldowns.deleteChar(del.key); refreshAll()
			else del.armed = true; del:SetText(T.sure); C_Timer.After(4, function() if del.armed then del.armed = nil; del:SetText(T.del) end end) end
		end)
		del:SetPoint("TOPRIGHT", -14, y)
		cb:SetScript("OnClick", function(self) if del.key then ProfitmancerCooldowns.hideChar(del.key, not self:GetChecked()) end end)
		list[i] = { cb = cb, fs = fs, del = del }
	end
	table.insert(refreshers, function()
		local cs = ProfitmancerCooldowns and ProfitmancerCooldowns.chars() or {}
		empty:SetShown(#cs == 0)
		for i, r in ipairs(list) do
			local ch = cs[i]
			r.cb:SetShown(ch ~= nil); r.fs:SetShown(ch ~= nil); r.del:SetShown(ch ~= nil)
			if ch then
				r.cb:SetChecked(not ch.hidden); r.del.key = ch.key; r.del.armed = nil; r.del:SetText(T.del)
				local tag = ch.rs and (T.rsName[ch.rs] or ch.rs) or nil
				local more = ch.other and (" |cffd08a3a(" .. (tag and (tag .. ", " .. T.otherRs) or T.rsUnknown) .. ")|r") or (tag and (" |cff7f7f7f[" .. tag .. "]|r") or "")
				r.fs:SetText(ch.name .. more .. "  |cff9e9e9e" .. T.cds:format(ch.count) .. "|r")
			else r.del.key = nil end
		end
	end)
	endCard(c)
end)

page("misc", "INV_Misc_Gear_01", function(pg)
	local c = newCard(pg, T.secMm)
	check(c, T.mm, function() return not DB().mmHide end, function(v) if ProfitmancerAPI and ProfitmancerAPI.minimap then ProfitmancerAPI.minimap(v) else DB().mmHide = not v end end)
	endCard(c)
	c = newCard(pg, T.secLinks)
	local edit
	for _, l in ipairs(LINKS) do
		local y = row(c, 26)
		local fs = label(c, l[1]); fs:SetPoint("TOPLEFT", 14, y - 5)
		local b = button(c, T.copy, 90, function() edit:SetText(l[2]); edit.url = l[2]; edit:Show(); edit:SetFocus(); edit:HighlightText() end)
		b:SetPoint("TOPRIGHT", -14, y)
	end
	do
		local y = row(c, 42)
		edit = CreateFrame("EditBox", nil, c, "InputBoxTemplate")
		edit:SetSize(CARD_W - 40, 22); edit:SetPoint("TOPLEFT", 20, y - 2); edit:SetAutoFocus(false); edit:Hide()
		edit:SetScript("OnTextChanged", function(self, user) if user and self.url then self:SetText(self.url); self:HighlightText() end end)
		edit:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
		edit:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
		local h = label(c, T.copyHint, "GameFontDisableSmall"); h:SetPoint("TOPLEFT", edit, "BOTTOMLEFT", -4, -2)
		edit:HookScript("OnShow", function() h:Show() end); edit:HookScript("OnHide", function() h:Hide() end); h:Hide()
	end
	endCard(c)
	c = newCard(pg, T.secData)
	buttons(c, {
		{ T.guide, 215, function() win:Hide(); if ProfitmancerGuide_Open then ProfitmancerGuide_Open(1) end end },
		{ T.session, 215, function() if ProfitmancerGains then ProfitmancerGains.cmd("reset") end end, confirm = true },
	})
	buttons(c, {
		{ T.clearSales, 215, function()
			for _, g in pairs(DB().gains or {}) do if type(g) == "table" and g.log then wipe(g.log) end end
			if ProfitmancerSales then ProfitmancerSales.refresh() end
		end, confirm = true },
		{ T.forgetCd, 215, function() if ProfitmancerCooldowns then ProfitmancerCooldowns.forget() end end, confirm = true },
	})
	endCard(c)
end)

-- ——— The window: categories on the left, the chosen page on the right ———
local function showPage(key)
	local found = PAGES[1].key
	for _, p in ipairs(PAGES) do if p.key == key then found = key end end
	for _, p in ipairs(PAGES) do
		local on = p.key == found
		p.frame:SetShown(on); p.sel:SetShown(on); p.bar:SetShown(on)
		if on then p.text:SetTextColor(1, 0.82, 0) else p.text:SetTextColor(0.85, 0.85, 0.85) end
	end
	DB().optPage = found
	refreshAll()
end

local function build()
	if win then return end
	local w = CreateFrame("Frame", "ProfitmancerOptionsFrame", UIParent, TEMPLATE)
	w:SetSize(690, 520); w:SetPoint("CENTER"); w:SetFrameStrata("DIALOG"); w:SetClampedToScreen(true)
	w:EnableMouse(true); w:SetMovable(true); w:RegisterForDrag("LeftButton")
	w:SetScript("OnDragStart", w.StartMoving); w:SetScript("OnDragStop", w.StopMovingOrSizing)
	if w.SetBackdrop then
		w:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark", edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", tile = true, tileSize = 32, edgeSize = 32, insets = { left = 11, right = 12, top = 12, bottom = 11 } })
	end
	local title = w:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge"); title:SetPoint("TOP", 0, -18)
	local ver = (C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata("Profitmancer", "Version")) or (GetAddOnMetadata and GetAddOnMetadata("Profitmancer", "Version")) or ""
	title:SetText("|cffb48cff" .. T.title .. "|r  |cff9e9e9e" .. ver .. "|r")
	local x = CreateFrame("Button", nil, w, "UIPanelCloseButton"); x:SetPoint("TOPRIGHT", -6, -6)
	tinsert(UISpecialFrames, "ProfitmancerOptionsFrame")

	local side = CreateFrame("Frame", nil, w, TEMPLATE)
	side:SetPoint("TOPLEFT", 18, -46); side:SetPoint("BOTTOMLEFT", 18, 18); side:SetWidth(180)
	box(side, 0.07, 0.055, 0.04, 0.9)
	win = w
	for i, p in ipairs(PAGES) do
		local b = CreateFrame("Button", nil, side)
		b:SetSize(170, 34); b:SetPoint("TOPLEFT", 5, -6 - (i - 1) * 36)
		local hl = b:CreateTexture(nil, "HIGHLIGHT"); hl:SetAllPoints(); hl:SetColorTexture(1, 1, 1, 0.08)
		p.sel = b:CreateTexture(nil, "BACKGROUND"); p.sel:SetAllPoints(); p.sel:SetColorTexture(0.71, 0.55, 1, 0.22)
		p.bar = b:CreateTexture(nil, "ARTWORK"); p.bar:SetSize(3, 34); p.bar:SetPoint("LEFT"); p.bar:SetColorTexture(0.71, 0.55, 1, 1)
		local icon = b:CreateTexture(nil, "ARTWORK"); icon:SetSize(22, 22); icon:SetPoint("LEFT", 10, 0); icon:SetTexture(p.icon); icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
		p.text = label(b, T.pages[p.key]); p.text:SetPoint("LEFT", icon, "RIGHT", 8, 0); p.text:SetPoint("RIGHT", -4, 0)
		b:SetScript("OnClick", function() showPage(p.key) end)

		local f = CreateFrame("Frame", nil, w)
		f:SetPoint("TOPLEFT", 206, -46); f:SetPoint("BOTTOMRIGHT", -18, 18); f:Hide()
		local head = label(f, T.pages[p.key], "GameFontNormalLarge"); head:SetPoint("TOPLEFT", 4, -2)
		local sub = label(f, T.desc[p.key], "GameFontDisableSmall"); sub:SetPoint("TOPLEFT", 4, -22); sub:SetWidth(CARD_W - 8)
		f.y = -40
		p.frame = f
		p.fill(f)
	end

	w:SetScript("OnShow", function() showPage(DB().optPage) end)
	w:Hide()
end

ProfitmancerOptions = {
	toggle = function()
		build()
		if win:IsShown() then win:Hide() else win:Show() end
	end,
}
