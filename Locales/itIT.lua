-- BiomeBadges — Italian, over the English baseline (Locales\enUS.lua).
local _, ns = ...

ns.Translate({ "itIT" }, {
    zoneNames = {
        pradera = "Praterie", paramo = "Lande desolate", embrujada = "Zone infestate", pantano = "Paludi",
        montana = "Montagne", nevada = "Zone innevate", desierto = "Deserti", ciudad = "Roccaforti e città",
        subterranea = "Zone sotterranee", volcanica = "Zone vulcaniche",
    },
    weatherNames = { lluvia = "Pioggia", nieve = "Neve", arena = "Tempesta di sabbia", niebla = "Altro clima" },
    intro       = "Distintivi rotondi intorno alla minimappa: i tipi di zona in cui ti trovi e il meteo.",
    biome       = "Distintivi di bioma",
    biomeDesc   = "I tipi di zona in cui ti trovi (praterie, lande desolate...), un distintivo ciascuno accanto a quello giorno / notte della minimappa; se sono più di uno, proseguono verso il basso lungo il bordo della minimappa. Passaci sopra con il mouse per vederne il nome.",
    weather     = "Distintivi del meteo",
    weatherDesc = "Il meteo attuale (pioggia, neve, tempesta di sabbia...), sul lato sinistro della minimappa, speculare ai distintivi di bioma. Nessuno con il cielo sereno.",
    size        = "Dimensione",
    margin      = "Margine",
    gap         = "Spaziatura",
    preview     = "Anteprima",
    reset       = "Ripristina predefiniti",
    help        = "/biomebadges zone: dove ti trovi, i suoi tipi di zona e il meteo.",
    noKind      = "nessun tipo di zona noto",
    notListed   = "%s non è nell'elenco delle zone",
    clear       = "nessun distintivo (sereno)",
})
