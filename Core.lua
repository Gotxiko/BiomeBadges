local _, ns = ...

ns.PREFIX = "|cffd8b26eBiomeBadges|r "

-- BiomeBadgesDB stores only values that differ from these
ns.DEFAULTS = {
    biome         = true,
    biomeSize     = 100, -- % of the day / night badge
    biomeMargin   = 2,
    biomeGap      = 2,
    weather       = true,
    weatherSize   = 100,
    weatherMargin = 2,
    weatherGap    = 2,
    -- Edit Mode: off the minimap, a row of badges grows from the saved spot (X, Y: the first badge's
    -- centre, offset from the screen's centre) towards Grow
    biomeLocked   = true,
    biomeGrow     = "RIGHT",
    weatherLocked = true,
    weatherGrow   = "LEFT",
    -- badges fade in and out, sliding toward Slide (AUTO: away from the minimap's centre, or the
    -- way an unlocked row grows; NONE: fade only)
    biomeAnimate   = true,
    biomeSlide     = "AUTO",
    weatherAnimate = true,
    weatherSlide   = "AUTO",
}

function ns.MinimapIsSquare()
    local shape = type(GetMinimapShape) == "function" and GetMinimapShape()
    return shape == "SQUARE"
end

local listeners = {}

local function Notify(key, value)
    for _, fn in ipairs(listeners) do fn(key, value) end
end

-- Edit Mode's settings are kept per Edit Mode layout, in BiomeBadgesDB.layouts[layout name]. A layout
-- without its own value takes the one stored at the top level (where 1.0 kept them), then the default.
local PER_LAYOUT = {}
for _, prefix in ipairs({ "biome", "weather" }) do
    PER_LAYOUT[prefix] = true -- shown or not
    for _, suffix in ipairs({ "Locked", "Size", "Margin", "Gap", "Grow", "X", "Y", "Animate", "Slide" }) do
        PER_LAYOUT[prefix .. suffix] = true
    end
end

local function LayoutValues(create)
    local name = ns.layoutName
    if not name then return nil end
    if not (BiomeBadgesDB and BiomeBadgesDB.layouts and BiomeBadgesDB.layouts[name]) then
        if not create then return nil end
        BiomeBadgesDB = BiomeBadgesDB or {}
        BiomeBadgesDB.layouts = BiomeBadgesDB.layouts or {}
        BiomeBadgesDB.layouts[name] = {}
    end
    return BiomeBadgesDB.layouts[name]
end

function ns.Get(key)
    if PER_LAYOUT[key] then
        local t = LayoutValues()
        if t and t[key] ~= nil then return t[key] end
    end
    local v = BiomeBadgesDB and BiomeBadgesDB[key]
    if v == nil then return ns.DEFAULTS[key] end
    return v
end

function ns.Set(key, value)
    BiomeBadgesDB = BiomeBadgesDB or {}
    local t = PER_LAYOUT[key] and LayoutValues(true)
    if t then
        t[key] = value -- kept even when default, so it overrides a top-level value
    else
        if value == ns.DEFAULTS[key] then value = nil end
        BiomeBadgesDB[key] = value
    end
    Notify(key, value)
end

-- the active Edit Mode layout's name (EditMode.lua), and its creation, renaming and deletion
function ns.SetLayout(name)
    if name == ns.layoutName then return end
    ns.layoutName = name
    Notify()
end

function ns.CopyLayout(from, to)
    local layouts = BiomeBadgesDB and BiomeBadgesDB.layouts
    if not (layouts and from and layouts[from] and to) then return end
    layouts[to] = CopyTable(layouts[from])
    if to == ns.layoutName then Notify() end
end

function ns.RenameLayout(old, new)
    local layouts = BiomeBadgesDB and BiomeBadgesDB.layouts
    if not (layouts and old and new) then return end
    layouts[new], layouts[old] = layouts[old], nil
end

function ns.DeleteLayout(name)
    local layouts = BiomeBadgesDB and BiomeBadgesDB.layouts
    if layouts and name then layouts[name] = nil end
end

function ns.ResetAll()
    BiomeBadgesDB = BiomeBadgesDB or {}
    for key in pairs(BiomeBadgesDB) do BiomeBadgesDB[key] = nil end
    Notify()
end

function ns.OnSettingChanged(fn)
    listeners[#listeners + 1] = fn
end

-- WoW Forever can return secret values that addon code may not read
function ns.Readable(v)
    if v == nil then return true end
    if canaccessvalue then return canaccessvalue(v) end
    return not (issecretvalue and issecretvalue(v))
end

-- Public API:
--   BiomeBadges.SetPriority(fn)  fn() returns { [kind] = true }; those kinds sit nearest the day / night badge
--   BiomeBadges.Refresh()
--   BiomeBadges.ZoneIs(kind)     e.g. "grassland", "wasteland"
BiomeBadges = BiomeBadges or {}
function BiomeBadges.SetPriority(fn)
    ns.priority = type(fn) == "function" and fn or nil
    if ns.Queue then ns.Queue() end
end
function BiomeBadges.Refresh()
    if ns.Queue then ns.Queue() end
end

-- Every setting is in Edit Mode (EditMode.lua); the slash command only reports and resets.
SLASH_BIOMEBADGES1 = "/biomebadges"
SLASH_BIOMEBADGES2 = "/biomes"
SlashCmdList.BIOMEBADGES = function(msg)
    msg = strtrim((msg or ""):lower())
    if msg == "zone" then
        ns.ZoneInfo()
    elseif msg == "reset" then
        ns.ResetAll()
        print(ns.PREFIX .. ns.L.resetDone)
    else
        print(ns.PREFIX .. ns.L.editModeHelp)
        print(ns.PREFIX .. ns.L.help)
        print(ns.PREFIX .. ns.L.resetHelp)
    end
end
