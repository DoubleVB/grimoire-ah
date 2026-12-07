-- Profitmancer: every recipe of each profession, with what it needs and where to get it (/pfm recipes, or the button under the profession window).
-- Where a recipe comes from is in Sources.lua (ProfitmancerSources, generated from the site); without it every source shows as unknown.
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local FR = GetLocale() == "frFR"
local T = FR and {
	title = "Profitmancer · Recettes",
	profs = { alch = "Alchimie", bs = "Forge", cook = "Cuisine", ench = "Enchantement", eng = "Ingénierie", fa = "Secourisme", lw = "Travail du cuir", mine = "Minage", tail = "Couture" },
	search = "Rechercher...", unl = "Non apprises", now = "Apprenables maintenant", source = "Source :",
	filt = { T = "Formateur", V = "PNJ", AH = "HV", Q = "Quête", U = "Inconnue" },
	tag = { T = "Formateur", V = "PNJ", AH = "HV", Q = "Quête", D = "Butin", O = "Autre", U = "?" },
	count = "%d recettes · %d non apprises", countOnly = "%d recettes",
	noScan = "jamais scanné : ouvre la fenêtre de métier", noProf = "tu n'as pas ce métier",
	noScanTip = "Ouvre une fois la fenêtre de ce métier pour savoir quelles recettes tu connais.",
	pick = "Choisis une recette dans la liste.",
	req = "REQUIS", reag = "COMPOSANTS", where = "OÙ L'OBTENIR", profit = "PROFIT",
	you = "toi : %s", youNone = "tu n'as pas ce métier", youUnknown = "ton niveau : inconnu", profUnsure = "métier non reconnu : ouvre sa fenêtre",
	rep = "Réputation : %s, %s", repShort = "Réputation : %s",
	learned = "Apprise", notLearned = "Non apprise", unknownLearned = "Apprise ? (métier jamais scanné)",
	makes = "Donne %d", recipeItem = "Objet : %s",
	trainer = "Formateur", trainerCost = "coût %s", profTrainers = "Formateurs du métier :", recTrainers = "Formateurs qui l'enseignent :",
	vendor = "PNJ", anyVendor = "vendeur non précisé", price = "prix %s", fav = "Prix : %s Faveur du marchand", favPaid = "Payé en Faveur du marchand", priceUnknown = "prix inconnu", skillUnknown = "Compétence requise : inconnue", other = "faction adverse", both = "les deux factions", unkFac = "faction inconnue",
	drop = "Butin", boss = "boss", ahBuy = "Achetable à l'HV : %s", ahNone = "Achetable à l'HV : pas vu à l'HV pour l'instant",
	selfLoot = "À looter toi-même (lié quand ramassé)", bindUnknown = "Lié ou non : inconnu, vérifie avant de chercher à l'HV",
	loading = "chargement...",
	quest = "Quête", otherSrc = "Autre provenance", unknownSrc = "Provenance inconnue",
	noSources = "Données de provenance absentes (Sources.lua) : mets l'addon à jour.",
	cost = "Coût du craft %s", ah = "HV %s", gain = "Profit %s", cut = "(taxe HV %s %% déduite)", noPrice = "Pas de prix pour ce craft.",
	guide = "Guider", map = "Carte", soon = "Bientôt disponible",
	favShort = "Faveur", priceTip = "Prix de la recette : %s (%s)", priceNone = "Prix de la recette : inconnu",
	compass = "Boussole", stopNav = "Arrêter", pin = "Pin carte", target = "Vers : %s", noNav = "module de navigation absent",
	rOther = "seulement chez des PNJ de la faction adverse", rVendorNoPos = "vendeur sans position connue", rDrop = "butin : pas de position",
	rTrainer = "formateur de ton métier (pas de position)", rQuest = "quête : pas de position", rUnknown = "provenance inconnue : pas de position",
	compassTip = "Affiche une flèche vers ce PNJ (clic droit sur la flèche ou /pfm stop pour arrêter).", pinTip = "Ouvre la carte avec un pin sur ce PNJ.",
	btn = "Recettes", btnTip = "Toutes les recettes de ce métier : prérequis, composants et où les obtenir.",
	standing = { Hated = "Détesté", Hostile = "Hostile", Unfriendly = "Inamical", Neutral = "Neutre", Friendly = "Amical", Honored = "Honoré", Revered = "Révéré", Exalted = "Exalté" },
} or {
	title = "Profitmancer · Recipes",
	profs = { alch = "Alchemy", bs = "Blacksmithing", cook = "Cooking", ench = "Enchanting", eng = "Engineering", fa = "First Aid", lw = "Leatherworking", mine = "Mining", tail = "Tailoring" },
	search = "Search...", unl = "Not learned", now = "Learnable now", source = "Source:",
	filt = { T = "Trainer", V = "Vendor", AH = "AH", Q = "Quest", U = "Unknown" },
	tag = { T = "Trainer", V = "Vendor", AH = "AH", Q = "Quest", D = "Drop", O = "Other", U = "?" },
	count = "%d recipes · %d not learned", countOnly = "%d recipes",
	noScan = "never scanned: open the profession window", noProf = "you don't have this profession",
	noScanTip = "Open this profession's window once so Profitmancer knows which recipes you have.",
	pick = "Pick a recipe in the list.",
	req = "REQUIRES", reag = "REAGENTS", where = "WHERE TO GET IT", profit = "PROFIT",
	you = "you: %s", youNone = "you don't have this profession", youUnknown = "your skill: unknown", profUnsure = "profession not recognised: open its window",
	rep = "Reputation: %s, %s", repShort = "Reputation: %s",
	learned = "Learned", notLearned = "Not learned", unknownLearned = "Learned? (profession never scanned)",
	makes = "Makes %d", recipeItem = "Item: %s",
	trainer = "Trainer", trainerCost = "costs %s", profTrainers = "Trainers of the profession:", recTrainers = "Trainers who teach it:",
	vendor = "Vendor", anyVendor = "vendor not specified", price = "price %s", fav = "Price: %s Merchant's Favor", favPaid = "Paid in Merchant's Favor", priceUnknown = "price unknown", skillUnknown = "Required skill: unknown", other = "other faction", both = "both factions", unkFac = "unknown faction",
	drop = "Drop", boss = "boss", ahBuy = "Buyable at the AH: %s", ahNone = "Buyable at the AH: not seen at the AH yet",
	selfLoot = "Loot it yourself (binds when picked up)", bindUnknown = "Binds or not: unknown, check before looking at the AH",
	loading = "loading...",
	quest = "Quest", otherSrc = "Other source", unknownSrc = "Unknown source",
	noSources = "Source data missing (Sources.lua): update the addon.",
	cost = "Craft cost %s", ah = "AH %s", gain = "Profit %s", cut = "(after %s%% AH cut)", noPrice = "No prices for this craft.",
	guide = "Guide", map = "Map", soon = "Coming soon",
	favShort = "Favor", priceTip = "Recipe price: %s (%s)", priceNone = "Recipe price: unknown",
	compass = "Compass", stopNav = "Stop", pin = "Map pin", target = "To: %s", noNav = "navigation module missing",
	rOther = "only sold by NPCs of the other faction", rVendorNoPos = "vendor with no known position", rDrop = "drop: no position",
	rTrainer = "a trainer of your profession (no position)", rQuest = "quest: no position", rUnknown = "unknown source: no position",
	compassTip = "Shows an arrow to this NPC (right-click the arrow or /pfm stop to stop).", pinTip = "Opens the map with a pin on this NPC.",
	btn = "Recipes", btnTip = "Every recipe of this profession: requirements, reagents and where to get them.",
	standing = {},
}
local DB = function() ProfitmancerDB = ProfitmancerDB or {}; return ProfitmancerDB end
local TEMPLATE = BackdropTemplateMixin and "BackdropTemplate" or nil
local PURPLE = "|cffb48cff"

-- ——— Professions: the 9 of the static data, and every name the client may give them ———
local ORDER = { "alch", "bs", "cook", "ench", "eng", "fa", "lw", "mine", "tail" }
local ALIAS = {
	alch = { "Alchemy", "Alchimie", "Alchemie", "Alquimia", "Alchimia", "Алхимия" },
	bs = { "Blacksmithing", "Forge", "Schmiedekunst", "Herrería", "Forgiatura", "Ferraria", "Кузнечное дело" },
	cook = { "Cooking", "Cuisine", "Kochkunst", "Cocina", "Cucina", "Culinária", "Кулинария" },
	ench = { "Enchanting", "Enchantement", "Verzauberkunst", "Encantamiento", "Incantamento", "Encantamento", "Наложение чар" },
	eng = { "Engineering", "Ingénierie", "Ingenieurskunst", "Ingeniería", "Ingegneria", "Engenharia", "Инженерное дело" },
	fa = { "First Aid", "Secourisme", "Erste Hilfe", "Primeros auxilios", "Primo Soccorso", "Primeiros Socorros", "Первая помощь" },
	lw = { "Leatherworking", "Travail du cuir", "Lederverarbeitung", "Peletería", "Conciatura", "Couraria", "Кожевничество" },
	mine = { "Mining", "Minage", "Bergbau", "Minería", "Estrazione", "Mineração", "Горное дело", "Smelting", "Fonte", "Verhüttung", "Fundición", "Fusione", "Fundição", "Выплавка металлов" },
	tail = { "Tailoring", "Couture", "Schneiderei", "Sastrería", "Sartoria", "Alfaiataria", "Портняжное дело" },
}
local KEY_OF = {}
for k, list in pairs(ALIAS) do for _, n in ipairs(list) do KEY_OF[n:lower()] = k end end
local function profKey(name) return name and KEY_OF[tostring(name):lower()] or nil end

