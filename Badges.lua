-- Biome badges sit beside the minimap's day / night badge (MinimapCluster.DielFrame) and follow it
-- down the minimap's edge (a square minimap's too: see SquareOffset). Weather badges mirror them on
-- the left side.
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

local function Place(f, dx, alpha)
    f.dx = dx
    local sc = f:GetScale() -- SetPoint offsets are in the frame's own scaled units
    f:ClearAllPoints()
    f:SetPoint("CENTER", f:GetParent(), "CENTER", ((f.ox or 0) + dx) / sc, (f.oy or 0) / sc)
    f:SetAlpha(alpha)
end

-- A row of badges on parent. offset(i, size, base) gives badge i's position; side (row.side) is 1 to
-- slide on the right, -1 on the left. On row:Set(kinds), kept badges glide to their new spot, removed ones
-- slide out, then new ones slide in.
local function NewRow(parent, offset, name, side)
    local row = { frames = {}, scale = 1, side = side or 1 }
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

    function row:Set(kinds)
        local frames = self.frames
        local keys = {}
        for i, z in ipairs(kinds) do keys[i] = z.key end
        local sig = table.concat(keys, ",")
        if sig == self.shown then
            if not anim:IsShown() then
                for i, z in ipairs(kinds) do
                    local f = frames[z.key]
                    f:SetScale(self.scale)
                    f.ox, f.oy = offset(i, f:GetWidth() * self.scale, f:GetWidth())
                    Place(f, 0, 1)
                end
            end
            return
        end
        self.shown = sig
        local want = {}
        for _, k in ipairs(keys) do want[k] = true end
        local outs, outFrom = {}, {}
        for key, f in pairs(frames) do
            if f:IsShown() and not want[key] then
                outs[#outs + 1] = f
                outFrom[#outs] = { f:GetAlpha(), f.dx or 0 }
            end
        end
        local function In()
            local moves = {}
            for i, z in ipairs(kinds) do
                local f = frames[z.key]
                if not f then
                    f = BuildBadge(parent, z.key, name)
                    frames[z.key] = f
                    SetArt(f.Icon, z.artPath or Art(ART[z.key]) or Art(ART._any))
                    f.kind = z
                    f:Hide()
                end
                f:SetScale(self.scale)
                local tx, ty = offset(i, f:GetWidth() * self.scale, f:GetWidth())
                local m = { f = f, tx = tx, ty = ty }
                if f:IsShown() then
                    m.x, m.y, m.a = (f.ox or tx) + (f.dx or 0), f.oy or ty, f:GetAlpha()
                else
                    m.x, m.y, m.a = tx + SLIDE * self.side, ty, 0
                end
                f.ox, f.oy = m.x, m.y
                Place(f, 0, m.a)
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
                    Place(m.f, 0, m.a + (1 - m.a) * t)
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
                Place(f, outFrom[i][2] + (SLIDE * self.side - outFrom[i][2]) * t, outFrom[i][1] * (1 - t))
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

local biomeRow, weatherRow, weatherAnchor

local function HookDiel(diel)
    if diel.__biomeBadgesHooked then return end
    diel.__biomeBadgesHooked = true
    hooksecurefunc(diel, "SetPoint", function() ns.Queue() end)
    hooksecurefunc(diel, "SetScale", function() ns.Queue() end)
    Minimap:HookScript("OnSizeChanged", function() ns.Queue() end)
end

local function UpdateBiome(diel)
    local kinds = ns.Get("biome") and HereKinds() or {}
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
    biomeRow = biomeRow or NewRow(diel, function(i, size, base)
        local margin, gap = Spacing("biome")
        return MinimapOffset(diel, i, size, base, margin, gap)
    end, "BiomeBadges_Biome_")
    biomeRow.scale = (tonumber(ns.Get("biomeSize")) or 100) / 100
    biomeRow.side = SideOf(diel)
    biomeRow:Set(kinds)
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

local function UpdateWeather(diel)
    local anchor = WeatherAnchor(diel)
    if not anchor then return end
    local kinds = {}
    if ns.Get("weather") then kinds[1] = CurrentWeather() end
    weatherRow = weatherRow or NewRow(anchor, function(i, size, base)
        local margin, gap = Spacing("weather")
        return MinimapOffset(anchor, i, size, base, margin, gap)
    end, "BiomeBadges_Weather_", -1)
    weatherRow.scale = (tonumber(ns.Get("weatherSize")) or 100) / 100
    weatherRow.side = -SideOf(diel)
    weatherRow:Set(kinds)
end

local pending = false
local function Refresh()
    pending = false
    local diel = MinimapCluster.DielFrame
    if not diel then return end
    HookDiel(diel)
    UpdateBiome(diel)
    UpdateWeather(diel)
end
function ns.Queue()
    if pending then return end
    pending = true
    C_Timer.After(0.3, Refresh)
end

-- used by the settings preview
ns.NewRow, ns.CircleOffset, ns.SquareOffset, ns.Spacing = NewRow, CircleOffset, SquareOffset, Spacing
ns.ZoneKind, ns.WeatherKind = ZoneKind, WeatherKind
function ns.DayBadge(parent)
    local f = BuildBadge(parent, "day")
    local d = C_Texture.GetAtlasInfo(CYCLE_DAY)
    f.Icon:SetAtlas(CYCLE_DAY)
    if d then f.Icon:SetSize(d.width, d.height) end
    f:EnableMouse(false)
    return f
end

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

ns.OnSettingChanged(function() ns.Queue() end)
