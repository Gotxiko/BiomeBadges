-- Options > AddOns page, with a mock minimap that cycles through zones to preview the badges.
local _, ns = ...

local TEXT = ns.L

local page = CreateFrame("Frame")
page:Hide()
local controls = {}

local title = page:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
title:SetPoint("TOPLEFT", 16, -16)
title:SetText(TEXT.title)
local intro = page:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
intro:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
intro:SetWidth(620)
intro:SetJustifyH("LEFT")
intro:SetText(TEXT.intro)

local COL_W = 340

local function Checkbox(key, label, desc, ...)
    local cb = CreateFrame("CheckButton", nil, page, "UICheckButtonTemplate")
    cb:SetPoint(...)
    local l = page:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    l:SetPoint("LEFT", cb, "RIGHT", 4, 1)
    l:SetText(label)
    local d = page:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    d:SetPoint("TOPLEFT", cb, "BOTTOMLEFT", 30, 0)
    d:SetWidth(COL_W - 30)
    d:SetJustifyH("LEFT")
    d:SetText(desc)
    cb:SetScript("OnClick", function(self) ns.Set(key, self:GetChecked() and true or false) end)
    controls[#controls + 1] = { Refresh = function() cb:SetChecked(ns.Get(key) and true or false) end }
    return d
end

-- "Size   <  100%  >"
local function Stepper(key, parentKey, label, min, max, step, fmt, anchor, y)
    local f = CreateFrame("Frame", nil, page)
    f:SetSize(COL_W - 30, 24)
    f:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, y)
    local l = f:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    l:SetPoint("LEFT")
    l:SetText(label)
    local function Arrow(dir)
        local b = CreateFrame("Button", nil, f)
        b:SetSize(24, 24)
        local base = "Interface\\Buttons\\UI-SpellbookIcon-" .. (dir < 0 and "Prev" or "Next") .. "Page-"
        b:SetNormalTexture(base .. "Up")
        b:SetPushedTexture(base .. "Down")
        b:SetDisabledTexture(base .. "Disabled")
        b:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
        b:SetScript("OnClick", function()
            local v = (tonumber(ns.Get(key)) or min) + dir * step
            ns.Set(key, math.max(min, math.min(max, v)))
        end)
        return b
    end
    local prev, nxt = Arrow(-1), Arrow(1)
    local v = f:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    v:SetWidth(56)
    prev:SetPoint("LEFT", f, "LEFT", 120, 0)
    v:SetPoint("LEFT", prev, "RIGHT", 0, 0)
    nxt:SetPoint("LEFT", v, "RIGHT", 0, 0)
    f:EnableMouseWheel(true)
    f:SetScript("OnMouseWheel", function(_, delta) (delta > 0 and nxt or prev):Click() end)
    controls[#controls + 1] = { Refresh = function()
        local cur = tonumber(ns.Get(key)) or min
        v:SetText(fmt:format(cur))
        local on = ns.Get(parentKey) and true or false
        f:SetAlpha(on and 1 or 0.45)
        prev:SetEnabled(on and cur > min)
        nxt:SetEnabled(on and cur < max)
    end }
    return f
end

-- a checkbox with size / margin / gap steppers under it; returns the last row
local function Section(prefix, label, desc, ...)
    local d = Checkbox(prefix, label, desc, ...)
    local s = Stepper(prefix .. "Size", prefix, TEXT.size, 60, 160, 10, "%d%%", d, -8)
    local m = Stepper(prefix .. "Margin", prefix, TEXT.margin, -4, 20, 1, "%d px", s, -2)
    return Stepper(prefix .. "Gap", prefix, TEXT.gap, -4, 20, 1, "%d px", m, -2)
end

local last = Section("biome", TEXT.biome, TEXT.biomeDesc, "TOPLEFT", page, "TOPLEFT", 16, -64)
last = Section("weather", TEXT.weather, TEXT.weatherDesc, "TOPLEFT", last, "BOTTOMLEFT", -30, -20)

local reset = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
reset:SetSize(160, 24)
reset:SetPoint("TOPLEFT", last, "BOTTOMLEFT", -30, -24)
reset:SetText(TEXT.reset)
reset:SetWidth(math.max(160, reset:GetTextWidth() + 32))
reset:SetScript("OnClick", function() ns.ResetAll() end)
local help = page:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
help:SetPoint("TOPLEFT", reset, "BOTTOMLEFT", 0, -10)
help:SetText(TEXT.help)

