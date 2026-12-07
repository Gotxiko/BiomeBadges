-- BiomeBadges — English: the baseline. Every text the addon shows is here, and this table is what
-- the addon reads (ns.L). Each other language's file (Locales\xxXX.lua) runs only on its own client
-- and overwrites the texts it translates; anything it leaves out stays in English.
--
-- zoneNames: the kinds of zone (Data\ZoneTypes.lua's words), as a badge's tooltip names them
-- weatherNames: the weather badges, by their key (Badges.lua's WEATHER_KINDS)
local _, ns = ...

ns.L = {
    zoneNames = {
        grassland = "Grasslands", wasteland = "Wastelands", haunted = "Haunted zones", swamp = "Swamps",
        mountain = "Mountains", snowy = "Snowy zones", desert = "Deserts", city = "Strongholds and cities",
        underground = "Underground zones", volcanic = "Volcanic zones",
    },
    weatherNames = { rain = "Rain", snow = "Snow", sandstorm = "Sandstorm", other = "Other weather" },
    biome       = "Biome badges",
    biomeDesc   = "The kinds of zone you're in (grasslands, wastelands...), one badge each beside the minimap's day / night badge; with more than one, they go on down along the minimap's edge. Hover one for its name.",
    weather     = "Weather badges",
    weatherDesc = "The weather now (rain, snow, sandstorm...), on the minimap's left side, mirroring the biome badges. None in clear weather.",
    size        = "Size",
    margin      = "Margin",
    gap         = "Gap",
    help        = "/biomebadges zone: where you are, its kinds of zone and the weather.",
    resetHelp   = "/biomebadges reset: every setting back to its default, in every Edit Mode layout.",
    resetDone   = "Settings reset to defaults.",
    editModeHelp = "Settings: open Edit Mode and click the biome or weather badges.",
    show        = "Show",
    lock        = "Lock to minimap",
    grow        = "Grow",
    dirRight    = "Right",
    dirLeft     = "Left",
    dirDown     = "Down",
    dirUp       = "Up",
    dirAuto     = "Automatic",
    dirNone     = "None (fade only)",
    animate     = "Animate",
    slide       = "Slide",
    noKind      = "no known kind of zone",
    notListed   = "%s isn't in the zone list",
    clear       = "no badge (clear)",
    weatherMissing = "weather: C_Weather.GetCurrentWeather is not available",
    weatherError   = "weather: C_Weather.GetCurrentWeather returned %s",
    weatherSecret  = "weather: hidden by the game",
    weatherInfo    = "weather type %s, intensity %s -> %s",
}

-- For the other languages' files: on the given clients only, L's texts overwritten by t's (the
-- nested tables, zoneNames and weatherNames, name by name). A key English doesn't have is ignored.
function ns.Translate(locales, t)
    local here = GetLocale and GetLocale() or "enUS"
    local match = false
    for _, l in ipairs(locales) do
        if l == here then match = true end
    end
    if not match then return end
    local L = ns.L
    for k, v in pairs(t) do
        if type(L[k]) == "table" and type(v) == "table" then
            for kk, vv in pairs(v) do
                if L[k][kk] ~= nil then L[k][kk] = vv end
            end
        elseif type(L[k]) == type(v) then
            L[k] = v
        end
    end
end
