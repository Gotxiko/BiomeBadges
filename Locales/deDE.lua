-- BiomeBadges — German, over the English baseline (Locales\enUS.lua).
local _, ns = ...

ns.Translate({ "deDE" }, {
    zoneNames = {
        pradera = "Grasland", paramo = "Ödland", embrujada = "Heimgesuchte Gebiete", pantano = "Sümpfe",
        montana = "Gebirge", nevada = "Verschneite Gebiete", desierto = "Wüsten", ciudad = "Festungen und Städte",
        subterranea = "Unterirdische Gebiete", volcanica = "Vulkanische Gebiete",
    },
    weatherNames = { lluvia = "Regen", nieve = "Schnee", arena = "Sandsturm", niebla = "Anderes Wetter" },
    intro       = "Runde Abzeichen um die Minikarte: die Gebietsarten, in denen du dich befindest, und das Wetter.",
    biome       = "Biom-Abzeichen",
    biomeDesc   = "Die Gebietsarten, in denen du dich befindest (Grasland, Ödland...), je ein Abzeichen neben dem Tag-/Nacht-Abzeichen der Minikarte; bei mehreren reihen sie sich am Rand der Minikarte nach unten. Fahre mit der Maus darüber, um den Namen zu sehen.",
    weather     = "Wetter-Abzeichen",
    weatherDesc = "Das aktuelle Wetter (Regen, Schnee, Sandsturm...), auf der linken Seite der Minikarte, gespiegelt zu den Biom-Abzeichen. Bei klarem Wetter keines.",
    size        = "Größe",
    margin      = "Rand",
    gap         = "Abstand",
    preview     = "Vorschau",
    reset       = "Standard wiederherstellen",
    help        = "/biomebadges zone: wo du bist, seine Gebietsarten und das Wetter.",
    noKind      = "keine bekannte Gebietsart",
    notListed   = "%s steht nicht in der Gebietsliste",
    clear       = "kein Abzeichen (klar)",
})
