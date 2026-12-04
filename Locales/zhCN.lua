-- BiomeBadges — Chinese (simplified), over the English baseline (Locales\enUS.lua).
local _, ns = ...

ns.Translate({ "zhCN" }, {
    zoneNames = {
        pradera = "草原", paramo = "荒原", embrujada = "闹鬼区域", pantano = "沼泽",
        montana = "山地", nevada = "雪原", desierto = "沙漠", ciudad = "要塞与城市",
        subterranea = "地下区域", volcanica = "火山区域",
    },
    weatherNames = { lluvia = "雨", nieve = "雪", arena = "沙尘暴", niebla = "其他天气" },
    intro       = "小地图周围的圆形徽章：你所在区域的类型，以及当前天气。",
    biome       = "生态徽章",
    biomeDesc   = "你所在区域的类型（草原、荒原……），每种一个徽章，位于小地图昼夜徽章旁；有多个时沿小地图边缘向下排列。鼠标悬停可查看名称。",
    weather     = "天气徽章",
    weatherDesc = "当前天气（雨、雪、沙尘暴……），显示在小地图左侧，与生态徽章对称。晴天时不显示。",
    size        = "大小",
    margin      = "边距",
    gap         = "间距",
    preview     = "预览",
    reset       = "恢复默认设置",
    help        = "/biomebadges zone：显示你所在位置、区域类型和天气。",
    noKind      = "无已知区域类型",
    notListed   = "%s 不在区域列表中",
    clear       = "无徽章（晴天）",
})
