-- BiomeBadges — Korean, over the English baseline (Locales\enUS.lua).
local _, ns = ...

ns.Translate({ "koKR" }, {
    zoneNames = {
        pradera = "초원", paramo = "황무지", embrujada = "유령 출몰 지역", pantano = "늪지대",
        montana = "산악 지대", nevada = "설원", desierto = "사막", ciudad = "요새와 도시",
        subterranea = "지하 지역", volcanica = "화산 지대",
    },
    weatherNames = { lluvia = "비", nieve = "눈", arena = "모래폭풍", niebla = "기타 날씨" },
    intro       = "미니맵 주위의 둥근 배지: 현재 있는 지역의 종류와 날씨를 보여줍니다.",
    biome       = "생물군계 배지",
    biomeDesc   = "현재 있는 지역의 종류(초원, 황무지...)를 미니맵의 낮 / 밤 배지 옆에 하나씩 배지로 표시합니다. 여러 개일 때는 미니맵 가장자리를 따라 아래로 이어집니다. 배지에 마우스를 올리면 이름이 표시됩니다.",
    weather     = "날씨 배지",
    weatherDesc = "현재 날씨(비, 눈, 모래폭풍...)를 미니맵 왼쪽에 생물군계 배지와 대칭으로 표시합니다. 맑은 날씨에는 표시하지 않습니다.",
    size        = "크기",
    margin      = "여백",
    gap         = "간격",
    preview     = "미리보기",
    reset       = "기본값으로 초기화",
    help        = "/biomebadges zone: 현재 위치, 지역 종류와 날씨를 표시합니다.",
    noKind      = "알려진 지역 종류 없음",
    notListed   = "%s: 지역 목록에 없습니다",
    clear       = "배지 없음 (맑음)",
})
