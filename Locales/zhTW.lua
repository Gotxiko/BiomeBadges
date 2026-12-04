-- BiomeBadges — Chinese (traditional), over the English baseline (Locales\enUS.lua).
local _, ns = ...

ns.Translate({ "zhTW" }, {
    zoneNames = {
        pradera = "草原", paramo = "荒原", embrujada = "鬧鬼區域", pantano = "沼澤",
        montana = "山地", nevada = "雪原", desierto = "沙漠", ciudad = "要塞與城市",
        subterranea = "地下區域", volcanica = "火山區域",
    },
    weatherNames = { lluvia = "雨", nieve = "雪", arena = "沙塵暴", niebla = "其他天氣" },
    intro       = "小地圖周圍的圓形徽章：你所在區域的類型，以及目前的天氣。",
    biome       = "生態徽章",
    biomeDesc   = "你所在區域的類型（草原、荒原……），每種一個徽章，位於小地圖晝夜徽章旁；有多個時沿小地圖邊緣向下排列。滑鼠游標停留可查看名稱。",
    weather     = "天氣徽章",
    weatherDesc = "目前的天氣（雨、雪、沙塵暴……），顯示在小地圖左側，與生態徽章對稱。晴天時不顯示。",
    size        = "大小",
    margin      = "邊距",
    gap         = "間距",
    preview     = "預覽",
    reset       = "恢復預設值",
    help        = "/biomebadges zone：顯示你所在位置、區域類型和天氣。",
    noKind      = "無已知區域類型",
    notListed   = "%s 不在區域列表中",
    clear       = "無徽章（晴天）",
})
