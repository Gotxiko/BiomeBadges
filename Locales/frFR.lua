-- BiomeBadges — French, over the English baseline (Locales\enUS.lua).
local _, ns = ...

ns.Translate({ "frFR" }, {
    zoneNames = {
        pradera = "Prairies", paramo = "Terres désolées", embrujada = "Zones hantées", pantano = "Marais",
        montana = "Montagnes", nevada = "Zones enneigées", desierto = "Déserts", ciudad = "Forteresses et cités",
        subterranea = "Zones souterraines", volcanica = "Zones volcaniques",
    },
    weatherNames = { lluvia = "Pluie", nieve = "Neige", arena = "Tempête de sable", niebla = "Autre météo" },
    intro       = "Des insignes ronds autour de la minicarte : les types de zone où vous êtes, et la météo.",
    biome       = "Insignes de biome",
    biomeDesc   = "Les types de zone où vous êtes (prairies, terres désolées...), un insigne chacun à côté de l'insigne jour / nuit de la minicarte ; s'il y en a plusieurs, ils descendent le long du bord de la minicarte. Survolez-en un pour voir son nom.",
    weather     = "Insignes de météo",
    weatherDesc = "La météo actuelle (pluie, neige, tempête de sable...), sur le côté gauche de la minicarte, en miroir des insignes de biome. Aucun par temps clair.",
    size        = "Taille",
    margin      = "Marge",
    gap         = "Espacement",
    preview     = "Aperçu",
    reset       = "Rétablir les valeurs par défaut",
    help        = "/biomebadges zone : où vous êtes, ses types de zone et la météo.",
    noKind      = "aucun type de zone connu",
    notListed   = "%s n'est pas dans la liste des zones",
    clear       = "aucun insigne (temps clair)",
})
