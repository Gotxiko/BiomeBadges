-- Biome badges sit beside the minimap's day / night badge (MinimapCluster.DielFrame) and follow it
-- down the minimap's edge (a square minimap's too: see SquareOffset). Weather badges mirror them on
-- the left side. In Edit Mode either row can be unlocked from the minimap and placed anywhere, as a
-- straight line growing right, left, down or up.
local _, ns = ...

local L, Readable = ns.L, ns.Readable

local ZONE_TYPES = {}
for i, key in ipairs({ "grassland", "wasteland", "haunted", "swamp", "mountain", "snowy", "desert", "city", "underground", "volcanic" }) do
    ZONE_TYPES[i] = { key = key, name = L.zoneNames[key] or key, order = i }
end

-- Enum.WeatherType name -> badge
local WEATHER_KINDS = {
    Rain        = { key = "rain" },
    Snow        = { key = "snow" },
    Sandstorm   = { key = "sandstorm" },
    Miscellaneous = { key = "other" },
}

-- Candidates in order, "atlas:<name>" or a file path; the first one the client has is used, so a
-- missing file never shows as a green square.
local GI = "Interface\\Icons\\"
local ART = {
    grassland   = { GI .. "INV_Misc_Flower_02", GI .. "Spell_Nature_Regeneration" },
    wasteland   = { GI .. "INV_Misc_Bone_01", GI .. "Ability_Hunter_Pathfinding" },
    haunted     = { GI .. "Spell_Shadow_Haunting", GI .. "Spell_Shadow_GatherShadows", GI .. "Spell_Shadow_RaiseDead" },
    swamp       = { GI .. "Spell_Nature_AbolishMagic", GI .. "INV_Misc_Herb_11" },
    mountain    = { GI .. "INV_Stone_15", GI .. "Spell_Nature_EarthBindTotem" },
    snowy       = { GI .. "Spell_Frost_FrostNova", GI .. "Spell_Frost_IceStorm" },
    desert      = { GI .. "Spell_Nature_Cyclone", GI .. "INV_Misc_Dust_01" },
    city        = {
        Alliance = { GI .. "INV_Misc_Tournaments_Banner_Human", GI .. "INV_BannerPVP_02", GI .. "Ability_Warrior_DefensiveStance" },
        Horde    = { GI .. "INV_Misc_Tournaments_Banner_Orc", GI .. "INV_BannerPVP_01", GI .. "Ability_Warrior_DefensiveStance" },
        Neutral  = { GI .. "Ability_Warrior_DefensiveStance", GI .. "INV_Misc_Map_01" },
    },
    underground = { GI .. "Spell_Nature_Earthquake", GI .. "INV_Pick_02" },
    volcanic    = { GI .. "Spell_Fire_Volcano", GI .. "Spell_Fire_Fire" },
    rain        = { GI .. "Spell_Nature_Rain", GI .. "Spell_Nature_CallStorm", GI .. "Spell_Nature_StormReach" },
    snow        = { GI .. "Spell_Frost_IceStorm", GI .. "Spell_Frost_FrostShock" },
    sandstorm   = { GI .. "Spell_Nature_Cyclone", GI .. "Ability_Druid_Cyclone" },
    other       = { GI .. "Spell_Frost_ArcticWinds", GI .. "Spell_Nature_Cyclone" },
    _any        = { GI .. "INV_Misc_Map_01", GI .. "INV_Misc_QuestionMark" },
}

local function ForFaction(list)
    if type(list) ~= "table" or list[1] or not (list.Alliance or list.Horde) then return list end
    return list[UnitFactionGroup("player")] or list.Neutral
end

local resolved = {}
local function Art(list)
    list = ForFaction(list)
    if not list then return nil end
    if resolved[list] ~= nil then return resolved[list] or nil end
    local pick = false
    for _, a in ipairs(list) do
        local atlas = a:match("^atlas:(.+)$")
        local found
        if atlas then found = C_Texture.GetAtlasInfo(atlas) ~= nil else found = GetFileIDFromPath(a) ~= nil end
        if found then pick = a break end
    end
    resolved[list] = pick
    return pick or nil