-- This character's saved profession (Character.lua): rank and known recipes, merged over every name it was saved under
local function clean(s) return (tostring(s or ""):gsub("[~%^,|\"\\]", "")) end
local function charKey() return clean(UnitName("player")) .. "-" .. clean(GetRealmName and GetRealmName() or "") end
local itemProf, spellProf -- defined below: [itemId] / [spellId] = profession key of the recipe
local function profState(key)
	local st = { has = false, scanned = false, k = nil, i = {}, s = {} }
	local chars = DB().chars
	local c = type(chars) == "table" and chars[charKey()] or nil
	if not (c and type(c.p) == "table") then return st end
	for name, p in pairs(c.p) do
		local pk = type(p) == "table" and profKey(name)
		if type(p) == "table" and not pk then
			-- a name in a language not listed above: tell the profession by the recipes saved under it
			local prof = itemProf and itemProf()
			for id in pairs(p.i or {}) do if prof and prof[id] then pk = prof[id] break end end
			if not pk then
				local sp = spellProf and spellProf()
				for id in pairs(p.s or {}) do if sp and sp[id] then pk = sp[id] break end end
			end
			if not pk and not (p.i and next(p.i)) then st.unsure = true end
		end
		if pk == key then
			st.has = true
			if p.k and (not st.k or p.k > st.k) then st.k = p.k end
			if (p.i and next(p.i)) or (p.s and next(p.s)) then st.scanned = true end
			for id in pairs(p.i or {}) do st.i[id] = true end
			for id in pairs(p.s or {}) do st.s[id] = true end
		end
	end
	if st.k and st.k <= 0 then st.k = nil end
	if st.has then st.unsure = nil end
	return st
end

-- ——— Items: names load asynchronously; entries that wait on an item are woken up by GET_ITEM_INFO_RECEIVED ———
local watch = {} -- [itemId] = { entries to recompute }
local DETAIL = {} -- stands in watch for the items of the detail panel (reagents, recipe item)
local failed, tries = {}, {} -- items the client says don't exist / how often each was asked for
local function request(id)
	if failed[id] then return end
	-- at most one request every 3 s per item, and 5 in all: an item the client lacks is not asked for again and again
	local t, now = tries[id], GetTime()
	if t and now - t.at < 3 then return end
	t = t or { n = 0 }
	t.n, t.at = t.n + 1, now
	tries[id] = t
	if t.n > 5 then failed[id] = true return end
	if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
end
local function itemName(id)
	local n = GetItemInfo(id)
	if not n then request(id) end
	return n
end
-- every icon call protected: an id the client rejects must not break the list or the detail
local function itemIcon(id)
	local ok, t
	if C_Item and C_Item.GetItemIconByID then ok, t = pcall(C_Item.GetItemIconByID, id); if ok and t then return t end end
	if GetItemIcon then ok, t = pcall(GetItemIcon, id); if ok and t then return t end end
	ok, t = pcall(function() return (select(10, GetItemInfo(id))) end)
	return ok and t or "Interface\\Icons\\INV_Misc_QuestionMark"
end
local function qualityHex(id)
	local q = select(3, GetItemInfo(id))
	local c = q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
	if c and c.hex then return c.hex end
	if c and c.r then return ("|cff%02x%02x%02x"):format(math.floor(c.r * 255), math.floor(c.g * 255), math.floor(c.b * 255)) end
	return "|cffffffff"
end
local function addWatch(id, e)
	if not id then return end
	local w = watch[id]
	if not w then w = {}; watch[id] = w end
	w[e] = true
end
-- true: binds when picked up (or quest item) · false: can be traded · nil: not known (yet)
local function bindOf(ri, e)
	if not ri then return nil end
	local bt = select(14, GetItemInfo(ri))
	if bt == nil and failed[ri] then return nil end
	if bt == nil then request(ri); if e then addWatch(ri, e) end return nil end
	return bt == 1 or bt == 4
end

