-- BiomeBadges — Brazilian Portuguese, over the English baseline (Locales\enUS.lua).
local _, ns = ...

ns.Translate({ "ptBR" }, {
    zoneNames = {
        grassland = "Pradarias", wasteland = "Ermos", haunted = "Zonas assombradas", swamp = "Pântanos",
        mountain = "Montanhas", snowy = "Zonas nevadas", desert = "Desertos", city = "Fortalezas e cidades",
        underground = "Zonas subterrâneas", volcanic = "Zonas vulcânicas",
    },
    weatherNames = { rain = "Chuva", snow = "Neve", sandstorm = "Tempestade de areia", other = "Outro clima" },
    intro       = "Insígnias redondas ao redor do minimapa: os tipos de zona em que você está e o clima.",
    biome       = "Insígnias de bioma",
    biomeDesc   = "Os tipos de zona em que você está (pradarias, ermos...), uma insígnia cada ao lado da insígnia de dia / noite do minimapa; se houver mais de uma, elas seguem para baixo pela borda do minimapa. Passe o mouse sobre uma para ver o nome.",
    weather     = "Insígnias de clima",
    weatherDesc = "O clima atual (chuva, neve, tempestade de areia...), no lado esquerdo do minimapa, espelhando as insígnias de bioma. Nenhuma com tempo limpo.",
    size        = "Tamanho",
    margin      = "Margem",
    gap         = "Espaçamento",
    preview     = "Pré-visualização",
    reset       = "Restaurar padrões",
    help        = "/biomebadges zone: onde você está, seus tipos de zona e o clima.",
    noKind      = "nenhum tipo de zona conhecido",
    notListed   = "%s não está na lista de zonas",
    clear       = "nenhuma insígnia (tempo limpo)",
})
