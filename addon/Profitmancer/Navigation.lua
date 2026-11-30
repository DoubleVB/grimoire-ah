-- Profitmancer: guide the player to an NPC (direction arrow, like TomTom) and show it on the world map (a purple pin).
-- Used by Recipes.lua: ProfitmancerNav.guide(npc, info) and ProfitmancerNav.showOnMap(npc, info), with
-- npc = { n = name, a = area id, z = English zone name, x = 0-100, y = 0-100, f = "A"|"H"|"AH" } (from Sources.lua)
-- info = { id = npc id, recipe = recipe name, cost = price in copper }. ProfitmancerNav.stop() cancels (/pfm stop).
-- Options (ProfitmancerDB, nil = default, read live; ProfitmancerNav.applyOptions() applies them to a guidance in progress):
-- navScale (1, 0.6-1.8), navLock, navArrive (10, 3-50 yards), navPinOff, navTomTomOff, navTomTomArrow (TomTom's arrow
-- instead of ours, only when TomTom is loaded; navTomTomOff wins over it), navPos (arrow position, ProfitmancerNav.resetPosition()).
local FR = GetLocale() == "frFR"
local atan2 = math.atan2 or function(y, x) return math.atan(y, x) end
local pi, sqrt, abs, floor = math.pi, math.sqrt, math.abs, math.floor