-- Preview: FlareUI's own minimap sample when its Minimap module is running, otherwise a copy of
-- Blizzard's round minimap built from the game's atlases. The day / night badge sits 55 right and
-- 86 up of the map's centre (Forever's Diel.lua).
local SCALE = 0.9
local DIEL_X, DIEL_Y = 55, 86
local MOCK_ZONES = {
    { "grassland" }, { "grassland", "wasteland" }, { "wasteland", "haunted", "grassland" }, { "haunted", "grassland" },
    { "snowy", "mountain", "grassland" }, { "desert", "wasteland" }, { "city", "underground" },
}
local MOCK_WEATHER = { "rain", "rain", false, "other", "snow", "sandstorm", false }
local MOCK_EVERY = 2.6 -- seconds per zone

local holder = CreateFrame("Frame", nil, page)
holder:SetScale(SCALE)
holder:SetPoint("TOPLEFT", page, "TOPLEFT", (COL_W + 60) / SCALE, -64 / SCALE)
holder:SetSize(256, 256)
local label = page:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
label:SetPoint("TOP", holder, "BOTTOM", 0, -6)
label:SetText(TEXT.preview)

local function AtlasSize(atlas, w, h)
    local info = C_Texture.GetAtlasInfo(atlas)
    if info and info.width and info.width > 0 then return info.width, info.height end
    return w, h
end

local function Clock()
    local t = TimeManagerClockTicker and TimeManagerClockTicker:GetText()
    if not t or t == "" then t = date("%H:%M") --[[@as string]] end
    return t
end

local function BuildBlizzard(parent)
    local ROUND = { FRAME = "UI-HUD-Minimap-Frame", W = 215, H = 226, MAP = 198, CLUSTER = 256, TOP = 30,
        SHIFT = 10, ZONE_W = 152, ZONE_H = 23, BUTTON = 23, TRACKING = 17 }
    local rd = CreateFrame("Frame", nil, parent)
    rd:SetPoint("TOPLEFT")
    local w, h = AtlasSize(ROUND.FRAME, ROUND.W, ROUND.H)
    rd:SetSize(ROUND.CLUSTER, ROUND.TOP + h)
    local box = CreateFrame("Frame", nil, rd)
    box:SetSize(w, h)
    box:SetPoint("TOP", rd, "TOP", ROUND.SHIFT, -ROUND.TOP)
    local map = box:CreateTexture(nil, "BACKGROUND")
    map:SetSize(ROUND.MAP, ROUND.MAP)
    map:SetPoint("CENTER")
    map:SetColorTexture(0.22, 0.25, 0.17, 1)
    local mask = box:CreateMaskTexture()
    mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(map)
    map:AddMaskTexture(mask)
    local arrow = box:CreateTexture(nil, "ARTWORK")
    arrow:SetTexture("Interface\\Minimap\\MinimapArrow")
    arrow:SetSize(32, 32)
    arrow:SetPoint("CENTER")
    local ring = box:CreateTexture(nil, "OVERLAY", nil, 2)
    ring:SetAtlas(ROUND.FRAME)
    ring:SetSize(w, h)
    ring:SetPoint("CENTER")
    local zone = CreateFrame("Frame", nil, rd)
    zone:SetSize(ROUND.ZONE_W, ROUND.ZONE_H)
    zone:SetPoint("TOP", rd, "TOP", ROUND.SHIFT, 0)
    zone:SetFrameLevel(rd:GetFrameLevel() + 10)
    local plate = zone:CreateTexture(nil, "BACKGROUND")
    plate:SetAtlas("ui-hud-minimap-header-button")
    plate:SetAllPoints()
    local zoneText = zone:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    zoneText:SetJustifyH("LEFT")
    zoneText:SetWordWrap(false)
    zoneText:SetPoint("LEFT", zone, "LEFT", 8, -1)
    zoneText:SetSize(110, 12)
    local clock = zone:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    clock:SetPoint("CENTER", zone, "RIGHT", -20, -1)
    local tracking = CreateFrame("Frame", nil, rd)
    tracking:SetSize(ROUND.TRACKING, ROUND.TRACKING)
    tracking:SetPoint("RIGHT", zone, "LEFT", 0, 0)
    tracking:SetFrameLevel(zone:GetFrameLevel())
    local tb = tracking:CreateTexture(nil, "BACKGROUND")
    tb:SetAtlas("ui-hud-minimap-button")
    tb:SetAllPoints()
    local ta = tracking:CreateTexture(nil, "ARTWORK")
    ta:SetAtlas("ui-hud-minimap-tracking-button")
    ta:SetSize(ROUND.BUTTON, ROUND.BUTTON)
    ta:SetPoint("CENTER")
    local calendar = CreateFrame("Frame", nil, rd)
    calendar:SetSize(ROUND.BUTTON, ROUND.BUTTON)
    calendar:SetPoint("TOPLEFT", zone, "TOPRIGHT", -4, 0)
    calendar:SetFrameLevel(zone:GetFrameLevel())
    local ca = calendar:CreateTexture(nil, "ARTWORK")
    ca:SetAtlas("ui-hud-minimap-calendar-button")
    ca:SetAllPoints()
    local diel = ns.DayBadge(rd)
    diel:SetPoint("CENTER", box, "CENTER", DIEL_X, DIEL_Y)
    diel:SetFrameLevel(rd:GetFrameLevel() + 12)
    return {
        frame = rd, diel = diel,
        Center = function() return box end,
        Draw = function()
            local z = GetMinimapZoneText()
            zoneText:SetText(z ~= "" and z or GetZoneText())
            if MinimapZoneText then zoneText:SetTextColor(MinimapZoneText:GetTextColor()) else zoneText:SetTextColor(1, 0.82, 0) end
            clock:SetText(Clock())
            return rd:GetSize()
        end,
    }