-- ——— Recipe entries, built once: one per recipe of the static data, keyed like Sources.lua ("alch:3383", then "#2", "#3") ———
local entries -- [prof] = { entry, ... } sorted by skill
local byItemProf, bySpellProf = {}, {}
local revNames -- [itemId] = names from ProfitmancerNames (English and French, lower case), for the search before names load
local function index()
	if entries then return entries end
	entries = {}
	local S = ProfitmancerStatic
	local seen, want = {}, {}
	for _, r in ipairs(S and S.rec or {}) do
		local p = r[2]
		local base = p .. ":" .. r[1]
		local n = (seen[base] or 0) + 1
		seen[base] = n
		local e = { id = r[1], prof = p, skill = r[3] or 0, qty = r[4] or 1, reag = r[5] or {}, key = n > 1 and (base .. "#" .. n) or base, n = n }
		entries[p] = entries[p] or {}
		table.insert(entries[p], e)
		want[r[1]] = true
		byItemProf[r[1]] = byItemProf[r[1]] or p
		addWatch(r[1], e)
	end
	-- recipes only Sources.lua knows (ForeverDB): { k = "ench:s7418", p, s = spellId, n = English name, sk, lv, item?, q, r }
	local SX = ProfitmancerSources
	local extra = type(SX) == "table" and type(SX.extra) == "table" and SX.extra or {}
	local seenKey = {}
	for _, list in pairs(entries) do for _, e in ipairs(list) do seenKey[e.key] = true end end
	for _, x in ipairs(extra) do
		local p = type(x) == "table" and x.p
		if p and ALIAS[p] and x.k and not seenKey[x.k] and (x.item or x.s) then
			seenKey[x.k] = true
			local reag = {}
			for _, rr in ipairs(type(x.r) == "table" and x.r or {}) do
				if type(rr) == "table" and rr[1] then reag[#reag + 1] = { rr[1], rr[2] or 1 } end
			end
			local e = { id = tonumber(x.item), spell = tonumber(x.s), ename = x.n, lv = type(x.lv) == "table" and x.lv or nil, prof = p,
				skill = tonumber(x.sk) or 0, qty = tonumber(x.q) or 1, reag = reag, key = x.k, n = 1 }
			-- sk = 0 or an orange level of 0: the data doesn't know the skill needed
			if e.skill <= 0 or (e.lv and tonumber(e.lv[1]) == 0) then e.noSkill = true; e.lv = nil end
			entries[p] = entries[p] or {}
			table.insert(entries[p], e)
			if e.id then want[e.id] = true; byItemProf[e.id] = byItemProf[e.id] or p; addWatch(e.id, e) end
			if e.spell then bySpellProf[e.spell] = bySpellProf[e.spell] or p end
		end
	end
	for _, list in pairs(entries) do
		table.sort(list, function(a, b)
			if (a.noSkill or false) ~= (b.noSkill or false) then return not a.noSkill end -- unknown skill: at the end
			if a.skill ~= b.skill then return a.skill < b.skill end
			local ia, ib = a.id or (1e9 + (a.spell or 0)), b.id or (1e9 + (b.spell or 0))
			if ia ~= ib then return ia < ib end
			if a.n ~= b.n then return a.n < b.n end
			return a.key < b.key
		end)
	end
	revNames = {}
	if type(ProfitmancerNames) == "table" then
		for name, id in pairs(ProfitmancerNames) do
			if want[id] then revNames[id] = (revNames[id] and (revNames[id] .. "\n") or "") .. name end
		end
	end
	return entries
end

function itemProf() index(); return byItemProf end
function spellProf() index(); return bySpellProf end

-- ——— Spells (recipes that make no item, e.g. enchantments) ———
local function spellName(id)
	if not id then return nil end
	if C_Spell and C_Spell.GetSpellName then local ok, n = pcall(C_Spell.GetSpellName, id); if ok and n then return n end end
	if C_Spell and C_Spell.GetSpellInfo then local ok, i = pcall(C_Spell.GetSpellInfo, id); if ok and type(i) == "table" and i.name then return i.name end end
	if GetSpellInfo then local ok, n = pcall(GetSpellInfo, id); if ok and type(n) == "string" then return n end end
	return nil
end
local function spellIcon(id)
	if id and C_Spell and C_Spell.GetSpellTexture then local ok, t = pcall(C_Spell.GetSpellTexture, id); if ok and t then return t end end
	if id and GetSpellTexture then local ok, t = pcall(GetSpellTexture, id); if ok and t then return t end end
	if id and GetSpellInfo then local ok, _, _, t = pcall(GetSpellInfo, id); if ok and t then return t end end
	return "Interface\\Icons\\Trade_Engraving"
end
-- name of what a recipe makes: the item's name in the client, else the spell's, else the name shipped in Sources.lua
local function entryName(e)
	if e.id then return itemName(e.id) or spellName(e.spell) or e.ename end
	return spellName(e.spell) or e.ename
end
local function entryIcon(e)
	local ok, t = pcall(function() return e.id and itemIcon(e.id) or spellIcon(e.spell) end)
	return ok and t or "Interface\\Icons\\INV_Misc_QuestionMark"
end
local function entryLabel(e) return e.id and ("#" .. e.id) or (e.ename or ("spell " .. tostring(e.spell))) end
local function known(e, st) return (e.id and st.i[e.id]) or (e.spell and st.s and st.s[e.spell]) or false end
-- reagent name: the client's, else the one Sources.lua ships
local function reagName(id)
	local n = itemName(id)
	if n then return n, true end
	local S = ProfitmancerSources
	local f = type(S) == "table" and type(S.itemNames) == "table" and S.itemNames[id]
	return type(f) == "string" and f or nil, false
end
local function sources() local S = ProfitmancerSources; return type(S) == "table" and S or nil end
local function srcRec(e)
	local S = sources()
	local r = S and type(S.rec) == "table" and S.rec[e.key]
	return type(r) == "table" and r or nil
end
local function npcOf(id)
	local S = sources()
	local n = id and S and type(S.npc) == "table" and S.npc[id]
	return type(n) == "table" and n or nil
end
local function isSide(f) return f == "A" or f == "H" or f == "AH" end
local function myFaction() return UnitFactionGroup("player") == "Alliance" and "A" or "H" end

-- What filters an entry belongs to, and its short tag (cached until one of its items loads)
local TAG_ORDER = { "T", "V", "AH", "Q", "D", "O", "U" }
local function classify(e)
	if e.cats then return e.cats, e.tag end
	local cats, r = {}, srcRec(e)
	e.ri = r and r.ri
	local list = r and type(r.src) == "table" and r.src or {}
	for _, s in ipairs(list) do
		local t = type(s) == "table" and s.t
		if t == "trainer" then cats.T = true
		elseif t == "vendor" then cats.V = true
		elseif t == "drop" then
			if bindOf(e.ri, e) == false then cats.AH = true else cats.D = true end
		elseif t == "quest" then cats.Q = true
		elseif t == "other" then cats.O = true
		else cats.U = true end
	end
	if not next(cats) then cats.U = true end
	local tag = "U"
	for _, k in ipairs(TAG_ORDER) do if cats[k] then tag = k break end end
	e.cats, e.tag = cats, tag
	return cats, tag
end

-- Text the search looks in: the item's name in the client, plus the names Profitmancer ships
local function searchText(e)
	if e.lname then return e.lname end
	-- the shipped names already cover an item: no need to ask the server for it just to search
	local shipped = e.id and revNames and revNames[e.id]
	local n
	if shipped then n = GetItemInfo(e.id) or spellName(e.spell) or e.ename else n = entryName(e) end
	local s = (n and n:lower() or "") .. "\n" .. (e.ename and e.ename:lower() or "") .. "\n" .. (e.id and revNames and revNames[e.id] or "")
	if n and (not e.id or GetItemInfo(e.id)) then e.lname = s end -- final once the client knows the name
	return s
end

-- Colour of a recipe for this character's skill: orange / yellow / green / grey, red when the skill is too low
local function colorOf(e, st)
	if not st.k then return 0.85, 0.85, 0.85 end
	if e.noSkill then return 0.85, 0.85, 0.85 end
	if st.k < e.skill then return 1, 0.3, 0.25 end
	local lv = e.lv or (e.id and ProfitmancerLevels and ProfitmancerLevels[e.id])
	if not lv then return 1, 1, 1 end
	if st.k < (lv[2] or 0) then return 1, 0.5, 0.25 end
	if st.k < (lv[3] or 0) then return 1, 1, 0 end
	if st.k < (lv[4] or 0) then return 0.25, 0.75, 0.25 end
	return 0.5, 0.5, 0.5
end

local function money(c, signed)
	local A = ProfitmancerAPI
	if A and A.money then return A.money(c, signed) end
	return tostring(c or "?")
end

-- ——— What it costs to get a recipe: the cheapest of the trainer, a vendor the player can use, and the AH (tradable drops) ———
local CG = "|TInterface\\MoneyFrame\\UI-GoldIcon:11:11:1:0|t"
local CS = "|TInterface\\MoneyFrame\\UI-SilverIcon:11:11:1:0|t"
local CC = "|TInterface\\MoneyFrame\\UI-CopperIcon:11:11:1:0|t"
-- short amount, two units at most: 12[g] 50[s] / 3[s] 20[c] / 150[g]
local function compact(c)
	c = math.floor(c + 0.5)
	local g, s, k = math.floor(c / 10000), math.floor(c / 100) % 100, c % 100
	if g >= 100 then return g .. CG end
	if g > 0 then return g .. CG .. (s > 0 and (" " .. s .. CS) or "") end
	if s > 0 then return s .. CS .. (k > 0 and (" " .. k .. CC) or "") end
	return k .. CC
end
-- 0 = the player's faction or both, 1 = faction unknown (no f in the data), 2 = the other faction
local function sideRank(f)
	if not f then return 1 end
	return (f ~= "AH" and f ~= myFaction()) and 2 or 0
end
local function sideOk(npc) return sideRank(npc and npc.f) < 2 end
-- the faction of a vendor source: its NPC's, else the one the source names
local function vendorSide(s)
	local npc = npcOf(s.v)
	return npc and npc.f or (isSide(s.fac) and s.fac) or nil, npc
end
local function vendorOk(s) return sideRank((vendorSide(s))) < 2 end
-- set when a shown price still waits on its recipe item: drawRows then looks again 3 s later (window shown only)
local pendingRetry
-- { c = copper, src = "T"/"V"/"AH" } or { fav = amount or true, src = "V" } or nil
-- kept a minute; a tradable drop with no AH price yet only 10 s (the price API's own cache); 3 s while the recipe item loads
local function recipePrice(e)
	local now = GetTime()
	if e.price ~= nil and e.priceAt and now < e.priceAt then return e.price or nil end
	local r = srcRec(e)
	local best, fav, pendingBind, noAH
	local function take(c, src)
		c = tonumber(c)
		if c and c > 0 and (not best or c < best.c) then best = { c = c, src = src } end
	end
	for _, s in ipairs(r and type(r.src) == "table" and r.src or {}) do
		if type(s) == "table" then
			if s.t == "trainer" then take(s.c, "T")
			elseif s.t == "vendor" and vendorOk(s) then
				take(s.c, "V")
				if not s.c and s.fav and not fav then fav = { fav = s.fav, src = "V" } end
			elseif s.t == "drop" then
				classify(e) -- reads e.ri
				local b = bindOf(e.ri, e)
				if b == nil and e.ri and not failed[e.ri] then pendingBind = true end
				if b == false then
					local A = ProfitmancerAPI
					local p = A and A.ah and A.ah(e.ri)
					if not p then noAH = true end
					take(p, "AH")
				end
			end
		end
	end
	-- still waiting for the recipe item: look again in 3 s (GET_ITEM_INFO_RECEIVED also clears it)
	e.price, e.priceAt = best or fav or false, now + (pendingBind and 3 or (noAH and 10) or 60)
	if pendingBind then pendingRetry = true end
	return e.price or nil
end
local function priceText(p)
	if not p then return "|cff5a5a5a-|r" end
	if p.c then return compact(p.c) end
	if type(p.fav) == "number" then return p.fav .. " " .. T.favShort end
	return T.favShort
end

-- ——— Small UI pieces (same look as the options window) ———
local function box(f, r, g, b, a)
	if not f.SetBackdrop then return end
	f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
	f:SetBackdropColor(r, g, b, a); f:SetBackdropBorderColor(0.55, 0.44, 0.24, 0.8)
end
local function label(parent, text, font)
	local fs = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
	fs:SetJustifyH("LEFT"); fs:SetText(text or ""); return fs
end
local function tip(owner, lines)
	GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
	GameTooltip:AddLine("Profitmancer", 0.71, 0.55, 1)
	for _, l in ipairs(lines) do GameTooltip:AddLine(l, 1, 1, 1, true) end
	GameTooltip:Show()
end
local function itemTip(owner, id)
	GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
	if GameTooltip.SetItemByID then pcall(GameTooltip.SetItemByID, GameTooltip, id) else pcall(GameTooltip.SetHyperlink, GameTooltip, "item:" .. id) end
	GameTooltip:Show()
end
local function entryTip(owner, e)
	if e.id then return itemTip(owner, e.id) end
	GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
	local ok = e.spell and GameTooltip.SetSpellByID and pcall(GameTooltip.SetSpellByID, GameTooltip, e.spell)
	if not ok then GameTooltip:AddLine(entryName(e) or "?", 1, 1, 1) end
	GameTooltip:Show()
end
-- Ctrl+click (the game's dressing room shortcut): try the item on the character
-- Shift+click (the game's usual link shortcut): link into the open chat box, else put the name in the auction house search box
local function linkClick(id, e)
	if id and IsModifiedClick("DRESSUP") then
		local _, link = GetItemInfo(id)
		-- items that cannot be tried on keep the normal click
		if DressUpItemLink and DressUpItemLink(link or ("item:" .. id)) then
			if DressUpFrame then DressUpFrame:SetFrameStrata("DIALOG"); DressUpFrame:Raise() end
			return true
		end
	end
	if not IsShiftKeyDown() then return false end
	local link, name
	if id then local n, l = GetItemInfo(id); name, link = n, l
	elseif e and e.spell then
		name = entryName(e)
		link = GetSpellLink and GetSpellLink(e.spell)
		if not link and C_Spell and C_Spell.GetSpellLink then link = C_Spell.GetSpellLink(e.spell) end
	end
	name = name or (e and entryName(e))
	local chat = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow()
	if chat and chat:IsVisible() and (link or name) then ChatEdit_InsertLink(link or name); return true end
	if not name then return true end
	local box = (AuctionHouseFrame and AuctionHouseFrame.SearchBar and AuctionHouseFrame.SearchBar.SearchBox) or BrowseName
	if box and box.SetText then
		box:SetText(name); box:SetFocus(); box:SetCursorPosition(strlenutf8 and strlenutf8(name) or #name)
		return true
	end
	if chat == nil and ChatEdit_InsertLink then ChatEdit_InsertLink(link or name) end
	return true
end
-- a thin vertical scroll bar; onChange(value) when it moves
local function scrollBar(parent, onChange)
	local s = CreateFrame("Slider", nil, parent)
	s:SetWidth(8); s:SetOrientation("VERTICAL"); s:SetMinMaxValues(0, 0); s:SetValueStep(1)
	if s.SetObeyStepOnDrag then s:SetObeyStepOnDrag(true) end
	local bg = s:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(1, 1, 1, 0.06)
	local th = s:CreateTexture(nil, "OVERLAY"); th:SetSize(8, 30); th:SetColorTexture(0.71, 0.55, 1, 0.7)
	s:SetThumbTexture(th)
	s:SetScript("OnValueChanged", function(self, v) onChange(math.floor(v + 0.5)) end)
	return s
end

-- ——— The window ———
local NROWS, ROW_H = 21, 18
local win, ui = nil, {}
local cur = { prof = nil, sel = nil, offset = 0, shown = {}, st = nil }
local refreshList, drawDetail, drawRows

local function filters()
	local d = DB()
	d.recFilt = type(d.recFilt) == "table" and d.recFilt or {}
	d.recFilt.src = type(d.recFilt.src) == "table" and d.recFilt.src or {}
	return d.recFilt
end

-- icon of a row: the item made, the spell for an enchantment, a question mark otherwise (kept once found)
local QMARK = "Interface\\Icons\\INV_Misc_QuestionMark"
local function rowIcon(e)
	if e.icon then return e.icon end
	local t = entryIcon(e)
	if t and t ~= QMARK then e.icon = t end
	return t or QMARK
end

-- one grouped look again while a shown price waits on its recipe item (in case its GET_ITEM_INFO_RECEIVED never comes)
local retryAt
local function scheduleRetry()
	if retryAt then return end
	retryAt = true
	C_Timer.After(3.1, function()
		retryAt = nil
		if win and win:IsShown() and ui.rows then drawRows() end
	end)
end

function drawRows()
	local list = cur.shown
	local maxOff = math.max(0, #list - NROWS)
	if cur.offset > maxOff then cur.offset = maxOff end
	if cur.offset < 0 then cur.offset = 0 end
	local st = cur.st or { i = {} }
	pendingRetry = nil
	for i, row in ipairs(ui.rows) do
		local e = list[cur.offset + i]
		row.e = e
		if e then
			local n = entryName(e)
			local _, tag = classify(e)
			row.skill:SetText(e.noSkill and "?" or e.skill)
			row.name:SetText(n or ("|cff9e9e9e" .. entryLabel(e) .. "|r"))
			row.icon:SetTexture(rowIcon(e))
			row.name:SetTextColor(colorOf(e, st))
			-- the tag names where the shown price comes from, when there is one
			local p = recipePrice(e)
			row.price:SetText(priceText(p))
			row.tag:SetText(T.tag[(p and p.src) or tag] or "?")
			row.check:SetShown(st.scanned and known(e, st) and true or false)
			row.sel:SetShown(cur.sel == e)
			row:Show()
		else row:Hide() end
	end
	if pendingRetry then pendingRetry = nil; scheduleRetry() end
	-- moving the bar from here must not scroll the list again
	ui.barLock = true
	ui.bar:SetMinMaxValues(0, maxOff)
	ui.bar:SetShown(maxOff > 0)
	if math.floor(ui.bar:GetValue() + 0.5) ~= cur.offset then ui.bar:SetValue(cur.offset) end
	ui.barLock = nil
end

function refreshList()
	if not win then return end
	local all = index()[cur.prof] or {}
	local st = profState(cur.prof)
	cur.st = st
	local f = filters()
	local q = (ui.search:GetText() or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
	local anySrc = false
	for _, v in pairs(f.src) do if v then anySrc = true break end end
	local useLearned = st.scanned
	local out, unl = {}, 0
	for _, e in ipairs(all) do
		local ok = true
		local learned = useLearned and known(e, st) and true or false
		-- the footer counts the whole profession, whatever the filters
		if useLearned and not learned then unl = unl + 1 end
		if q ~= "" and not searchText(e):find(q, 1, true) then ok = false end
		if ok and useLearned and f.unl and learned then ok = false end
		if ok and useLearned and f.now and (learned or e.noSkill or not st.k or st.k < e.skill) then ok = false end
		if ok and anySrc then
			local cats = classify(e)
			local hit = false
			for k, v in pairs(f.src) do if v and cats[k] then hit = true break end end
			ok = hit
		end
		if ok then out[#out + 1] = e end
	end
	cur.shown = out
	-- the check boxes that need the known recipes are greyed out while the profession was never scanned
	for _, k in ipairs({ "unl", "now" }) do
		local c = ui.checks[k]
		c:SetEnabled(useLearned); c.text:SetTextColor(useLearned and 1 or 0.5, useLearned and 1 or 0.5, useLearned and 1 or 0.5)
	end
	if not st.has then ui.foot:SetText(T.countOnly:format(#all) .. " · |cffd08a3a" .. (st.unsure and T.profUnsure or T.noProf) .. "|r")
	elseif not st.scanned then ui.foot:SetText(T.countOnly:format(#all) .. " · |cffd08a3a" .. T.noScan .. "|r")
	else ui.foot:SetText(T.count:format(#all, unl)) end
	drawRows()
end

local function selectProf(key)
	if not ALIAS[key] then key = "alch" end
	cur.prof = key
	DB().recProf = key
	cur.offset = 0
	cur.sel = nil
	for _, t in ipairs(ui.tabs) do
		local on = t.key == key
		t.selBg:SetShown(on); t.bar:SetShown(on)
		if on then t.text:SetTextColor(1, 0.82, 0) else t.text:SetTextColor(t.mine and 0.9 or 0.6, t.mine and 0.9 or 0.6, t.mine and 0.9 or 0.6) end
	end
	refreshList()
	drawDetail()
end

-- ——— Detail panel ———
local function section(parent, text)
	local fs = label(parent, text, "GameFontNormalSmall"); fs:SetTextColor(0.78, 0.66, 1)
	local line = parent:CreateTexture(nil, "ARTWORK"); line:SetHeight(1); line:SetColorTexture(0.71, 0.55, 1, 0.3)
	line:SetPoint("LEFT", fs, "RIGHT", 6, 0); line:SetPoint("RIGHT", parent, "RIGHT", -12, 0)
	return fs
end

local function zoneOf(npc, z)
	local m = npc and tonumber(npc.m)
	if m and C_Map and C_Map.GetMapInfo then
		local ok, info = pcall(C_Map.GetMapInfo, m)
		if ok and type(info) == "table" and type(info.name) == "string" and info.name ~= "" then return info.name end
	end
	local a = npc and npc.a
	if a and C_Map and C_Map.GetAreaInfo then
		local ok, n = pcall(C_Map.GetAreaInfo, a)
		if ok and type(n) == "string" and n ~= "" then return n end
	end
	return (npc and npc.z) or z
end
local function coords(npc)
	local x, y = npc and tonumber(npc.x), npc and tonumber(npc.y)
	if not (x and y) then return nil end
	if x <= 1 and y <= 1 then x, y = x * 100, y * 100 end
	return ("%.1f, %.1f"):format(x, y)
end
local function sideName(f)
	if f == "A" then return FACTION_ALLIANCE or "Alliance" end
	if f == "H" then return FACTION_HORDE or "Horde" end
	if f == "AH" then return T.both end
end
local function repName(fac)
	if type(fac) == "number" then
		if C_Reputation and C_Reputation.GetFactionDataByID then
			local ok, d = pcall(C_Reputation.GetFactionDataByID, fac)
			if ok and type(d) == "table" and d.name then return d.name end
		end
		if GetFactionInfoByID then
			local ok, n = pcall(GetFactionInfoByID, fac)
			if ok and n then return n end
		end
		return "#" .. fac
	end
	return tostring(fac)
end
local function rankName(rank)
	if type(rank) == "number" then return _G["FACTION_STANDING_LABEL" .. rank] or tostring(rank) end
	return T.standing[rank] or tostring(rank)
end
-- "Reputation: Thorium Brotherhood, Honored" (the faction or the rank alone when only one is known)
local function repLine(s)
	local fac = s.fac and not isSide(s.fac) and s.fac or nil
	if fac and s.rank then return T.rep:format(repName(fac), rankName(s.rank)) end
	if fac then return T.repShort:format(repName(fac)) end
	if s.rank then return T.repShort:format(rankName(s.rank)) end
end
local function questName(q)
	if type(q) == "number" then
		if C_QuestLog and C_QuestLog.GetTitleForQuestID then
			local ok, n = pcall(C_QuestLog.GetTitleForQuestID, q)
			if ok and n then return n end
		end
		return T.quest .. " #" .. q
	end
	return q and tostring(q) or "?"
end

local function nav() local N = ProfitmancerNav; return type(N) == "table" and N or nil end
local function setNavButton(b, fnName, npc, info)
	b.npc, b.info, b.fn = npc, info, fnName
	local N = nav()
	local ready = N and type(N[fnName]) == "function"
	b.ready = ready
	if b.SetMotionScriptsWhileDisabled then
		b:SetEnabled(ready and true or false)
	else
		local fs = b:GetFontString()
		if fs then if ready then fs:SetTextColor(1, 0.82, 0) else fs:SetTextColor(0.5, 0.5, 0.5) end end
	end
end
local function newSourceBlock(parent)
	local f = CreateFrame("Frame", nil, parent)
	f.text = label(f, "", "GameFontHighlightSmall"); f.text:SetPoint("TOPLEFT", 0, 0); f.text:SetSpacing(2)
	local function nb(text, fn)
		local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate"); b:SetSize(80, 20); b:SetText(text)
		if b.SetMotionScriptsWhileDisabled then b:SetMotionScriptsWhileDisabled(true) end
		b:SetScript("OnClick", function(self)
			local N = nav()
			if not (self.ready and N and N[self.fn] and self.npc) then return end
			local ok, err = pcall(N[self.fn], self.npc, self.info)
			if not ok then print("|cffb48cffProfitmancer|r: " .. tostring(err)) end
		end)
		b:SetScript("OnEnter", function(self) if not self.ready then tip(self, { T.soon }) end end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
		return b
	end
	f.guide = nb(T.guide, "guide"); f.map = nb(T.map, "showOnMap")
	f.map:SetPoint("LEFT", f.guide, "RIGHT", 6, 0)
	return f
end

-- The text of one source, and the NPC for the buttons when it has a position
local function sourceText(s, e)
	local t = s.t
	if t == "trainer" then
		return "|cffffd100" .. T.trainer .. "|r" .. (s.c and ("  ·  " .. T.trainerCost:format(money(s.c))) or "")
	elseif t == "vendor" then
		local side, npc = vendorSide(s)
		local other = sideRank(side) == 2
		local name = (npc and npc.n) or s.n or (s.v and ("#" .. s.v)) or ("|cff9e9e9e" .. T.anyVendor .. "|r")
		local zone = zoneOf(npc, s.z)
		local xy = coords(npc)
		local l1 = "|cffffd100" .. T.vendor .. "|r  " .. name
		local parts = {}
		if zone then parts[#parts + 1] = zone .. (xy and (" (" .. xy .. ")") or "") end
		if s.c then parts[#parts + 1] = T.price:format(money(s.c)) end
		-- Merchant's Favor: an amount, or true when the amount isn't known
		if type(s.fav) == "number" then parts[#parts + 1] = T.fav:format(s.fav)
		elseif s.fav then parts[#parts + 1] = T.favPaid end
		if not s.c and not s.fav then parts[#parts + 1] = T.priceUnknown end
		-- a known NPC the data gives no faction for: say so, never "both factions"
		if side then parts[#parts + 1] = sideName(side) elseif npc then parts[#parts + 1] = "|cff9e9e9e" .. T.unkFac .. "|r" end
		local txt = l1 .. (#parts > 0 and ("\n" .. table.concat(parts, "  ·  ")) or "")
		local rep = repLine(s)
		if rep then txt = txt .. "\n" .. rep end
		if other then txt = "|cff7f7f7f" .. txt:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") .. " (" .. T.other .. ")|r" end
		return txt, (npc and xy and not other) and npc or nil, other
	elseif t == "drop" then
		local where = {}
		if s.n then where[#where + 1] = tostring(s.n) end
		if type(s.boss) == "string" then where[#where + 1] = s.boss .. " (" .. T.boss .. ")" elseif s.boss then where[#where + 1] = T.boss end
		local zone = s.z and zoneOf(nil, s.z)
		if zone then where[#where + 1] = zone end
		local txt = "|cffffd100" .. T.drop .. "|r" .. (#where > 0 and ("  " .. table.concat(where, "  ·  ")) or "")
		local b = bindOf(e.ri, e)
		if b == false then
			local A = ProfitmancerAPI
			local p = A and A.ah and A.ah(e.ri)
			txt = txt .. "\n|cff3ec46d" .. (p and T.ahBuy:format(money(p)) or T.ahNone) .. "|r"
		elseif b == true then
			txt = txt .. "\n|cffd08a3a" .. T.selfLoot .. "|r"
		else
			txt = txt .. "\n|cff9e9e9e" .. ((e.ri and not failed[e.ri]) and T.loading or T.bindUnknown) .. "|r"
		end
		return txt
	elseif t == "quest" then
		local zone = s.z and zoneOf(nil, s.z)
		return "|cffffd100" .. T.quest .. "|r  " .. questName(s.q) .. (zone and ("  ·  " .. zone) or "")
	elseif t == "other" then
		return "|cffffd100" .. T.otherSrc .. "|r"
	end
	return "|cff9e9e9e" .. T.unknownSrc .. "|r"
end

-- ——— Where the player is: same map first, then same continent ———
local function playerMap()
	if not (C_Map and C_Map.GetBestMapForUnit) then return nil end
	local ok, m = pcall(C_Map.GetBestMapForUnit, "player")
	return ok and m or nil
end
local contCache = {}
local function continentOf(m)
	if not (m and C_Map and C_Map.GetMapInfo) then return nil end
	if contCache[m] ~= nil then return contCache[m] or nil end
	local id, cont = m, nil
	for _ = 1, 10 do
		local ok, i = pcall(C_Map.GetMapInfo, id)
		if not ok or type(i) ~= "table" then break end
		if i.mapType == 2 then cont = id break end -- Enum.UIMapType.Continent
		id = i.parentMapID
		if not id or id == 0 then break end
	end
	contCache[m] = cont or false
	return cont
end
-- 0 = the player's map, 1 = the same continent, 2 = elsewhere
local function nearRank(npc)
	local pm = playerMap()
	local m = npc and tonumber(npc.m)
	if pm and m == pm then return 0 end
	local pc = pm and continentOf(pm)
	if pc and m and continentOf(m) == pc then return 1 end
	return 2
end

-- ——— Trainers: the ones the data says teach this recipe (src.npcs), else the profession's trainers able to teach its skill ———
-- returns a sorted list of { npc, v, t = title, exact = true when they teach this very recipe } (position and faction checked)
-- the highest skill a trainer teaches: its max, else its rank (1 Apprentice/Junior ... 4 Artisan, 5 Master = no cap), else its English title
local RANK_CAP = { 75, 150, 225, 300 }
local TITLE_RANK = { apprentice = 1, junior = 1, journeyman = 2, expert = 3, artisan = 4, master = 5, grand = 5 }
local function trainerCap(x)
	local max = tonumber(x.max)
	if max then return max end
	local rank = tonumber(x.rank)
	if not rank and type(x.t) == "string" then rank = TITLE_RANK[(x.t:match("^(%a+)") or ""):lower()] end
	if rank and rank >= 5 then return math.huge end
	return rank and RANK_CAP[rank] or nil
end
local function trainersFor(e, s)
	local S = sources()
	local all = S and type(S.trainers) == "table" and type(S.trainers[e.prof]) == "table" and S.trainers[e.prof] or {}
	local titles = {}
	for _, x in ipairs(all) do if type(x) == "table" and x.v then titles[x.v] = x.t end end
	local out, exact = {}, type(s.npcs) == "table" and #s.npcs > 0
	if exact then
		for i, v in ipairs(s.npcs) do out[#out + 1] = { v = v, t = titles[v], i = i, exact = true, cap = 0 } end
	else
		for i, x in ipairs(all) do
			if type(x) == "table" and x.v then
				local cap = trainerCap(x)
				-- a trainer whose cap is below the recipe's skill can't teach it; an unknown cap is kept, after the others
				if not (cap and not e.noSkill and cap < e.skill) then out[#out + 1] = { v = x.v, t = x.t, i = i, unsure = not cap, cap = cap or 0 } end
			end
		end
	end
	local ok = {}
	for _, x in ipairs(out) do
		local npc = npcOf(x.v)
		if npc and coords(npc) and sideOk(npc) then
			x.npc, x.near, x.side = npc, nearRank(npc), sideRank(npc.f)
			ok[#ok + 1] = x
		end
	end
	-- known cap first, confirmed faction first, (skill unknown: the highest rank first, never a beginner) nearest, then the data's order: never a tie
	table.sort(ok, function(a, b)
		if (a.unsure or false) ~= (b.unsure or false) then return not a.unsure end
		if a.side ~= b.side then return a.side < b.side end
		if e.noSkill and a.cap ~= b.cap then return a.cap > b.cap end
		if a.near ~= b.near then return a.near < b.near end
		return a.i < b.i
	end)
	return ok, exact
end

-- the sources, from y (below the "Where to get it" title) down in the detail's scroll child; returns the y under the last one
local function layoutSources(e, y)
	local sc = ui.src
	local w = sc.width
	local blocks = sc.blocks
	for _, b in ipairs(blocks) do b:Hide() end
	local items = {}
	local r = srcRec(e)
	if not sources() then items[1] = { text = "|cffd08a3a" .. T.noSources .. "|r" }
	else
		if e.ri then
			addWatch(e.ri, DETAIL)
			local n = itemName(e.ri)
			items[#items + 1] = { text = "|cff9e9e9e" .. T.recipeItem:format(n and (qualityHex(e.ri) .. n .. "|r") or (failed[e.ri] and ("#" .. e.ri)) or T.loading) .. "|r" }
		end
		local list, hidden = {}, 0
		local hideOther = DB().recHideOther
		for i, s in ipairs(r and type(r.src) == "table" and r.src or {}) do
			if type(s) == "table" then
				-- vendors first: the player's faction, then faction unknown, then the other faction (or hidden, by option)
				local rk = s.t == "vendor" and (1 + sideRank((vendorSide(s)))) or 0
				if rk == 3 and hideOther then hidden = hidden + 1 else list[#list + 1] = { s = s, i = i, rk = rk } end
			end
		end
		table.sort(list, function(a, b) if a.rk ~= b.rk then return a.rk < b.rk end return a.i < b.i end)
		if hidden > 0 and #list == 0 then items[#items + 1] = { text = "|cff7f7f7f" .. T.rOther .. "|r" } end
		for _, x in ipairs(list) do
			local txt, npc = sourceText(x.s, e)
			items[#items + 1] = { text = txt, npc = npc, id = x.s.v, cost = x.s.c }
			if x.s.t == "trainer" then
				-- the 3 most useful trainers, each with its Guide / Map buttons
				local tr, exact = trainersFor(e, x.s)
				for k = 1, math.min(3, #tr) do
					local t = tr[k]
					local where = zoneOf(t.npc, t.npc.z)
					local head = k == 1 and ("|cff9e9e9e" .. (exact and T.recTrainers or T.profTrainers) .. "|r  ") or ""
					items[#items + 1] = { text = head .. tostring(t.npc.n or "?") .. (t.t and ("  |cff9e9e9e<" .. t.t .. ">|r") or "") .. (where and ("  ·  " .. where .. " (" .. coords(t.npc) .. ")") or "")
						.. (t.side == 1 and ("  ·  |cff9e9e9e" .. T.unkFac .. "|r") or ""),
						npc = t.npc, id = t.v, cost = x.s.c }
				end
			end
		end
		if #list == 0 and hidden == 0 then items[#items + 1] = { text = "|cff9e9e9e" .. T.unknownSrc .. "|r" } end
	end
	local name = entryName(e) or entryLabel(e)
	for i, it in ipairs(items) do
		local b = blocks[i]
		if not b then b = newSourceBlock(sc.content); blocks[i] = b end
		b:ClearAllPoints(); b:SetPoint("TOPLEFT", 16, y); b:SetWidth(w - 30)
		b.text:SetWidth(w - 30); b.text:SetText(it.text)
		local h = b.text:GetStringHeight() or 14
		-- the NPC aimed at by the Compass / Map pin bar has no second pair of buttons
		local barNpc = ui.detail.target and ui.detail.target.npc
		if it.npc and it.npc ~= barNpc then
			local info = { id = it.id, recipe = name, cost = it.cost }
			setNavButton(b.guide, "guide", it.npc, info); setNavButton(b.map, "showOnMap", it.npc, info)
			b.guide:ClearAllPoints(); b.guide:SetPoint("TOPLEFT", 0, -(h + 4))
			b.guide:Show(); b.map:Show()
			h = h + 28
		else b.guide:Hide(); b.map:Hide() end
		b:SetHeight(h); b:Show()
		y = y - h - 10
	end
	return y
end

-- ——— Compass / Map pin bar ———
-- returns { npc, info } for a vendor with a position the player can use (same map first, then same continent, then the cheapest),
-- or nil and the reason there is none
local function pickTarget(e)
	local r = srcRec(e)
	local best, bk
	local seen = {}
	-- confirmed faction first, then the nearest, then the cheapest, then the data's order
	local function better(k) for j = 1, 4 do if k[j] ~= bk[j] then return k[j] < bk[j] end end return false end
	for i, s in ipairs(r and type(r.src) == "table" and r.src or {}) do
		if type(s) == "table" then
			seen[s.t or "unknown"] = true
			if s.t == "vendor" then
				local side, npc = vendorSide(s)
				if not (npc and coords(npc)) then seen.noPos = true
				elseif sideRank(side) == 2 then seen.otherSide = true
				else
					local k = { sideRank(side), nearRank(npc), tonumber(s.c) or math.huge, i }
					if not bk or better(k) then
						bk = k
						best = { npc = npc, info = { id = s.v, recipe = entryName(e) or entryLabel(e), cost = s.c } }
					end
				end
			end
		end
	end
	-- the best trainer too
	local tBest
	for _, s in ipairs(r and type(r.src) == "table" and r.src or {}) do
		if type(s) == "table" and s.t == "trainer" and not tBest then
			local tr = trainersFor(e, s)
			if tr[1] then tBest = { npc = tr[1].npc, info = { id = tr[1].v, recipe = entryName(e) or entryLabel(e), cost = s.c } } end
		end
	end
	-- vendor and trainer: aim at where the shown price comes from
	local pr = recipePrice(e)
	if pr and pr.src == "T" and tBest then return tBest end
	if best then return best end
	if tBest then return tBest end
	if seen.otherSide then return nil, T.rOther end
	if seen.noPos then return nil, T.rVendorNoPos end
	if seen.trainer then return nil, T.rTrainer end
	if seen.drop then return nil, T.rDrop end
	if seen.quest then return nil, T.rQuest end
	return nil, T.rUnknown
end
local function updateNavBar()
	local d = ui.detail
	if not (d and d.compass) then return end
	local N, t = nav(), d.target
	local act = N and type(N.active) == "function" and N.active() or nil
	ui.lastActive = act
	local guiding = t and act == t.npc
	d.compass:SetText(guiding and T.stopNav or T.compass)
	d.compass:SetEnabled((t and N and type(N.guide) == "function") and true or false)
	d.pin:SetEnabled((t and N and type(N.showOnMap) == "function") and true or false)
	if t then
		local npc = t.npc
		local where = zoneOf(npc, npc.z)
		local txt = T.target:format(PURPLE .. tostring(npc.n or "?") .. "|r" .. (where and ("  |cff9e9e9e" .. where .. " (" .. (coords(npc) or "?") .. ")|r") or ""))
		if not N then txt = txt .. "  |cff9e9e9e(" .. T.noNav .. ")|r" end
		d.navText:SetText(txt); d.navFull = txt
	else
		d.navText:SetText("|cff9e9e9e" .. (d.reason or T.rUnknown) .. "|r"); d.navFull = d.reason or T.rUnknown
	end
end

function drawDetail(keepScroll)
	if not win then return end
	local d, e = ui.detail, cur.sel
	d.empty:SetShown(e == nil)
	for _, r in ipairs(d.parts) do r:SetShown(e ~= nil) end
	for _, r in ipairs(d.reagRows) do r:Hide() end
	local sc = ui.src
	if not e then sc.frame:Hide(); sc.bar:Hide(); d.target, d.targetFor = nil, nil; return end
	sc.frame:Show()
	local st = cur.st or profState(e.prof)
	local n = entryName(e)
	d.icon:SetTexture(entryIcon(e))
	d.name:SetText(n and ((e.id and GetItemInfo(e.id) and qualityHex(e.id) or "|cffffd100") .. n .. "|r") or (entryLabel(e) .. " |cff9e9e9e" .. T.loading .. "|r"))
	local status
	if not st.scanned then status = "|cff9e9e9e" .. T.unknownLearned .. "|r"
	elseif known(e, st) then status = "|cff3ec46d" .. T.learned .. "|r"
	else status = "|cffd08a3a" .. T.notLearned .. "|r" end
	d.sub:SetText(status .. (e.qty > 1 and ("  ·  " .. T.makes:format(e.qty)) or ""))

	-- requirements: the skill (with the player's) and the reputations the vendors ask for
	local W = sc.width - 12
	-- the Compass / Map pin bar, always shown under the title; it keeps its NPC while the arrow guides to it
	local N = nav()
	local act = N and type(N.active) == "function" and N.active() or nil
	if not (d.targetFor == e and d.target and act and act == d.target.npc) then
		d.target, d.reason = pickTarget(e)
		d.targetFor = e
	end
	updateNavBar()
	-- everything below the bar is in one scroll child, so a long list of reagents never squeezes the sources
	local y = -4
	d.hReq:ClearAllPoints(); d.hReq:SetPoint("TOPLEFT", 12, y); y = y - 16
	local r, g, b = colorOf(e, st)
	local lines = {}
	local you = st.k and T.you:format(st.k) or (st.has and T.youUnknown) or (st.unsure and T.profUnsure) or T.youNone
	if e.noSkill then lines[1] = (T.profs[e.prof] or e.prof) .. " · |cff9e9e9e" .. T.skillUnknown .. "  (" .. you .. ")|r"
	else lines[1] = ("|cff%02x%02x%02x%s %d|r  |cff9e9e9e(%s)|r"):format(math.floor(r * 255), math.floor(g * 255), math.floor(b * 255), T.profs[e.prof] or e.prof, e.skill, you) end
	local rs, seenRep = srcRec(e), {}
	for _, s in ipairs(rs and type(rs.src) == "table" and rs.src or {}) do
		local l = type(s) == "table" and s.t == "vendor" and repLine(s)
		if l and not seenRep[l] then seenRep[l] = true; lines[#lines + 1] = l end
	end
	d.req:ClearAllPoints(); d.req:SetPoint("TOPLEFT", 16, y); d.req:SetWidth(W - 4)
	d.req:SetText(table.concat(lines, "\n"))
	y = y - (d.req:GetStringHeight() or 14) - 10

	-- reagents
	d.hReag:ClearAllPoints(); d.hReag:SetPoint("TOPLEFT", 12, y); y = y - 18
	for i, x in ipairs(e.reag) do
		local row = d.reagRows[i]
		if not row then
			row = CreateFrame("Button", nil, sc.content)
			row:SetSize(W, 18)
			row.icon = row:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(16, 16); row.icon:SetPoint("LEFT", 4, 0)
			row.text = label(row, "", "GameFontHighlightSmall"); row.text:SetPoint("LEFT", row.icon, "RIGHT", 6, 0); row.text:SetPoint("RIGHT", -4, 0)
			local hl = row:CreateTexture(nil, "HIGHLIGHT"); hl:SetAllPoints(); hl:SetColorTexture(1, 1, 1, 0.06)
			row:SetScript("OnEnter", function(self) if self.id then itemTip(self, self.id) end end)
			row:SetScript("OnLeave", function() GameTooltip:Hide() end)
			row:SetScript("OnClick", function(self) if self.id then linkClick(self.id) end end)
			d.reagRows[i] = row
		end
		row.id = x[1]
		addWatch(x[1], DETAIL)
		row.icon:SetTexture(itemIcon(x[1]))
		local rn, real = reagName(x[1])
		row.text:SetText((x[2] or 1) .. " x  " .. (rn and ((real and qualityHex(x[1]) or "|cffffffff") .. rn .. "|r") or ("|cff9e9e9e#" .. x[1] .. "|r")))
		row:ClearAllPoints(); row:SetPoint("TOPLEFT", 12, y); row:Show()
		y = y - 18
	end
	y = y - 8

	-- profit of one craft (only for the chosen recipe: never for the whole list)
	d.hProfit:ClearAllPoints(); d.hProfit:SetPoint("TOPLEFT", 12, y); y = y - 16
	local A = ProfitmancerAPI
	local pr, cc, ah
	if A and e.id then -- no profit for a recipe that makes no item (enchantments)
		if A.profit then pr, cc = A.profit(e.id) end
		if A.ah then ah = A.ah(e.id) end
	end
	local parts = {}
	if cc then parts[#parts + 1] = T.cost:format(money(cc)) end
	if ah then parts[#parts + 1] = T.ah:format(money(ah)) end
	if pr then
		local cut = A.cut and A.cut() or 0 -- the profit is after the AH cut: say so next to it
		parts[#parts + 1] = T.gain:format((pr >= 0 and "|cff1eff00" or "|cffff5a4a") .. money(pr, true) .. "|r") .. (cut > 0 and (" |cff9e9e9e" .. T.cut:format(cut) .. "|r") or "")
	end
	d.profit:ClearAllPoints(); d.profit:SetPoint("TOPLEFT", 16, y); d.profit:SetWidth(W - 4)
	local warn = A and e.id and A.warn and A.warn(e.id) -- a reagent or the product has an old or fast-moving price
	d.profit:SetText((#parts > 0 and table.concat(parts, "  ·  ") or ("|cff9e9e9e" .. T.noPrice .. "|r")) .. (warn and ("\n|cffffd100! " .. A.warnText(warn) .. "|r") or ""))
	y = y - (d.profit:GetStringHeight() or 14) - 10

	-- where to get it
	d.hWhere:ClearAllPoints(); d.hWhere:SetPoint("TOPLEFT", 12, y); y = y - 18
	y = layoutSources(e, y)
	local total = 4 - y
	sc.content:SetSize(sc.width, math.max(1, total))
	local viewH = sc.frame:GetHeight() or 0
	if viewH < 50 then viewH = sc.viewH end
	local maxV = math.max(0, math.ceil(total - viewH))
	sc.bar:SetMinMaxValues(0, maxV); sc.bar:SetShown(maxV > 0)
	local v = keepScroll and math.min(sc.frame:GetVerticalScroll() or 0, maxV) or 0
	sc.frame:SetVerticalScroll(v)
	if sc.bar:GetValue() ~= v then sc.bar:SetValue(v) end
end

local function selectEntry(e)
	cur.sel = e
	e.price = nil -- the row and the detail show the same, fresh price
	drawRows()
	drawDetail()
end

-- ——— Refresh when items load or the profession is scanned again (grouped) ———
-- list: "full" (filter again) or "rows" (redraw the visible rows only); detail: redraw the chosen recipe too
local pending, pList, pDetail = false, nil, false
local function softRefresh(list, detail)
	if list == "full" or not pList then pList = list or "full" end
	if detail ~= false then pDetail = true end
	if pending then return end
	pending = true
	C_Timer.After(0.3, function()
		local l, dt = pList, pDetail
		pending, pList, pDetail = false, nil, false
		if not (win and win:IsShown()) then return end
		if l == "full" then refreshList() else drawRows() end
		if dt then drawDetail(true) end
	end)
end
-- an item loaded: the list only needs filtering again when a search or a source filter uses names / sources
local function itemRefresh(detail)
	local f = filters()
	local q = ui.search and ui.search:GetText() or ""
	local anySrc = false
	for _, v in pairs(f.src) do if v then anySrc = true break end end
	softRefresh((q:match("%S") or anySrc) and "full" or "rows", detail)
end
local function scaleOf()
	local s = tonumber(DB().recScale) or 1
	if s ~= s then s = 1 end
	return math.max(0.7, math.min(1.3, s))
end

local function savePos()
	local p, _, rp, x, y = win:GetPoint(1)
	DB().recPos = { p or "CENTER", rp or "CENTER", math.floor((x or 0) + 0.5), math.floor((y or 0) + 0.5) }
end

local function build()
	if win then return end
	local w = CreateFrame("Frame", "ProfitmancerRecipesFrame", UIParent, TEMPLATE)
	w:SetSize(940, 560); w:SetFrameStrata("DIALOG"); w:SetClampedToScreen(true); w:SetScale(scaleOf())
	w:EnableMouse(true); w:SetMovable(true); w:RegisterForDrag("LeftButton")
	w:SetScript("OnDragStart", w.StartMoving)
	w:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); savePos() end)
	local pos = DB().recPos
	if type(pos) == "table" and pos[1] then w:SetPoint(pos[1], UIParent, pos[2] or pos[1], pos[3] or 0, pos[4] or 0) else w:SetPoint("CENTER") end
	if w.SetBackdrop then
		w:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark", edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", tile = true, tileSize = 32, edgeSize = 32, insets = { left = 11, right = 12, top = 12, bottom = 11 } })
	end
	local title = w:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge"); title:SetPoint("TOP", 0, -18)
	title:SetText(PURPLE .. T.title .. "|r")
	local x = CreateFrame("Button", nil, w, "UIPanelCloseButton"); x:SetPoint("TOPRIGHT", -6, -6)
	tinsert(UISpecialFrames, "ProfitmancerRecipesFrame")
	win = w

	-- profession tabs
	ui.tabs = {}
	for i, key in ipairs(ORDER) do
		local b = CreateFrame("Button", nil, w)
		b:SetSize(96, 24); b:SetPoint("TOPLEFT", 18 + (i - 1) * 98, -44)
		local bg = b:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(0.07, 0.055, 0.04, 0.85)
		local hl = b:CreateTexture(nil, "HIGHLIGHT"); hl:SetAllPoints(); hl:SetColorTexture(1, 1, 1, 0.08)
		b.selBg = b:CreateTexture(nil, "BORDER"); b.selBg:SetAllPoints(); b.selBg:SetColorTexture(0.71, 0.55, 1, 0.22)
		b.bar = b:CreateTexture(nil, "ARTWORK"); b.bar:SetHeight(2); b.bar:SetPoint("BOTTOMLEFT"); b.bar:SetPoint("BOTTOMRIGHT"); b.bar:SetColorTexture(0.71, 0.55, 1, 1)
		b.text = label(b, T.profs[key], "GameFontHighlightSmall"); b.text:SetPoint("CENTER"); b.text:SetJustifyH("CENTER"); b.text:SetWordWrap(false); b.text:SetWidth(92)
		b.key = key
		b:SetScript("OnClick", function() selectProf(key) end)
		ui.tabs[i] = b
	end

	-- search and filters
	local s = CreateFrame("EditBox", nil, w, "InputBoxTemplate")
	s:SetSize(190, 20); s:SetPoint("TOPLEFT", 30, -76); s:SetAutoFocus(false)
	local ph = label(s, T.search, "GameFontDisableSmall"); ph:SetPoint("LEFT", 2, 0)
	s:SetScript("OnTextChanged", function(self)
		ph:SetShown((self:GetText() or "") == "" and not self:HasFocus())
		cur.offset = 0
		refreshList()
	end)
	s:SetScript("OnEditFocusGained", function() ph:Hide() end)
	s:SetScript("OnEditFocusLost", function(self) ph:SetShown((self:GetText() or "") == "") end)
	s:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
	s:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
	ui.search = s

	local function check(text, x0, y0, get, set)
		local c = CreateFrame("CheckButton", nil, w, "UICheckButtonTemplate")
		c:SetSize(22, 22); c:SetPoint("TOPLEFT", x0, y0)
		c.text = label(w, text, "GameFontHighlightSmall"); c.text:SetPoint("LEFT", c, "RIGHT", 2, 1)
		c:SetHitRectInsets(0, -math.min(160, (c.text:GetStringWidth() or 0) + 4), 0, 0)
		c:SetChecked(get() and true or false)
		c:SetScript("OnClick", function(self) set(self:GetChecked() and true or false); cur.offset = 0; refreshList() end)
		return c
	end
	ui.checks = {}
	ui.checks.unl = check(T.unl, 240, -75, function() return filters().unl end, function(v) filters().unl = v or nil end)
	ui.checks.now = check(T.now, 380, -75, function() return filters().now end, function(v) filters().now = v or nil end)
	for _, k in ipairs({ "unl", "now" }) do
		ui.checks[k]:SetScript("OnEnter", function(self) if not self:IsEnabled() then tip(self, { T.noScanTip }) end end)
		ui.checks[k]:SetScript("OnLeave", function() GameTooltip:Hide() end)
		if ui.checks[k].SetMotionScriptsWhileDisabled then ui.checks[k]:SetMotionScriptsWhileDisabled(true) end
	end
	local sl = label(w, T.source, "GameFontNormalSmall"); sl:SetPoint("TOPLEFT", 26, -106)
	local xx = 30 + (sl:GetStringWidth() or 50)
	for _, k in ipairs({ "T", "V", "AH", "Q", "U" }) do
		local c = check(T.filt[k], xx, -101, function() return filters().src[k] end, function(v) filters().src[k] = v or nil end)
		xx = xx + 30 + math.max(40, c.text:GetStringWidth() or 60)
	end

	-- the data's credit, always shown at the bottom (required by its licence)
	local bottom = 18
	local SC = ProfitmancerSources
	local credit = type(SC) == "table" and SC.credit
	if credit ~= nil and credit ~= "" then
		local cf = label(w, tostring(credit), "GameFontHighlightSmall")
		cf:SetPoint("BOTTOMLEFT", 22, 14); cf:SetPoint("BOTTOMRIGHT", -22, 14); cf:SetJustifyH("CENTER"); cf:SetTextColor(0.85, 0.85, 0.85)
		bottom = 14 + math.max(12, cf:GetStringHeight() or 12) + 6
		ui.credit = cf
	end
	NROWS = math.max(8, math.floor((560 - 130 - bottom - 6 - 26) / ROW_H))

	-- left: the list
	local left = CreateFrame("Frame", nil, w, TEMPLATE)
	left:SetPoint("TOPLEFT", 18, -130); left:SetPoint("BOTTOMLEFT", 18, bottom); left:SetWidth(440)
	box(left, 0.07, 0.055, 0.04, 0.9)
	left:EnableMouseWheel(true)
	left:SetScript("OnMouseWheel", function(_, delta) cur.offset = cur.offset - delta * 3; drawRows() end)
	ui.rows = {}
	for i = 1, NROWS do
		local r = CreateFrame("Button", nil, left)
		r:SetHeight(ROW_H); r:SetPoint("TOPLEFT", 6, -6 - (i - 1) * ROW_H); r:SetPoint("RIGHT", left, "RIGHT", -18, 0)
		local hl = r:CreateTexture(nil, "HIGHLIGHT"); hl:SetAllPoints(); hl:SetColorTexture(1, 1, 1, 0.07)
		r.sel = r:CreateTexture(nil, "BACKGROUND"); r.sel:SetAllPoints(); r.sel:SetColorTexture(0.71, 0.55, 1, 0.25)
		r.skill = label(r, "", "GameFontHighlightSmall"); r.skill:SetPoint("LEFT", 0, 0); r.skill:SetWidth(28); r.skill:SetJustifyH("RIGHT"); r.skill:SetTextColor(0.62, 0.62, 0.62)
		r.check = r:CreateTexture(nil, "ARTWORK"); r.check:SetSize(12, 12); r.check:SetPoint("LEFT", 33, 0); r.check:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
		r.tag = label(r, "", "GameFontDisableSmall"); r.tag:SetPoint("RIGHT", -2, 0); r.tag:SetWidth(56); r.tag:SetJustifyH("RIGHT")
		r.price = label(r, "", "GameFontHighlightSmall"); r.price:SetPoint("RIGHT", r.tag, "LEFT", -4, 0); r.price:SetWidth(76); r.price:SetJustifyH("RIGHT"); r.price:SetWordWrap(false)
		r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetSize(16, 16); r.icon:SetPoint("LEFT", 48, 0); r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
		r.name = label(r, "", "GameFontHighlightSmall"); r.name:SetPoint("LEFT", 68, 0); r.name:SetPoint("RIGHT", r.price, "LEFT", -4, 0); r.name:SetWordWrap(false)
		r:SetScript("OnClick", function(self) if self.e then if not linkClick(self.e.id, self.e) then selectEntry(self.e) end end end)
		r:SetScript("OnEnter", function(self)
			if not self.e then return end
			entryTip(self, self.e)
			-- where the price of the row comes from
			local pr = recipePrice(self.e)
			if pr then
				local what = pr.c and money(pr.c) or (type(pr.fav) == "number" and (pr.fav .. " " .. T.favShort) or T.favShort)
				GameTooltip:AddLine(T.priceTip:format(what, T.filt[pr.src] or pr.src), 0.71, 0.55, 1, true)
			else GameTooltip:AddLine(T.priceNone, 0.6, 0.6, 0.6) end
			GameTooltip:Show()
		end)
		r:SetScript("OnLeave", function() GameTooltip:Hide() end)
		ui.rows[i] = r
	end
	ui.bar = scrollBar(left, function(v) if not ui.barLock and v ~= cur.offset then cur.offset = v; drawRows() end end)
	ui.bar:SetPoint("TOPRIGHT", -6, -6); ui.bar:SetHeight(NROWS * ROW_H)
	ui.foot = label(left, "", "GameFontHighlightSmall"); ui.foot:SetPoint("BOTTOMLEFT", 10, 8); ui.foot:SetPoint("RIGHT", -10, 0); ui.foot:SetWordWrap(false)

	-- right: the chosen recipe
	local right = CreateFrame("Frame", nil, w, TEMPLATE)
	right:SetPoint("TOPLEFT", left, "TOPRIGHT", 8, 0); right:SetPoint("BOTTOMRIGHT", -18, bottom)
	box(right, 0.07, 0.055, 0.04, 0.9)
	local d = { frame = right, parts = {}, reagRows = {} }
	ui.detail = d
	d.empty = label(right, T.pick, "GameFontDisable"); d.empty:SetPoint("CENTER")
	local ib = CreateFrame("Button", nil, right)
	ib:SetSize(40, 40); ib:SetPoint("TOPLEFT", 12, -12)
	d.icon = ib:CreateTexture(nil, "ARTWORK"); d.icon:SetAllPoints(); d.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	ib:SetScript("OnEnter", function(self) if cur.sel then entryTip(self, cur.sel) end end)
	ib:SetScript("OnLeave", function() GameTooltip:Hide() end)
	ib:SetScript("OnClick", function() if cur.sel then linkClick(cur.sel.id, cur.sel) end end)
	d.name = label(right, "", "GameFontNormalLarge"); d.name:SetPoint("TOPLEFT", ib, "TOPRIGHT", 10, -2); d.name:SetPoint("RIGHT", -12, 0); d.name:SetWordWrap(false)
	d.sub = label(right, "", "GameFontHighlightSmall"); d.sub:SetPoint("TOPLEFT", d.name, "BOTTOMLEFT", 0, -4)
	-- below the Compass / Map pin bar, the whole detail scrolls (requirements, reagents, profit, sources)
	local rightH = 560 - 130 - bottom
	local sf = CreateFrame("ScrollFrame", nil, right)
	sf:SetPoint("TOPLEFT", 0, -92); sf:SetPoint("BOTTOMRIGHT", -14, 8)
	local content = CreateFrame("Frame", nil, sf); content:SetSize(442, 1)
	sf:SetScrollChild(content)
	local sc = { frame = sf, content = content, blocks = {}, width = 442, viewH = rightH - 100 }
	sc.bar = scrollBar(right, function(v) sf:SetVerticalScroll(v) end)
	sc.bar:SetPoint("TOPRIGHT", sf, "TOPRIGHT", 8, 0); sc.bar:SetPoint("BOTTOMRIGHT", sf, "BOTTOMRIGHT", 8, 0)
	sf:EnableMouseWheel(true)
	sf:SetScript("OnMouseWheel", function(_, delta)
		local lo, hi = sc.bar:GetMinMaxValues()
		sc.bar:SetValue(math.max(lo, math.min(hi, sc.bar:GetValue() - delta * 30)))
	end)
	ui.src = sc
	d.hReq = section(content, T.req); d.req = label(content, "", "GameFontHighlightSmall"); d.req:SetSpacing(2)
	d.hReag = section(content, T.reag)
	d.hProfit = section(content, T.profit); d.profit = label(content, "", "GameFontHighlightSmall")
	d.hWhere = section(content, T.where)
	-- Compass / Map pin: always visible, greyed with the reason when there is no vendor to go to
	local nb = CreateFrame("Frame", nil, right)
	nb:SetPoint("TOPLEFT", 12, -62); nb:SetPoint("RIGHT", -12, 0); nb:SetHeight(26)
	local nbg = nb:CreateTexture(nil, "BACKGROUND"); nbg:SetAllPoints(); nbg:SetColorTexture(0.71, 0.55, 1, 0.10)
	local function navButton(text, wdt)
		local b = CreateFrame("Button", nil, nb, "UIPanelButtonTemplate"); b:SetSize(wdt, 22); b:SetText(text)
		if b.SetMotionScriptsWhileDisabled then b:SetMotionScriptsWhileDisabled(true) end
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
		return b
	end
	d.compass = navButton(T.compass, 96); d.compass:SetPoint("LEFT", 1, 0)
	d.pin = navButton(T.pin, 96); d.pin:SetPoint("LEFT", d.compass, "RIGHT", 4, 0)
	-- "To: ..." on two lines at most; the whole text in a tooltip
	local nt = CreateFrame("Frame", nil, nb)
	nt:SetPoint("TOPLEFT", d.pin, "TOPRIGHT", 8, 2); nt:SetPoint("BOTTOMRIGHT", -4, 0)
	nt:EnableMouse(true)
	nt:SetScript("OnEnter", function(self) if d.navFull then tip(self, { d.navFull }) end end)
	nt:SetScript("OnLeave", function() GameTooltip:Hide() end)
	d.navText = label(nt, "", "GameFontHighlightSmall"); d.navText:SetAllPoints(); d.navText:SetJustifyV("MIDDLE")
	d.navText:SetWordWrap(true); if d.navText.SetMaxLines then d.navText:SetMaxLines(2) end
	d.compass:SetScript("OnClick", function()
		local N, t = nav(), d.target
		if not (N and t) then return end
		local ok, err
		if type(N.active) == "function" and N.active() == t.npc and type(N.stop) == "function" then ok, err = pcall(N.stop)
		elseif type(N.guide) == "function" then ok, err = pcall(N.guide, t.npc, t.info) end
		if ok == false then print("|cffb48cffProfitmancer|r: " .. tostring(err)) end
		updateNavBar()
	end)
	d.pin:SetScript("OnClick", function()
		local N, t = nav(), d.target
		if not (N and t and type(N.showOnMap) == "function") then return end
		local ok, err = pcall(N.showOnMap, t.npc, t.info)
		if not ok then print("|cffb48cffProfitmancer|r: " .. tostring(err)) end
	end)
	local function navTip(self, what)
		local N, t = nav(), d.target
		if not t then tip(self, { d.reason or T.rUnknown })
		elseif not N then tip(self, { T.soon })
		else tip(self, { what, T.target:format(tostring(t.npc.n or "?")) }) end
	end
	d.compass:SetScript("OnEnter", function(self) navTip(self, T.compassTip) end)
	d.pin:SetScript("OnEnter", function(self) navTip(self, T.pinTip) end)
	-- the guidance can end elsewhere (arrival, /pfm stop, right-click on the arrow): keep the button's text right
	local acc = 0
	w:SetScript("OnUpdate", function(_, el)
		acc = acc + el
		if acc < 0.5 then return end
		acc = 0
		local N = nav()
		local act = N and type(N.active) == "function" and N.active() or nil
		if act ~= ui.lastActive and cur.sel then updateNavBar() end
	end)
	for _, p in ipairs({ ib, d.name, d.sub, nb }) do d.parts[#d.parts + 1] = p end

	w:SetScript("OnShow", function()
		-- prices may have changed while closed (an AH scan): compute them again as rows are drawn
		for _, list in pairs(entries or {}) do for _, e in ipairs(list) do e.price = nil end end
		for _, t in ipairs(ui.tabs) do t.mine = profState(t.key).has end
		selectProf(cur.prof or DB().recProf)
	end)
	w:SetScript("OnHide", function() ui.search:ClearFocus() end)
	w:Hide()
end

-- The profession shown first: the one asked for, else the last one seen, else one of the character's
local function defaultProf()
	local saved = DB().recProf
	if saved and ALIAS[saved] then return saved end
	for _, k in ipairs(ORDER) do if profState(k).has then return k end end
	return "alch"
end
local function open(key)
	build()
	cur.prof = (key and ALIAS[key]) and key or (cur.prof or defaultProf())
	if win:IsShown() then selectProf(cur.prof) else win:Show() end
end

-- The profession of the open profession window, if it is one of the nine
local function openWindowProf(f)
	local name
	if f and f == _G.CraftFrame then
		-- the craft window (Enchanting, or a hunter's Beast Training): only its own skill line
		if GetCraftDisplaySkillLine then local ok, n = pcall(GetCraftDisplaySkillLine); if ok then name = n end end
		if not name and GetCraftSkillLine then local ok, n = pcall(GetCraftSkillLine, 1); if ok then name = n end end
		return profKey(name)
	end
	if f and f == _G.TradeSkillFrame and GetTradeSkillLine then
		local ok, n = pcall(GetTradeSkillLine); if ok and profKey(n) then return profKey(n) end
	end
	if C_TradeSkillUI and C_TradeSkillUI.GetBaseProfessionInfo then
		local ok, info = pcall(C_TradeSkillUI.GetBaseProfessionInfo)
		if ok and type(info) == "table" then name = info.professionName end
	end
	if not profKey(name) and GetTradeSkillLine then
		local ok, n = pcall(GetTradeSkillLine); if ok then name = n end
	end
	return profKey(name)
end

-- ——— "Recipes" tab under the profession window, before the "Export recipes" one ———
local profBtn = {}
local function addProfButton()
	for _, fname in ipairs({ "ProfessionsFrame", "TradeSkillFrame", "CraftFrame" }) do
		local f = _G[fname]
		local A = ProfitmancerAH
		if f and A and not profBtn[f] then
			local b = A.button(nil, "Interface\\Icons\\INV_Scroll_03", T.btn, T.btnTip, nil, function() open(openWindowProf(f)) end, f)
			profBtn[f] = b
			-- hidden while the option "recTabOff" is on (read each time the tabs are placed)
			A.profTab(f, 1, b, function() return DB().recTabOff and true or false end)
		end
	end
	for f in pairs(profBtn) do ProfitmancerAH.placeProf(f) end
end

local ev = CreateFrame("Frame")
for _, e in ipairs({ "GET_ITEM_INFO_RECEIVED", "ITEM_DATA_LOAD_RESULT", "TRADE_SKILL_SHOW", "CRAFT_SHOW", "TRADE_SKILL_LIST_UPDATE", "NEW_RECIPE_LEARNED", "SKILL_LINES_CHANGED" }) do pcall(ev.RegisterEvent, ev, e) end
local rescanTimer
ev:SetScript("OnEvent", function(_, e, id, success)
	-- ITEM_DATA_LOAD_RESULT: the answer to C_Item.RequestLoadItemDataByID, which may come without GET_ITEM_INFO_RECEIVED
	if e == "GET_ITEM_INFO_RECEIVED" or e == "ITEM_DATA_LOAD_RESULT" then
		if not id then return end
		if success == false then failed[id] = true end
		local w = watch[id]
		if not w then return end
		for x in pairs(w) do x.cats, x.tag, x.lname, x.price = nil, nil, nil, nil end
		if win and win:IsShown() then itemRefresh((w[DETAIL] or (cur.sel and w[cur.sel])) and true or false) end
		return
	end
	if e == "TRADE_SKILL_SHOW" or e == "CRAFT_SHOW" then C_Timer.After(0, function() pcall(addProfButton) end) end
	-- Character.lua saves the known recipes 2 s after the window changes: look again just after (one timer for a burst of events)
	if win and win:IsShown() and not rescanTimer then
		rescanTimer = true
		C_Timer.After(2.5, function() rescanTimer = nil; softRefresh("full", true) end)
	end
end)

ProfitmancerRecipes = {
	toggle = function(key)
		build()
		if win:IsShown() and not key then win:Hide() else open(key) end
	end,
	open = open,
	refreshButtons = function() pcall(addProfButton) end,
	-- the options changed (recScale, recTabOff, recHideOther): never builds the window or the index by itself
	applyOptions = function()
		local A = ProfitmancerAH
		if A and A.placeProf then for f in pairs(profBtn) do pcall(A.placeProf, f) end end
		if not win then return end
		win:SetScale(scaleOf())
		if win:IsShown() then refreshList(); drawDetail(true) end
	end,
}
-- the "Export recipes" button turned on or off in the options: move ours next to it
if ProfitmancerChar and ProfitmancerChar.refreshButtons and hooksecurefunc then
	hooksecurefunc(ProfitmancerChar, "refreshButtons", ProfitmancerRecipes.refreshButtons)
end