-- The arrow: a client texture that points up when not rotated. ARROW_OFFSET (radians) corrects it if it does not.
local ARROW_TEX = "Interface\\Minimap\\MiniMap-QuestArrow"
local ARROW_OFFSET = 0
local PIN_TEX = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_3"
local ARRIVE = 10      -- default arrival distance, yards (the client's distance unit, "mètres" in the French client)
local TICK = 0.05      -- arrow refresh: 20 times a second
local SLOW_TICK = 0.25 -- when there is no arrow to turn (instance, other continent, TomTom's arrow...)
local PURPLE = { 0.71, 0.55, 1 }
local TAG = "|cffb48cffProfitmancer|r: "

local T = FR and {
	notFound = "zone « %s » introuvable sur la carte de ce client. %s : %s (%s).",
	noPos = "pas de position pour %s.",
	guiding = "guidage vers %s (%s). Clic droit sur la flèche ou /pfm stop pour l'arrêter.",
	arrived = "tu es arrivé : %s.", stopped = "guidage arrêté.",
	goTo = "Rejoins %s", instance = "En instance", noFacing = "Direction indisponible",
	dist = "%d m", far = "%.1f km",
	drag = "Glisser pour déplacer", right = "Clic droit : arrêter le guidage", rightPin = "Clic droit : retirer",
	price = "Prix : %s", recipe = "Recette : %s",
	combat = "en combat : la carte s'ouvrira à la fin du combat (le point est déjà posé).",
	noMap = "impossible d'ouvrir la carte du monde.",
} or {
	notFound = "zone \"%s\" not found on this client's map. %s: %s (%s).",
	noPos = "no position for %s.",
	guiding = "guiding you to %s (%s). Right-click the arrow or type /pfm stop to stop.",
	arrived = "you have arrived: %s.", stopped = "guidance stopped.",
	goTo = "Go to %s", instance = "In an instance", noFacing = "Direction unavailable",
	dist = "%d yd", far = "%.1f km",
	drag = "Drag to move", right = "Right-click: stop guiding", rightPin = "Right-click: remove",
	price = "Price: %s", recipe = "Recipe: %s",
	combat = "in combat: the map will open after the fight (the point is already set).",
	noMap = "can't open the world map.",
}

local function say(msg) print(TAG .. msg) end
-- options: read live from ProfitmancerDB (the SavedVariables table replaces the global after this file runs)
local function opt(k) local D = ProfitmancerDB; if type(D) == "table" then return D[k] end end
local function optNum(k, def, lo, hi)
	local v = tonumber(opt(k)) or def
	if v < lo then v = lo elseif v > hi then v = hi end
	return v
end
local function hasTomTom() local TT = TomTom; return type(TT) == "table" and type(TT.AddWaypoint) == "function" end
-- TomTom's arrow replaces ours only when TomTom is there and allowed to receive the point
local function useTTArrow() return (opt("navTomTomArrow") and not opt("navTomTomOff") and hasTomTom()) and true or false end
local function call(f, ...) if type(f) ~= "function" then return false end return pcall(f, ...) end
local function vec(x, y) if CreateVector2D then return CreateVector2D(x, y) end return { x = x, y = y, GetXY = function(v) return v.x, v.y end } end
local function xy(v)
	if type(v) ~= "table" and type(v) ~= "userdata" then return nil end
	if v.GetXY then local ok, a, b = pcall(v.GetXY, v); if ok and a and b then return a, b end end
	if v.x and v.y then return v.x, v.y end
end
local function money(c)
	local A = ProfitmancerAPI
	if c and A and A.money then local ok, s = pcall(A.money, c); if ok and s then return s end end
	return c and tostring(c) or nil
end
-- x, y in percent (0-100); values of 1 or less are read as fractions, like Recipes.lua does
local function pct(npc)
	local x, y = tonumber(npc.x), tonumber(npc.y)
	if x and y and x <= 1 and y <= 1 then x, y = x * 100, y * 100 end
	return x, y
end
local function coordText(npc) local x, y = pct(npc); return ("%.1f, %.1f"):format(x or 0, y or 0) end

-- ——— Zone name -> uiMapID (resolved at run time, cached) ———
local M = C_Map
local function mapInfo(id) if not (M and M.GetMapInfo) then return nil end local ok, i = pcall(M.GetMapInfo, id); return ok and type(i) == "table" and i or nil end
-- npc.m: the client's uiMapID when the data has it (used first); a / z: the zone, resolved by name as a fallback
local function knownMap(npc) local m = tonumber(npc.m); local i = m and mapInfo(m); return i and m or nil, i end
local function zoneName(npc)
	local _, mi = knownMap(npc)
	if mi and type(mi.name) == "string" and mi.name ~= "" then return mi.name end
	if npc.a and M and M.GetAreaInfo then
		local ok, n = pcall(M.GetAreaInfo, npc.a)
		if ok and type(n) == "string" and n ~= "" then return n end
	end
	return npc.z
end
local function norm(s) return type(s) == "string" and s:lower():gsub("[%s%p]", "") or nil end
-- world position of a map point (0-1): continent (instance) id, world vector
local function worldPos(mapID, x, y)
	if not (M and M.GetWorldPosFromMapPos) then return nil end
	local ok, cont, w = pcall(M.GetWorldPosFromMapPos, mapID, vec(x, y))
	if not ok or not cont then return nil end
	local wx, wy = xy(w)
	if not wx then return nil end
	return cont, wx, wy
end
-- preference between maps of the same name: zones first, dungeons last
local TYPE_RANK = { [3] = 1, [2] = 2, [5] = 3, [6] = 4, [4] = 5 }
local index, scanned -- norm(name) -> { mapID, ... }
local function addMap(id, name, mtype)
	local k = norm(name)
	if not (id and k and k ~= "") then return end
	local l = index[k]; if not l then l = {}; index[k] = l end
	for _, e in ipairs(l) do if e.id == id then return end end
	l[#l + 1] = { id = id, rank = TYPE_RANK[mtype or 0] or 6 }
	l.sorted = nil
end
local function buildIndex()
	index = {}
	if not M then return end
	-- the roots: Azeroth, the cosmic map, and the top of the player's own map
	local roots, seen = { 947, 946 }, {}
	local cur = M.GetBestMapForUnit and select(2, pcall(M.GetBestMapForUnit, "player"))
	local guard = 0
	while type(cur) == "number" and cur > 0 and guard < 20 do
		guard = guard + 1
		local i = mapInfo(cur); if not i then break end
		if not i.parentMapID or i.parentMapID == 0 then roots[#roots + 1] = cur; break end
		cur = i.parentMapID
	end
	for _, r in ipairs(roots) do
		if not seen[r] then
			seen[r] = true
			local ri = mapInfo(r); if ri then addMap(r, ri.name, ri.mapType) end
			if M.GetMapChildrenInfo then
				local ok, kids = pcall(M.GetMapChildrenInfo, r, nil, true)
				if ok and type(kids) == "table" then for _, k in ipairs(kids) do if type(k) == "table" then addMap(k.mapID, k.name, k.mapType) end end end
			end
		end
	end
end
-- every map id the client knows (new zones may sit outside the standard tree): done once, only when needed
local function scanAll()
	scanned = true
	for id = 1, 4000 do local i = mapInfo(id); if i then addMap(id, i.name, i.mapType) end end
end
local function byRank(a, b) if a.rank ~= b.rank then return a.rank < b.rank end return a.id < b.id end
local function pick(name)
	local l = index[norm(name) or ""]
	if not l then return nil end
	if not l.sorted then table.sort(l, byRank); l.sorted = true end
	for _, e in ipairs(l) do if worldPos(e.id, 0.5, 0.5) then return e.id end end
end
local cache = {}
local function resolveMap(npc)
	local m = knownMap(npc)
	if m then return m end
	local key = npc.a or npc.z
	if not key then return nil end
	if cache[key] ~= nil then return cache[key] or nil end
	if not index then buildIndex() end
	local names = { zoneName(npc) }
	if npc.z and npc.z ~= names[1] then names[2] = npc.z end
	local id
	for _, n in ipairs(names) do id = pick(n); if id then break end end
	if not id and not scanned then
		scanAll()
		for _, n in ipairs(names) do id = pick(n); if id then break end end
	end
	cache[key] = id or false
	return id
end
local function parentMap(id) local i = mapInfo(id); return i and i.parentMapID and i.parentMapID > 0 and i.parentMapID or nil end

-- ——— The target ———
-- tgt = { npc, info, map, zone, x, y (0-1), cont, wx, wy, ex, ey, sx, sy (unit east / south world vectors), tt (TomTom uid) }
local tgt
local function setTarget(npc, info)
	if type(npc) ~= "table" then return nil end
	local x, y = pct(npc)
	local zone = zoneName(npc) or (npc.m and ("#" .. tostring(npc.m))) or "?"
	if not (x and y) then say(T.noPos:format(tostring(npc.n or "?"))); return nil end
	local map = resolveMap(npc)
	if not map then say(T.notFound:format(zone, tostring(npc.n or "?"), zone, coordText(npc))); return nil end
	local t = { npc = npc, info = type(info) == "table" and info or {}, map = map, zone = zone, x = x / 100, y = y / 100 }
	local c0, ax, ay = worldPos(map, 0, 0)
	local c1, bx, by = worldPos(map, 1, 0)
	local c2, cx, cy = worldPos(map, 0, 1)
	local cont, wx, wy = worldPos(map, t.x, t.y)
	if cont and c0 and c1 and c2 then
		local ex, ey, sx, sy = bx - ax, by - ay, cx - ax, cy - ay
		local le, ls = sqrt(ex * ex + ey * ey), sqrt(sx * sx + sy * sy)
		if le > 0 and ls > 0 then
			t.cont, t.wx, t.wy = cont, wx, wy
			t.ex, t.ey, t.sx, t.sy = ex / le, ey / le, sx / ls, sy / ls
		end
	end
	return t
end

-- Direction from the player to the target: angle for SetRotation (counter-clockwise, 0 = straight ahead), distance
local function normAngle(a)
	a = a % (2 * pi)
	if a > pi then a = a - 2 * pi end
	return a
end
local function bearing(t, px, py)
	local dx, dy = t.wx - px, t.wy - py
	local east = dx * t.ex + dy * t.ey
	local south = dx * t.sx + dy * t.sy
	return atan2(-east, -south), sqrt(dx * dx + dy * dy) -- counter-clockwise from north, like GetPlayerFacing
end
-- green straight ahead, yellow on the side, red behind
local function arrowColor(rel)
	local k = abs(rel) / pi
	return math.min(1, 2 * k), math.min(1, 2 * (1 - k)), 0
end
local function distText(d)
	if d >= 10000 then return T.far:format(d / 1000 * 0.9144) end
	return T.dist:format(floor(d + 0.5))
end

-- ——— TomTom ———
local function ttAdd(t, crazy)
	if not hasTomTom() then return end
	local TT = TomTom
	local ok, uid = pcall(TT.AddWaypoint, TT, t.map, t.x, t.y, {
		title = tostring(t.npc.n or "?") .. (t.info.recipe and (" (" .. tostring(t.info.recipe) .. ")") or ""),
		persistent = false, minimap = true, world = true, crazy = crazy and true or false, from = "Profitmancer",
	})
	if ok and uid then t.tt, t.ttCrazy = uid, crazy and true or false end
end
local function ttRemove(t)
	if not (t and t.tt) then return end
	local TT = TomTom
	if type(TT) == "table" and type(TT.RemoveWaypoint) == "function" then pcall(TT.RemoveWaypoint, TT, t.tt) end
	t.tt, t.ttCrazy = nil, nil
end
-- puts the guided target's TomTom point in the state the options ask for (only touches TomTom when it changes)
local function ttSync(t)
	local crazy = useTTArrow()
	local want = crazy or (not opt("navTomTomOff") and hasTomTom())
	if t.tt and (not want or t.ttCrazy ~= crazy) then ttRemove(t) end
	if want and not t.tt then ttAdd(t, crazy) end
end

-- ——— The world map pin ———
-- pinT: the target pinned; pinMine: the pin was put by a click on "show on map" (kept when navPinOff is set)
local pin, pinT, pinMine, pinDriver, mapHooked, refreshPin
local function driverOn(on) if pinDriver then if on then pinDriver:Show() else pinDriver:Hide() end end end
local function canvasOf()
	local W = WorldMapFrame
	if not W then return nil end
	if W.GetCanvas then local ok, c = pcall(W.GetCanvas, W); if ok and c then return c end end
	return WorldMapButton or W
end
local function shownMapID()
	local W = WorldMapFrame
	if not (W and W.GetMapID) then return nil end
	local ok, id = pcall(W.GetMapID, W)
	return ok and id or nil
end
local function showPinTip(self)
	local t = pinT
	if not t then return end
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	GameTooltip:AddLine(tostring(t.npc.n or "?"), PURPLE[1], PURPLE[2], PURPLE[3])
	if t.info.recipe then GameTooltip:AddLine(T.recipe:format(tostring(t.info.recipe)), 1, 1, 1, true) end
	local m = money(t.info.cost)
	if m then GameTooltip:AddLine(T.price:format(m), 1, 1, 1) end
	GameTooltip:AddLine(t.zone .. " (" .. coordText(t.npc) .. ")", 0.8, 0.8, 0.8)
	GameTooltip:AddLine(T.rightPin, 0.5, 0.5, 0.5)
	GameTooltip:Show()
end
local function makePin()
	local c = canvasOf()
	if not c then return nil end
	if pin then
		if pin:GetParent() ~= c then pin:SetParent(c) end
		return pin
	end
	pin = CreateFrame("Button", nil, c)
	pin:SetSize(20, 20)
	pin:RegisterForClicks("RightButtonUp")
	local tex = pin:CreateTexture(nil, "OVERLAY")
	tex:SetAllPoints()
	tex:SetTexture(PIN_TEX)
	if tex.SetDesaturated then tex:SetDesaturated(true) end
	tex:SetVertexColor(PURPLE[1], PURPLE[2], PURPLE[3])
	pin.tex = tex
	pin:SetScript("OnEnter", showPinTip)
	pin:SetScript("OnLeave", function() GameTooltip:Hide() end)
	pin:SetScript("OnClick", function() pinT, pinMine = nil, nil; pin:Hide(); driverOn(false); GameTooltip:Hide() end)
	pin:Hide()
	-- follows the map shown (hooks only, no Blizzard function replaced), and the zoom while the map is open;
	-- the driver only runs while the map is open and a point is pinned
	local driver = CreateFrame("Frame", nil, WorldMapFrame)
	pinDriver = driver
	local acc, lastMap, lastScale = 0, nil, nil
	driver:SetScript("OnUpdate", function(_, el)
		acc = acc + el
		if acc < 0.1 then return end
		acc = 0
		local W = WorldMapFrame
		local s = W and W.GetCanvasScale and select(2, pcall(W.GetCanvasScale, W))
		local m = shownMapID()
		if m ~= lastMap or s ~= lastScale then lastMap, lastScale = m, s; refreshPin() end
	end)
	if not mapHooked and hooksecurefunc and WorldMapFrame then
		mapHooked = true
		if WorldMapFrame.OnMapChanged then pcall(hooksecurefunc, WorldMapFrame, "OnMapChanged", function() refreshPin() end) end
		pcall(WorldMapFrame.HookScript, WorldMapFrame, "OnShow", function() refreshPin() end)
	end
	return pin
end
-- position of the target on the map shown: its own zone, or a continent / zone map that contains it
local function posOn(t, shown)
	if shown == t.map then return t.x, t.y end
	local p, guard = parentMap(t.map), 0
	while p and guard < 10 do
		guard = guard + 1
		local i = mapInfo(p)
		if not i or (i.mapType and i.mapType < 2) then return nil end -- not on the world or cosmic map
		if p == shown then
			if not (M and M.GetMapRectOnMap) then return nil end
			local ok, minX, maxX, minY, maxY = pcall(M.GetMapRectOnMap, t.map, shown)
			if not (ok and minX and maxX and minY and maxY) or maxX <= minX or maxY <= minY then return nil end
			return minX + (maxX - minX) * t.x, minY + (maxY - minY) * t.y
		end
		p = parentMap(p)
	end
end
refreshPin = function()
	if not pin then return end
	local t, c = pinT, canvasOf()
	local shown = shownMapID()
	local px, py
	if t and c and shown then px, py = posOn(t, shown) end
	if not px then pin:Hide(); return end
	local W = WorldMapFrame
	local s = 1
	if W and W.GetCanvasScale then local ok, v = pcall(W.GetCanvasScale, W); if ok and type(v) == "number" and v > 0 then s = v end end
	pin:SetScale(1 / s)
	pin:SetFrameLevel((c:GetFrameLevel() or 0) + 100)
	pin:ClearAllPoints()
	pin:SetPoint("CENTER", c, "TOPLEFT", (c:GetWidth() * px) * s, -(c:GetHeight() * py) * s)
	pin:Show()
end
local function loadMap()
	if WorldMapFrame then return true end
	local load = (C_AddOns and C_AddOns.LoadAddOn) or LoadAddOn
	call(load, "Blizzard_WorldMap")
	return WorldMapFrame ~= nil
end
local function setPin(t, mine)
	pinT, pinMine = t, t and mine and true or nil
	if t and loadMap() then makePin() end
	driverOn(t ~= nil)
	if refreshPin then refreshPin() end
end

local pendingOpen
local function openMap(t)
	if InCombatLockdown and InCombatLockdown() then pendingOpen = t; say(T.combat); return end
	if not loadMap() then say(T.noMap); return end
	local W = WorldMapFrame
	if not W:IsShown() then
		local ok = call(ShowUIPanel, W)
		if not ok or not W:IsShown() then call(ToggleWorldMap) end
	end
	if W.SetMapID then
		pcall(W.SetMapID, W, t.map)
		-- the map may reset to the player's zone on the next frame when it was just opened
		if C_Timer and C_Timer.After then C_Timer.After(0, function() if pinT == t and W:IsShown() and shownMapID() ~= t.map then pcall(W.SetMapID, W, t.map) end end) end
	end
	refreshPin()
end

-- ——— The arrow ———
local arrow, guideT
local function arrowScale() return optNum("navScale", 1, 0.6, 1.8) end
-- navPos = { point, relativePoint, x, y, scale }: the offsets are in the arrow's own scale, so they are converted
-- when the scale changes (entries saved without a scale were saved at scale 1)
local function saveArrowPos()
	if not arrow then return end
	local p, _, rp, x, y = arrow:GetPoint(1)
	if type(ProfitmancerDB) == "table" and p then ProfitmancerDB.navPos = { p, rp, x, y, arrowScale() } end
end
local function placeArrow(f)
	local s = arrowScale()
	f:SetScale(s)
	f:ClearAllPoints()
	local pos = opt("navPos")
	if type(pos) == "table" and type(pos[1]) == "string" then
		local k = (tonumber(pos[5]) or 1) / s
		f:SetPoint(pos[1], UIParent, pos[2] or pos[1], (tonumber(pos[3]) or 0) * k, (tonumber(pos[4]) or 0) * k)
	else f:SetPoint("CENTER", UIParent, "CENTER", 0, 180 / s) end
end
local stop
local function makeArrow()
	if arrow then return arrow end
	local f = CreateFrame("Button", "ProfitmancerNavArrow", UIParent)
	f:SetSize(64, 64)
	f:SetFrameStrata("MEDIUM")
	f:SetClampedToScreen(true)
	f:SetMovable(true)
	-- the position is ours (navPos): keep the client's layout cache out of it
	if f.SetDontSavePosition then pcall(f.SetDontSavePosition, f, true) end
	f:EnableMouse(true)
	f:RegisterForDrag("LeftButton")
	f:RegisterForClicks("RightButtonUp")
	placeArrow(f)
	local tex = f:CreateTexture(nil, "ARTWORK")
	tex:SetSize(48, 48)
	tex:SetPoint("CENTER")
	tex:SetTexture(ARROW_TEX)
	if tex.SetDesaturated then tex:SetDesaturated(true) end
	f.tex = tex
	f.name = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	f.name:SetPoint("TOP", f, "BOTTOM", 0, 2)
	f.name:SetTextColor(PURPLE[1], PURPLE[2], PURPLE[3])
	f.info = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	f.info:SetPoint("TOP", f.name, "BOTTOM", 0, -2)
	f:SetScript("OnDragStart", function(self) if not opt("navLock") then self.moving = true; self:StartMoving() end end)
	f:SetScript("OnDragStop", function(self)
		if not self.moving then return end
		self.moving = nil
		self:StopMovingOrSizing()
		if self.SetUserPlaced then pcall(self.SetUserPlaced, self, false) end
		saveArrowPos()
	end)
	f:SetScript("OnClick", function() if stop then stop() end end)
	f:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine("Profitmancer", PURPLE[1], PURPLE[2], PURPLE[3])
		if guideT and guideT.info.recipe then GameTooltip:AddLine(T.recipe:format(tostring(guideT.info.recipe)), 1, 1, 1, true) end
		if not opt("navLock") then GameTooltip:AddLine(T.drag, 0.8, 0.8, 0.8) end
		GameTooltip:AddLine(T.right, 0.8, 0.8, 0.8)
		GameTooltip:Show()
	end)
	f:SetScript("OnLeave", function() GameTooltip:Hide() end)
	f:Hide()
	arrow = f
	return f
end

-- One refresh of the guidance. f = our arrow, or nil when TomTom's arrow is used (only the arrival is followed then).
-- Returns the state (for the tests): "none", "arrived", "instance", "nopos", "other", "nofacing", "arrow"
local function playerWorld()
	if not (M and M.GetBestMapForUnit and M.GetPlayerMapPosition) then return nil end
	local ok, map = pcall(M.GetBestMapForUnit, "player")
	if not ok or not map then return nil end
	local ok2, p = pcall(M.GetPlayerMapPosition, map, "player")
	if not ok2 or not p then return nil end
	local x, y = xy(p)
	if not x or (x == 0 and y == 0) then return nil end
	return worldPos(map, x, y)
end
local function textOnly(f, s) if f then f.tex:Hide(); f.info:SetText(s) end end
local function update(f)
	local t = guideT
	if not t then if f then f:Hide() end return "none" end
	local head = t.zone
	if f then f.name:SetText(tostring(t.npc.n or "?")) end
	if IsInInstance and IsInInstance() then
		textOnly(f, head .. " (" .. coordText(t.npc) .. ")\n|cff9e9e9e" .. T.instance .. "|r")
		return "instance"
	end
	local pc, px, py = playerWorld()
	if not (pc and t.cont) then
		textOnly(f, head .. " (" .. coordText(t.npc) .. ")")
		return "nopos"
	end
	if pc ~= t.cont then
		textOnly(f, T.goTo:format(head))
		return "other"
	end
	local b, d = bearing(t, px, py)
	if d <= optNum("navArrive", ARRIVE, 3, 50) then
		say(T.arrived:format(tostring(t.npc.n or "?")))
		stop(true)
		return "arrived"
	end
	if not f then return "tomtom", nil, d end
	local facing = GetPlayerFacing and GetPlayerFacing()
	if type(facing) ~= "number" then
		textOnly(f, head .. "  ·  " .. distText(d) .. "\n|cff9e9e9e" .. T.noFacing .. "|r")
		return "nofacing"
	end
	local rel = normAngle(b - facing)
	f.tex:SetRotation(rel + ARROW_OFFSET)
	f.tex:SetVertexColor(arrowColor(rel))
	f.tex:Show()
	f.info:SetText(head .. "  ·  " .. distText(d))
	return "arrow", rel, d
end
-- The ticker: a frame of its own (no parent), so the arrival is still followed when our arrow is hidden (TomTom's arrow,
-- Alt+Z). Its OnUpdate runs only while something is guided; a slower pace when there is no arrow to turn.
local ticker = CreateFrame("Frame")
local ownArrow -- false while TomTom's arrow is used
local function startUpdates()
	local acc, wait = 0, 0
	ticker:SetScript("OnUpdate", function(_, el)
		acc = acc + el
		if acc < wait then return end
		acc = 0
		local st = update(ownArrow and arrow or nil)
		wait = st == "arrow" and TICK or SLOW_TICK
	end)
end
-- our arrow or TomTom's, as the options say
local function showArrow()
	ownArrow = not useTTArrow()
	if ownArrow then
		local f = makeArrow()
		placeArrow(f)
		f:Show()
	elseif arrow then arrow:Hide() end
end

stop = function(silent)
	local was = guideT or pinT
	if guideT then ttRemove(guideT) end
	guideT, pendingOpen = nil, nil
	ticker:SetScript("OnUpdate", nil)
	if arrow then
		if arrow.moving then arrow.moving = nil; arrow:StopMovingOrSizing(); saveArrowPos() end
		arrow:Hide()
	end
	setPin(nil)
	if was and not silent then say(T.stopped) end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:RegisterEvent("ADDON_LOADED")
ev:SetScript("OnEvent", function(_, e, name)
	if e == "PLAYER_REGEN_ENABLED" then
		local t = pendingOpen
		pendingOpen = nil
		if t and t == pinT then openMap(t) end
	elseif e == "ADDON_LOADED" and name == "Blizzard_WorldMap" and pinT then
		makePin(); driverOn(true); refreshPin()
	end
end)

ProfitmancerNav = {
	guide = function(npc, info)
		local t = setTarget(npc, info)
		if not t then return end
		if guideT then ttRemove(guideT) end
		guideT = t
		if not opt("navPinOff") then setPin(t)
		else
			t.pinOff = true -- so that turning the option back on pins this guidance
			if pinT and not pinMine then setPin(nil) end -- an older guidance's pin; a pin asked by a click stays
		end
		ttSync(t)
		showArrow()
		update(ownArrow and arrow or nil)
		if guideT == t then
			startUpdates()
			say(T.guiding:format(tostring(npc.n or "?"), t.zone .. " " .. coordText(npc)))
		end
	end,
	-- asked by a click: the pin is set even with navPinOff
	showOnMap = function(npc, info)
		local t = setTarget(npc, info)
		if not t then return end
		if guideT and guideT.npc == npc then t = guideT end
		setPin(t, true)
		openMap(t)
	end,
	stop = function() stop(false) end,
	-- the NPC the arrow points to (nil when no guidance), for Recipes.lua's Compass / Stop button
	active = function() return guideT and guideT.npc or nil end,
	-- applies the options now, also to a guidance in progress (scale, pin, TomTom point, which arrow)
	applyOptions = function()
		if arrow then placeArrow(arrow) end
		local t = guideT
		if not t then return end
		if opt("navPinOff") then
			if pinT == t and not pinMine then setPin(nil); t.pinOff = true end
		elseif t.pinOff then
			t.pinOff = nil
			if not pinT then setPin(t) end
		end
		ttSync(t)
		showArrow()
		update(ownArrow and arrow or nil)
	end,
	-- puts the arrow back at its default place
	resetPosition = function()
		if type(ProfitmancerDB) == "table" then ProfitmancerDB.navPos = nil end
		if arrow then placeArrow(arrow) end
	end,
	-- for the tests
	_ = { bearing = bearing, normAngle = normAngle, arrowColor = arrowColor, update = update, resolveMap = resolveMap, posOn = posOn, setTarget = setTarget, ticker = ticker },
}
