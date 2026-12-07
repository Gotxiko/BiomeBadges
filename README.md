# Biome Badges

Shows which biome you're in and the current weather as badges around the minimap. For WoW Forever.

![Preview](Media/preview.gif)

WoW Forever has ten biomes: grasslands, wastelands, haunted zones, swamps, mountains, snowy zones, deserts, strongholds and cities, underground zones and volcanic zones. Some gear gets stronger in certain biomes or weather, but the game doesn't show which biome you're in. This addon does.

Biome badges go next to the day/night badge on the minimap and continue down its edge when a zone has more than one biome. The weather badge goes on the opposite side, and is hidden when the weather is clear. Hover a badge to see its name.

## Install

Get it from [CurseForge](https://www.curseforge.com/projects/1850757), or copy this folder into `Interface\AddOns\BiomeBadges`.

No other addons needed. Edit Mode support uses the embedded [LibEditMode](https://github.com/p3lim-wow/LibEditMode) by p3lim.

## Settings

Every setting is in Edit Mode. Open it and click the biome or weather badges. Each row has:

- **Show**: turn the row on or off. A row that's off still shows in Edit Mode, faded, so you can turn it back on.
- **Lock to minimap**: the badges sit around the minimap. Untick it to drag the row anywhere and pick which way it grows (right, left, down or up).
- **Size**, **Margin** (from the day/night badge, on the minimap only) and **Gap** (between badges).
- **Animate** and **Slide**: turn off the fade in / out, or pick the way badges slide.

All of these are saved per Edit Mode layout.

`/biomebadges zone` prints your current zone, its biomes, and the weather. `/biomebadges reset` puts every setting back to its default.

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