end

local function FlareMinimap()
    local mm = type(FlareUI) == "table" and type(FlareUI.modules) == "table" and FlareUI.modules.Minimap
    if type(mm) == "table" and mm.initialized and mm.CreateSample and mm.DrawSample then return mm end
end

local function BuildFlare(parent, mm)
    local ok, f = pcall(mm.CreateSample, parent, "map")
    if not ok or not f then return nil end
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT")
    return {
        frame = f, diel = f.Badge,
        Center = function()
            if f.Square and f.Square:IsShown() then return f.Square.Art or f.Square.Terrain end
            return f.Round and f.Round.Terrain
        end,
        -- the square sample's map frame and its border line's inset
        Square = function()
            if not (f.Square and f.Square:IsShown()) then return nil end
            local ok, spec = pcall(mm.SquareBorder)
            local inset = ok and type(spec) == "table" and tonumber(spec.eye) or nil
            if f.Square.Art then return f.Square.Art, inset or 3 end
            return f.Square.Terrain
        end,
        Draw = function()
            local ok2, w, h = pcall(mm.DrawSample, f, "map")
            -- show only the map, not the extras FlareUI's sample draws around it
            for _, key in ipairs({ "Drawer", "Compartment", "Flare" }) do
                if f[key] then f[key]:Hide() end
            end
            local base = (f.Square and f.Square:IsShown() and f.Square) or f.Round
            if base then
                local bw, bh = base:GetSize()
                if bw and bw > 0 then return bw, bh end
            end
            if ok2 and w then return w, h end
            return f:GetSize()
        end,
    }
end

-- day / night badge offset from the map's centre, in the badge's units; nil before layout
local function DielOffset(v)
    local diel, center = v.diel, v.Center()
    if not (diel and center) then return nil end
    local dx, dy = diel:GetCenter()
    local cx, cy = center:GetCenter()
    if not (dx and cx) then return nil end
    local es, cs = diel:GetEffectiveScale(), center:GetEffectiveScale()
    return (dx * es - cx * cs) / es, (dy * es - cy * cs) / es
end

-- badge i's offset from a badge at (rx, ry): along the square sample's edge, else the circle's
local function RowOffset(v, rx, ry, i, size, base, margin, gap)
    local box, inset
    if v.Square then box, inset = v.Square() end
    if box then
        local w, h = box:GetSize()
        if w and w > 0 then
            local k = box:GetEffectiveScale() / v.diel:GetEffectiveScale()
            local hx, hy = w * k / 2, h * k / 2
            if inset then hx, hy = hx - inset * k, hy - inset * k end
            return ns.SquareOffset(rx, ry, hx, hy, i, size, base, margin, gap, inset ~= nil)
        end
    end
    return ns.CircleOffset(rx, ry, i, size, base, margin, gap)
