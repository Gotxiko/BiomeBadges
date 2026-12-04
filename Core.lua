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
}

local listeners = {}

local function Notify(key, value)
    for _, fn in ipairs(listeners) do fn(key, value) end
end

function ns.Get(key)
    local v = BiomeBadgesDB and BiomeBadgesDB[key]
    if v == nil then return ns.DEFAULTS[key] end
    return v
end

function ns.Set(key, value)
    BiomeBadgesDB = BiomeBadgesDB or {}
    if value == ns.DEFAULTS[key] then value = nil end
    BiomeBadgesDB[key] = value
    Notify(key, value)
end

function ns.ResetAll()
    BiomeBadgesDB = BiomeBadgesDB or {}
    for key in pairs(ns.DEFAULTS) do BiomeBadgesDB[key] = nil end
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

-- "Bahía del Botín" -> "bahia del botin"
local FOLD = { ["á"] = "a", ["é"] = "e", ["í"] = "i", ["ó"] = "o", ["ú"] = "u", ["ü"] = "u", ["ñ"] = "n",
               ["Á"] = "a", ["É"] = "e", ["Í"] = "i", ["Ó"] = "o", ["Ú"] = "u", ["Ü"] = "u", ["Ñ"] = "n" }
function ns.Fold(s)
    s = s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("%-", " ")
    return (s:gsub("[\195][\128-\191]", function(c) return FOLD[c] or c end)):lower()
end

-- Public API:
--   BiomeBadges.SetPriority(fn)  fn() returns { [kind] = true }; those kinds sit nearest the day / night badge
--   BiomeBadges.Refresh()
--   BiomeBadges.ZoneIs(kind)     e.g. "pradera", "paramo"
BiomeBadges = BiomeBadges or {}
function BiomeBadges.SetPriority(fn)
    ns.priority = type(fn) == "function" and fn or nil
    if ns.Queue then ns.Queue() end
end
function BiomeBadges.Refresh()
    if ns.Queue then ns.Queue() end
end
