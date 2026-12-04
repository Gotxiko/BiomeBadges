# Biome Badges

Shows which biome you're in and the current weather as badges around the minimap. For WoW Forever.

![Preview](Media/preview.gif)

WoW Forever has ten biomes: grasslands, wastelands, haunted zones, swamps, mountains, snowy zones, deserts, strongholds and cities, underground zones and volcanic zones. Some gear gets stronger in certain biomes or weather, but the game doesn't show which biome you're in. This addon does.

Biome badges go next to the day/night badge on the minimap and continue down its edge when a zone has more than one biome. The weather badge goes on the opposite side, and is hidden when the weather is clear. Hover a badge to see its name.

## Install

Get it from [CurseForge](https://www.curseforge.com/projects/1850757), or copy this folder into `Interface\AddOns\BiomeBadges`.

No other addons needed.

## Settings

Open them with `/biomebadges` (or `/biomes`), or from Options > AddOns > Biome Badges.

You can turn biome and weather badges on or off separately, and set their size, the margin from the day/night badge, and the gap between badges. The settings page shows a preview on a minimap that matches yours (Blizzard's, or FlareUI's if you use its minimap module).

`/biomebadges zone` prints your current zone, its biomes, and the weather.

## Missing or wrong zones

Biomes come from `Data\ZoneTypes.lua`. Each line is a zone's English name and its biomes (`grassland`, `wasteland`, `haunted`, `swamp`, `mountain`, `snowy`, `desert`, `city`, `underground`, `volcanic`). Subzones on the list take priority over the zone they're in.

`Data\ZoneAreaIDs.lua` maps each name to the game's area IDs, so zones are recognized in any client language. A zone without IDs is only recognized on English clients.

If you find a wrong or missing zone, open an issue or leave a comment on CurseForge.

## Translations

English, Spanish, German, French, Italian, Brazilian Portuguese, Russian, Korean, and Simplified and Traditional Chinese.

`Locales\enUS.lua` has every string. The other files in `Locales\` only override the strings they translate, so anything untranslated falls back to English.

## For addon authors

```lua
BiomeBadges.SetPriority(fn) -- fn() returns { [biome] = true }; those badges go first
BiomeBadges.Refresh()       -- update the badges now
BiomeBadges.ZoneIs(biome)   -- true if you're in a zone of that biome ("grassland", "wasteland", ...)
```

## License

MIT