end

local function SetArt(tex, a)
    local atlas = type(a) == "string" and a:match("^atlas:(.+)$")
    if atlas then tex:SetAtlas(atlas) else tex:SetTexture(a) end
end

local function HereNames()
    local out = {}
    for _, n in ipairs({ GetZoneText(), GetSubZoneText() }) do
        if type(n) == "string" and n ~= "" and Readable(n) then out[#out + 1] = n end
    end
    return out
end

local function AreaName(id)
    local name = C_Map.GetAreaInfo(id)
    if type(name) == "string" and name ~= "" and Readable(name) then return name end
end

-- lowercased place name -> { [kind] = true }, indexed by the English name and by the client's own
-- names for the place's area IDs
local zoneIndex
local function ZoneData(name)
    if not zoneIndex then
        zoneIndex = {}
        local ids = ns.ZONE_AREA_IDS or {}
        for _, row in ipairs(ns.ZONE_DATA or {}) do
            local set = {}
            for i = 2, #row do set[row[i]] = true end
            zoneIndex[row[1]:lower()] = set
            for _, id in ipairs(ids[row[1]] or {}) do
                local n = AreaName(id)
                if n then zoneIndex[n:lower()] = set end
            end
        end
    end
    return zoneIndex[name:lower()]
end

-- A listed subzone takes precedence over its zone.
local function HereSet()
    local here = HereNames()
    for i = #here, 1, -1 do
        local d = ZoneData(here[i])
        if d then return d end
    end
end

local function ZoneIs(key)
    local d = HereSet()
    return d ~= nil and d[key] == true
end
BiomeBadges.ZoneIs = ZoneIs

local function HereKinds()
    local out = {}
    local d = HereSet()
    if not d then return out end
    for _, z in ipairs(ZONE_TYPES) do
        if d[z.key] then out[#out + 1] = z end
    end
    return out
end

local function ZoneKind(key)
    for _, z in ipairs(ZONE_TYPES) do
        if z.key == key then return z end
    end
end

local function WeatherKind(key)
    for _, w in pairs(WEATHER_KINDS) do
        if w.key == key then
            w.artPath = w.artPath or Art(ART[w.key]) or Art(ART._any)
            w.name = w.name or L.weatherNames[w.key] or w.key
            return w
        end
    end
end

local function CurrentWeather()
    if not (C_Weather and C_Weather.GetCurrentWeather and Enum.WeatherType) then return nil end
    local ok, w = pcall(C_Weather.GetCurrentWeather)
    if not ok or type(w) ~= "table" or not Readable(w.type) then return nil end
    for name, entry in pairs(WEATHER_KINDS) do
        if Enum.WeatherType[name] == w.type then return WeatherKind(entry.key) end
    end
end

local CYCLE_BORDER, CYCLE_DAY = "UI-HUD-Minimap-Frame-Cycle", "UI-HUD-Minimap-DayCycle"
local DEFAULT_GAP = 2

local function ShowBadge(self)
    if not self.kind then return end
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText(self.kind.name or self.kind.key, 1, 0.82, 0)
    GameTooltip:Show()
end

local function BuildBadge(parent, key, name)
    local f = CreateFrame("Frame", name and (name .. key) or nil, parent)
    f.ignoreInLayout = true
    local b = C_Texture.GetAtlasInfo(CYCLE_BORDER)
    local w, h = b and b.width or 32, b and b.height or 32
    f:SetSize(w, h)
    local d = C_Texture.GetAtlasInfo(CYCLE_DAY)
    local inner = d and d.width or (w - 8)
    f.Icon = f:CreateTexture(nil, "BACKGROUND")
    f.Icon:SetSize(inner, inner)
    f.Icon:SetPoint("CENTER")
    local mask = f:CreateMaskTexture()
    mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(f.Icon)
    f.Icon:AddMaskTexture(mask)
    f.Border = f:CreateTexture(nil, "OVERLAY", nil, 1)
    f.Border:SetAllPoints()
    f.Border:SetAtlas(CYCLE_BORDER)
    f:EnableMouse(true)
    f:SetScript("OnEnter", ShowBadge)
    f:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return f
end

local atan2 = math.atan2 or math.atan

-- distance along the circle from the day / night badge's centre to badge i
local function BadgeDist(i, size, base, margin, gap)
    base, margin, gap = base or size, margin or DEFAULT_GAP, gap or DEFAULT_GAP
    return base / 2 + margin + size / 2 + (i - 1) * (size + gap)
end

-- offset of badge i from a badge at (rx, ry) relative to a circle's centre, walking downward along it
local function CircleOffset(rx, ry, i, size, base, margin, gap)
    local d = BadgeDist(i, size, base, margin, gap)
    local r = math.sqrt(rx * rx + ry * ry)
    if r <= size then return 0, -d end
    local a = atan2(ry, rx) + (rx >= 0 and -1 or 1) * d / r
    return r * math.cos(a) - rx, r * math.sin(a) - ry
end

-- A square minimap: the badges walk a rectangle around the map's centre with half sizes hx, hy, from
-- the badge at (rx, ry) (its nearest spot on the rectangle). onLine: the rectangle is already the line
-- to sit on (a border's); otherwise it is grown by however far that badge stands past it, so the badge
-- sits on it. The walk heads for the middle of the badge's side edge: up the side from a bottom
-- corner (clear of anything along the map's bottom), down it from a top one.
local function SquareOffset(rx, ry, hx, hy, i, size, base, margin, gap, onLine)
    local d = BadgeDist(i, size, base, margin, gap)
    if not onLine then
        local out = math.max(math.abs(rx) - hx, math.abs(ry) - hy)
        hx, hy = hx + out, hy + out
    end
    if hx <= 0 or hy <= 0 then return 0, -d end
    local P = 4 * (hx + hy)
    -- perimeter position t, counterclockwise from the bottom-right corner
    local function At(t)
        t = t % P
        if t < 2 * hy then return hx, -hy + t end
        t = t - 2 * hy
        if t < 2 * hx then return hx - t, hy end
        t = t - 2 * hx
        if t < 2 * hy then return -hx, hy - t end
        return -hx + (t - 2 * hy), -hy
    end
    local function T(x, y)
        x, y = math.max(-hx, math.min(hx, x)), math.max(-hy, math.min(hy, y))
        if hx - math.abs(x) <= hy - math.abs(y) then
            if x >= 0 then return y + hy end
            return 2 * hy + 2 * hx + (hy - y)
        end
        if y >= 0 then return 2 * hy + (hx - x) end
        return 4 * hy + 2 * hx + (x + hx)
    end
    local t = T(rx, ry)
    local side = rx >= 0 and 1 or -1
    local toward = (T(side * hx, 0) - t) % P
    local dir
    if toward < 0.5 or toward > P - 0.5 then
        dir = -side -- already at the side's middle: keep going down
    else
        dir = toward <= P / 2 and 1 or -1
    end
    local x, y = At(t + dir * d)
    return x - rx, y - ry
end

local MinimapIsSquare = ns.MinimapIsSquare

-- FlareUI's square map: its map frame (the terrain can sit off its centre, moved by a node addon's
-- scan) and how far in from that frame's edge its border line runs
local function FlareSquare()
    local mm = type(FlareUI) == "table" and type(FlareUI.modules) == "table" and FlareUI.modules.Minimap
    local art = type(mm) == "table" and mm.Frame
    if not (art and art.GetCenter and art:IsVisible()) then return nil end
    local ok, spec = pcall(mm.SquareBorder)
    local inset = ok and type(spec) == "table" and tonumber(spec.eye) or 3
    return art, inset
end

-- the square map's centre and half sizes in screen pixels, and the border line's inset (nil: none
-- known, the badges then keep to the day / night badge's own line); nil for a round map
local function SquareBox()
    if not MinimapIsSquare() then return nil end
    local art, inset = FlareSquare()
    art = art or Minimap
    local cx, cy = art:GetCenter()
    local w, h = art:GetSize()
    if not (cx and w and w > 0) then return nil end
    local s = art:GetEffectiveScale()
    return cx * s, cy * s, w / 2 * s, h / 2 * s, inset and inset * s
end

-- the map's centre in screen pixels
local function MapCenter()
    local cx, cy, hx, hy, inset = SquareBox()
    if cx then return cx, cy, hx, hy, inset end
    local mx, my = Minimap:GetCenter()
    if not mx then return nil end
    local ms = Minimap:GetEffectiveScale()
    return mx * ms, my * ms
end

local function MinimapOffset(frame, i, size, base, margin, gap)
    local es = frame:GetEffectiveScale()
    local dx, dy = frame:GetCenter()
    local cx, cy, hx, hy, inset = MapCenter()
    if not (dx and cx) then return 0, -BadgeDist(i, size, base, margin, gap) end
    local rx, ry = (dx * es - cx) / es, (dy * es - cy) / es
    if hx then
        if inset then hx, hy = hx - inset, hy - inset end
        return SquareOffset(rx, ry, hx / es, hy / es, i, size, base, margin, gap, inset ~= nil)
    end
    return CircleOffset(rx, ry, i, size, base, margin, gap)
end

-- 1 when frame sits right of the map's centre, -1 left of it: the side its badges slide in from
local function SideOf(frame)
    local dx = frame:GetCenter()
    local cx = MapCenter()
    if not (dx and cx) then return 1 end
    return dx * frame:GetEffectiveScale() >= cx and 1 or -1
end

-- on a square minimap the biome badges keep at least this far from the day / night badge in its
-- corner; the margin setting adds to it
local SQUARE_BIOME_ROOM = 16

local function Spacing(prefix)
    local margin = tonumber(ns.Get(prefix .. "Margin")) or DEFAULT_GAP
    if prefix == "biome" and MinimapIsSquare() then margin = margin + SQUARE_BIOME_ROOM end
    return margin, tonumber(ns.Get(prefix .. "Gap")) or DEFAULT_GAP
end

local SLIDE, OUT, IN = 14, 0.2, 0.3
local SLIDE_DIRS = { RIGHT = { 1, 0 }, LEFT = { -1, 0 }, UP = { 0, 1 }, DOWN = { 0, -1 }, NONE = { 0, 0 } }

local function Place(f, dx, dy, alpha)
    f.dx, f.dy = dx, dy
    local sc = f:GetScale() -- SetPoint offsets are in the frame's own scaled units
    f:ClearAllPoints()
    f:SetPoint("CENTER", f:GetParent(), "CENTER", ((f.ox or 0) + dx) / sc, ((f.oy or 0) + dy) / sc)
    f:SetAlpha(alpha)
end

-- A row of badges on row.parent. offset(i, size, base) gives badge i's position. On row:Set(kinds),
-- kept badges glide to their new spot, removed ones fade and slide out, then new ones fade and slide in.
-- row:Set(kinds, true) replays it: every badge slides out, then back in.
-- row.animate false: they just appear and go. row.slide: the way they slide, a SLIDE_DIRS key ("NONE":
-- fade only) or "AUTO": toward row.side, 1 on the right, -1 on the left.
local function NewRow(parent, offset, name, side)
    -- alpha: the badges' full alpha
    local row = { frames = {}, scale = 1, side = side or 1, parent = parent, keys = {}, animate = true, slide = "AUTO",
        alpha = 1 }
    local anim = CreateFrame("Frame")
    anim:Hide()
    local function Run(duration, step, done)
        local elapsed = 0
        step(0)
        anim:SetScript("OnUpdate", function(self, dt)
            elapsed = elapsed + dt
            local t = math.min(elapsed / duration, 1)
            step(t * t * (3 - 2 * t))
            if t >= 1 then
                self:SetScript("OnUpdate", nil)
                self:Hide()
                done()
            end
        end)
        anim:Show()
    end

    -- offset a badge slides in from and out to
    function row:SlideOffset()
        local d = SLIDE_DIRS[self.slide]
        if d then return d[1] * SLIDE, d[2] * SLIDE end
        return SLIDE * self.side, 0
    end

    local function Build(z)
        local f = row.frames[z.key]
        if not f then
            f = BuildBadge(row.parent, z.key, name)
            row.frames[z.key] = f
            SetArt(f.Icon, z.artPath or Art(ART[z.key]) or Art(ART._any))
            f.kind = z
            f:Hide()
        end
        return f
    end

    -- move the badges to another parent; they slide in afresh on the next Set
    function row:SetParent(p)
        if p == self.parent then return end
        self.parent = p
        anim:SetScript("OnUpdate", nil)
        anim:Hide()
        for _, f in pairs(self.frames) do
            f:SetParent(p)
            f:Hide()
            f.dx, f.dy = nil, nil
        end
        self.shown = nil
    end

    function row:Set(kinds, replay)
        local frames = self.frames
        local keys = {}
        for i, z in ipairs(kinds) do keys[i] = z.key end
        self.keys = keys
        local sig = table.concat(keys, ",")
        if sig == self.shown and not (replay and self.animate) then
            if not anim:IsShown() then
                for i, z in ipairs(kinds) do
                    local f = frames[z.key]
                    f:SetScale(self.scale)
                    f.ox, f.oy = offset(i, f:GetWidth() * self.scale, f:GetWidth())
                    Place(f, 0, 0, self.alpha)
                end
            end
            return
        end
        self.shown = sig
        local want = {}
        for _, k in ipairs(keys) do want[k] = true end
        if not self.animate then
            anim:SetScript("OnUpdate", nil)
            anim:Hide()
            for key, f in pairs(frames) do
                if not want[key] then
                    f:Hide()
                    if GameTooltip:IsOwned(f) then GameTooltip:Hide() end
                end
            end
            for i, z in ipairs(kinds) do
                local f = Build(z)
                f:SetScale(self.scale)
                f.ox, f.oy = offset(i, f:GetWidth() * self.scale, f:GetWidth())
                Place(f, 0, 0, self.alpha)
                f:Show()
            end
            return
        end
        local sx, sy = self:SlideOffset()
        local alpha = self.alpha
        local outs, outFrom = {}, {}
        for key, f in pairs(frames) do
            if f:IsShown() and (replay or not want[key]) then
                outs[#outs + 1] = f
                outFrom[#outs] = { f:GetAlpha(), f.dx or 0, f.dy or 0 }
            end
        end
        local function In()
            local moves = {}
            for i, z in ipairs(kinds) do
                local f = Build(z)
                f:SetScale(self.scale)
                local tx, ty = offset(i, f:GetWidth() * self.scale, f:GetWidth())
                local m = { f = f, tx = tx, ty = ty }
                if f:IsShown() then
                    m.x, m.y, m.a = (f.ox or tx) + (f.dx or 0), (f.oy or ty) + (f.dy or 0), f:GetAlpha()
                else
                    m.x, m.y, m.a = tx + sx, ty + sy, 0
                end
                f.ox, f.oy = m.x, m.y
                Place(f, 0, 0, m.a)
                f:Show()
                moves[#moves + 1] = m
            end
            if #moves == 0 then
                anim:Hide()
                return
            end
            Run(IN, function(t)
                for _, m in ipairs(moves) do
                    m.f.ox, m.f.oy = m.x + (m.tx - m.x) * t, m.y + (m.ty - m.y) * t
                    Place(m.f, 0, 0, m.a + (alpha - m.a) * t)
                end
            end, function()
                for _, m in ipairs(moves) do
                    if m.f:IsMouseOver() and GameTooltip:IsOwned(m.f) then ShowBadge(m.f) end
                end
            end)
        end
        if #outs == 0 then
            In()
            return
        end
        Run(OUT, function(t)
            for i, f in ipairs(outs) do
                local from = outFrom[i]
                Place(f, from[2] + (sx - from[2]) * t, from[3] + (sy - from[3]) * t, from[1] * (1 - t))
            end
        end, function()
            for _, f in ipairs(outs) do
                f:Hide()
                if GameTooltip:IsOwned(f) then GameTooltip:Hide() end
            end
            In()
        end)
    end
    return row
end

local rows, weatherAnchor = {}, nil

local function HookDiel(diel)
    if diel.__biomeBadgesHooked then return end
    diel.__biomeBadgesHooked = true
    hooksecurefunc(diel, "SetPoint", function() ns.Queue() end)
    hooksecurefunc(diel, "SetScale", function() ns.Queue() end)
    Minimap:HookScript("OnSizeChanged", function() ns.Queue() end)
end

local function BiomeKinds()
    local kinds = HereKinds()
    local first
    if ns.priority and #kinds > 1 then
        local ok, set = pcall(ns.priority)
        first = ok and type(set) == "table" and set or nil
    end
    table.sort(kinds, function(a, b)
        local wa, wb = first and first[a.key] or false, first and first[b.key] or false
        if wa ~= wb then return wa end
        return a.order < b.order
    end)
    return kinds
end

local function WeatherKinds()
    return { CurrentWeather() }
end

-- shown in Edit Mode when there is nothing to show, so the row can be found and placed
local function SampleKinds(prefix)
    if prefix == "weather" then return { WeatherKind("rain") } end
    return { ZoneKind("grassland"), ZoneKind("mountain"), ZoneKind("snowy") }
end

-- the day / night badge mirrored across the minimap's vertical centre line
local function WeatherAnchor(diel)
    weatherAnchor = weatherAnchor or CreateFrame("Frame", nil, diel:GetParent())
    weatherAnchor:SetSize(1, 1)
    weatherAnchor:SetScale(diel:GetScale())
    weatherAnchor:SetFrameStrata(diel:GetFrameStrata())
    weatherAnchor:SetFrameLevel(diel:GetFrameLevel())
    local es = diel:GetEffectiveScale()
    local dx, dy = diel:GetCenter()
    local cx = MapCenter()
    if not (dx and cx) then return nil end
    local ws = weatherAnchor:GetEffectiveScale()
    weatherAnchor:ClearAllPoints()
    weatherAnchor:SetPoint("CENTER", UIParent, "BOTTOMLEFT", (2 * cx - dx * es) / ws, dy * es / ws)
    return weatherAnchor
end

local GROW = { RIGHT = { 1, 0 }, LEFT = { -1, 0 }, DOWN = { 0, -1 }, UP = { 0, 1 } }
local GROW_FROM = { RIGHT = "LEFT", LEFT = "RIGHT", DOWN = "TOP", UP = "BOTTOM" } -- the holder's edge the row starts at
local PAD = 4 -- room the holder leaves around its badges, for Edit Mode's selection box

-- Each row has a holder on UIParent, which Edit Mode selects and drags. Off the minimap the badges hang
-- from an anchor at the holder's first badge spot, so they move with it; on it, Edit Mode keeps the
-- holder over them (EditMode.lua).
local holders, anchors = {}, {}

local function Holder(prefix)
    local h = holders[prefix]
    if not h then
        h = CreateFrame("Frame", nil, UIParent)
        h:SetFrameStrata("MEDIUM")
        h:SetClampedToScreen(true)
        h:SetSize(32, 32)
        h:SetPoint("CENTER")
        holders[prefix] = h
        local a = CreateFrame("Frame", nil, h)
        a:SetSize(1, 1)
        anchors[prefix] = a
    end
    return h
end

local function BaseSize()
    local b = C_Texture.GetAtlasInfo(CYCLE_BORDER)
    return b and b.width or 32
end

local function Grow(prefix)
    local g = ns.Get(prefix .. "Grow")
    return GROW[g] and g or "RIGHT"
end

-- the holder around n badges, its first one centred on the saved spot; returns the anchor
local function LayoutFree(prefix, n)
    local h, a = Holder(prefix), anchors[prefix]
    local grow = Grow(prefix)
    local g, from = GROW[grow], GROW_FROM[grow]
    local s = BaseSize() * (tonumber(ns.Get(prefix .. "Size")) or 100) / 100
    local len = n * s + (n - 1) * (tonumber(ns.Get(prefix .. "Gap")) or DEFAULT_GAP)
    local half = s / 2 + PAD
    if g[2] == 0 then h:SetSize(len + 2 * PAD, s + 2 * PAD) else h:SetSize(s + 2 * PAD, len + 2 * PAD) end
    if not h.moving then
        local x, y = tonumber(ns.Get(prefix .. "X")) or 0, tonumber(ns.Get(prefix .. "Y")) or 0
        h:ClearAllPoints()
        h:SetPoint(from, UIParent, "CENTER", x - g[1] * half, y - g[2] * half)
    end
    a:ClearAllPoints()
    a:SetPoint("CENTER", h, from, g[1] * half, g[2] * half)
    return a
end

-- after Edit Mode moved the holder: save where its first badge now sits
function ns.HolderMoved(prefix)
    local h = holders[prefix]
    h.moving = nil
    if ns.Get(prefix .. "Locked") then ns.Queue(0) return end
    local l, b, w, ht = h:GetRect()
    local ux, uy = UIParent:GetCenter()
    if not (l and ux) then return end
    local s = BaseSize() * (tonumber(ns.Get(prefix .. "Size")) or 100) / 100
    local half = s / 2 + PAD
    local grow = Grow(prefix)
    local x, y = l + w / 2, b + ht / 2
    if grow == "RIGHT" then x = l + half
    elseif grow == "LEFT" then x = l + w - half
    elseif grow == "DOWN" then y = b + ht - half
    else y = b + half end
    ns.Set(prefix .. "X", x - ux)
    ns.Set(prefix .. "Y", y - uy)
end

local function Locked(prefix)
    return ns.Get(prefix .. "Locked") and true or false
end

local function RowOffset(prefix, i, size, base)
    local row = rows[prefix]
    if Locked(prefix) then
        local margin, gap = Spacing(prefix)
        return MinimapOffset(row.parent, i, size, base, margin, gap)
    end
    local g = GROW[ns.Get(prefix .. "Grow")] or GROW.RIGHT
    local d = (i - 1) * (size + (tonumber(ns.Get(prefix .. "Gap")) or DEFAULT_GAP))
    return g[1] * d, g[2] * d
end

local HIDDEN_ALPHA = 0.35

-- rows to play their animation on the next layout, so a change to it can be seen
local replay = {}
function ns.Replay(prefix)
    replay[prefix] = true
end
local ROW_NAMES = { biome = "BiomeBadges_Biome_", weather = "BiomeBadges_Weather_" }

local function UpdateRow(prefix, diel)
    -- hidden badges stay in Edit Mode, faded, so they can be selected and shown again
    local on = ns.Get(prefix) and true or false
    local kinds = {}
    if on then
        kinds = prefix == "biome" and BiomeKinds() or WeatherKinds()
        if ns.editing and #kinds == 0 then kinds = SampleKinds(prefix) end
    elseif ns.editing then
        kinds = SampleKinds(prefix)
    end
    Holder(prefix):SetShown(on or ns.editing)
    local parent, side
    if not Locked(prefix) then
        parent = LayoutFree(prefix, math.max(#kinds, 1))
        side = Grow(prefix) == "LEFT" and -1 or 1
    elseif diel then
        if prefix == "biome" then parent = diel else parent = WeatherAnchor(diel) end
        side = (prefix == "biome" and 1 or -1) * SideOf(diel)
    end
    local row = rows[prefix]
    if not parent then
        if row then row:Set({}) end
        return
    end
    if not row then
        row = NewRow(parent, function(i, size, base) return RowOffset(prefix, i, size, base) end, ROW_NAMES[prefix])
        rows[prefix] = row
    end
    row:SetParent(parent)
    row.scale = (tonumber(ns.Get(prefix .. "Size")) or 100) / 100
    row.side = side
    row.animate = ns.Get(prefix .. "Animate") and true or false
    row.slide = ns.Get(prefix .. "Slide")
    row.alpha = on and 1 or HIDDEN_ALPHA
    row:Set(kinds, replay[prefix])
    replay[prefix] = nil
end

local pending = false
local function Refresh()
    pending = false
    local diel = MinimapCluster and MinimapCluster.DielFrame
    if diel then HookDiel(diel) end
    UpdateRow("biome", diel)
    UpdateRow("weather", diel)
end
-- delay: seconds to wait (0.3 by default, so a burst of events lays out once)
function ns.Queue(delay)
    if pending then return end
    pending = true
    C_Timer.After(delay or 0.3, Refresh)
end

-- unlock a row from the minimap, leaving its first badge where it is on screen
function ns.Detach(prefix)
    local row = rows[prefix]
    local f = row and row.keys[1] and row.frames[row.keys[1]]
    local x, y
    if f and f:IsShown() then
        local cx, cy = f:GetCenter()
        if cx then
            local s = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
            local ux, uy = UIParent:GetCenter()
            x, y = cx * s - ux, cy * s - uy
        end
    end
    ns.Set(prefix .. "X", x)
    ns.Set(prefix .. "Y", y)
    ns.Set(prefix .. "Locked", false)
end

-- for Edit Mode
ns.rows, ns.Holder = rows, Holder

-- /biomebadges zone
function ns.ZoneInfo()
    local here = HereNames()
    local listed
    for _, n in ipairs(here) do
        if ZoneData(n) then listed = true end
    end
    local parts = {}
    for _, z in ipairs(HereKinds()) do parts[#parts + 1] = z.name end
    print(ns.PREFIX .. table.concat(here, " / ") .. ": "
        .. (#parts > 0 and table.concat(parts, ", ") or L.noKind))
    if not listed and here[1] then
        print(ns.PREFIX .. L.notListed:format(here[1]))
    end
    local api = C_Weather and C_Weather.GetCurrentWeather
    if not api then print(ns.PREFIX .. L.weatherMissing) return end
    local ok, w = pcall(api)
    if not ok then print(ns.PREFIX .. L.weatherError:format(tostring(w))) return end
    if type(w) ~= "table" then print(ns.PREFIX .. L.weatherError:format(type(w))) return end
    if not Readable(w.type) then print(ns.PREFIX .. L.weatherSecret) return end
    local k = CurrentWeather()
    print(ns.PREFIX .. L.weatherInfo:format(tostring(w.type), tostring(w.intensity),
        k and k.name or L.clear))
end

local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS",
    "ZONE_CHANGED_NEW_AREA", "WEATHER_CHANGED", "UI_SCALE_CHANGED", "DISPLAY_SIZE_CHANGED" }) do
    pcall(ev.RegisterEvent, ev, e) -- not every event exists on every client
end
ev:SetScript("OnEvent", function() ns.Queue() end)

ns.OnSettingChanged(function() ns.Queue(0) end)
