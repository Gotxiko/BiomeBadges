-- BiomeBadges — Spanish (Spain and Mexico), over the English baseline (Locales\enUS.lua).
local _, ns = ...

ns.Translate({ "esES", "esMX" }, {
    zoneNames = {
        grassland = "Praderas", wasteland = "Páramos", haunted = "Zonas embrujadas", swamp = "Pantanos",
        mountain = "Zonas montañosas", snowy = "Zonas nevadas", desert = "Desiertos", city = "Fortalezas y ciudades",
        underground = "Zonas subterráneas", volcanic = "Zonas volcánicas",
    },
    weatherNames = { rain = "Lluvia", snow = "Nieve", sandstorm = "Tormenta de arena", other = "Otro clima" },
    intro       = "Insignias redondas alrededor del minimapa: los tipos de zona en que estás y el clima.",
    biome       = "Insignias de bioma",
    biomeDesc   = "Los tipos de zona en que estás (praderas, páramos...), una insignia cada uno junto a la de día / noche del minimapa; si hay varias, siguen hacia abajo por el borde. Pasa el ratón por una para ver su nombre.",
    weather     = "Insignias de clima",
    weatherDesc = "El clima actual (lluvia, nieve, tormenta de arena...), en el lado izquierdo del minimapa, como reflejo de las de bioma. Ninguna con cielo despejado.",
    size        = "Tamaño",
    margin      = "Margen",
    gap         = "Separación",
    preview     = "Vista previa",
    reset       = "Restablecer",
    help        = "/biomebadges zone: dónde estás, sus tipos de zona y el clima.",
    noKind      = "ningún tipo de zona conocido",
    notListed   = "%s no está en la lista de zonas",
    clear       = "sin insignia (despejado)",
})