end

local function AddRows(v)
    v.row = ns.NewRow(v.diel, function(i, size, base)
        local margin, gap = ns.Spacing("biome")
        local rx, ry = DielOffset(v)
        v.row.side = (rx or DIEL_X) >= 0 and 1 or -1
        return RowOffset(v, rx or DIEL_X, ry or DIEL_Y, i, size, base, margin, gap)
    end)
    v.wa = CreateFrame("Frame", nil, v.diel:GetParent())
    v.wa:SetSize(1, 1)
    v.weatherRow = ns.NewRow(v.wa, function(i, size, base)
        local margin, gap = ns.Spacing("weather")
        local rx, ry = DielOffset(v)
        v.weatherRow.side = (rx or DIEL_X) >= 0 and -1 or 1
        return RowOffset(v, -(rx or DIEL_X), ry or DIEL_Y, i, size, base, margin, gap)
    end, nil, -1)
end

local function PlaceWeatherAnchor(v)
    local wa, diel, center = v.wa, v.diel, v.Center()
    wa:SetScale(diel:GetScale())
    wa:SetFrameLevel(diel:GetFrameLevel())
    local rx, ry = DielOffset(v)
    rx, ry = rx or DIEL_X, ry or DIEL_Y
    wa:ClearAllPoints()
    wa:SetPoint("CENTER", center or holder, "CENTER", -rx, ry)
end

local samples, current = {}, nil
local step, wait = 0, 0

local function DrawBadges()
    local v = current
    if not v then return end
    local kinds, weather = {}, {}
    if ns.Get("biome") then
        for _, key in ipairs(MOCK_ZONES[step]) do
            local z = ns.ZoneKind(key)
            if z then kinds[#kinds + 1] = z end
        end
    end
    local w = ns.Get("weather") and MOCK_WEATHER[step]
    if w then weather[1] = ns.WeatherKind(w) end
    PlaceWeatherAnchor(v)
    v.row.scale = (tonumber(ns.Get("biomeSize")) or 100) / 100
    v.weatherRow.scale = (tonumber(ns.Get("weatherSize")) or 100) / 100
    v.row:Set(kinds)
    v.weatherRow:Set(weather)
end

-- FlareUI may be toggled between visits, so pick the sample each time the page opens
local function Pick()
    local mm = FlareMinimap()
    local key = mm and "flare" or "blizzard"
    if not samples[key] then
        local v = mm and BuildFlare(holder, mm)
        if not v then key, v = "blizzard", samples.blizzard or BuildBlizzard(holder) end
        if not v.row then AddRows(v) end
        samples[key] = v
    end
    for k, v in pairs(samples) do
        v.frame:SetShown(k == key)
        v.wa:SetShown(k == key)
    end
    current = samples[key]
    local w, h = current.Draw()
    holder:SetSize(w or 256, h or 256)
end

local function RefreshAll()
    for _, c in ipairs(controls) do c.Refresh() end
    if step == 0 then step = 1 end
    DrawBadges()
end

holder:SetScript("OnUpdate", function(_, dt)
    wait = wait + dt
    if wait >= MOCK_EVERY then
        wait = 0
        step = step % #MOCK_ZONES + 1
        if current then current.Draw() end
        DrawBadges()
    end
end)

page:SetScript("OnShow", function()
    wait = 0
    for _, c in ipairs(controls) do c.Refresh() end
    Pick()
    -- sample frames have no position until the next layout pass
    C_Timer.After(0, function() if page:IsVisible() then RefreshAll() end end)
end)
ns.OnSettingChanged(function() if page:IsVisible() then RefreshAll() end end)

local category = Settings.RegisterCanvasLayoutCategory(page, TEXT.title)
Settings.RegisterAddOnCategory(category)

local function Open()
    Settings.OpenToCategory(category.GetID and category:GetID() or category.ID)
end
ns.OpenSettings = Open

SLASH_BIOMEBADGES1 = "/biomebadges"
SLASH_BIOMEBADGES2 = "/biomes"
SlashCmdList.BIOMEBADGES = function(msg)
    msg = strtrim((msg or ""):lower())
    if msg == "zone" then ns.ZoneInfo() else Open() end
end
