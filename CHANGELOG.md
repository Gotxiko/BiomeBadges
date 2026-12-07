# Biome Badges

## 1.1.0

- **Edit Mode**: biome and weather badges are now in Blizzard's Edit Mode. Click a row for every setting: show, size, margin and gap all moved there.
- The Options > AddOns page is gone. `/biomebadges` lists the commands; `/biomebadges reset` resets every setting.
- **Lock to minimap**: untick it to drag biome or weather badges anywhere on screen and choose which way they grow (right, left, down or up). Size and gap still apply.
- **Animate**: turn the fade in / out off, or pick the way badges slide (automatic, right, left, down, up, or fade only).
- Like Blizzard's own Edit Mode settings, these are kept per Edit Mode layout. Your 1.0 settings carry over to every layout.
- Embeds LibEditMode by p3lim.

## 1.0.2

- Fixed compatibility with FlareUI's square minimap.

## 1.0.1

Code cleanup and correctness fixes.

## 1.0.0

First release.

- **Biome badges**: round badges beside the minimap's day / night badge for the kinds of zone you're in (grasslands, wastelands, haunted zones, swamps, mountains, snowy zones, deserts, strongholds and cities, underground and volcanic zones). With more than one, they go on down along the minimap's edge. Hover a badge for its name.
- **Weather badges**: the weather now (rain, snow, sandstorm, other) on the minimap's left side, mirroring the biome badges. Clear weather shows none.
- Badges slide in and out as you change zones or the weather changes, and follow the day / night badge wherever Edit Mode or another addon puts it.
- The strongholds and cities badge shows your own faction's banner.
- Settings page under Options > AddOns > Biome Badges (`/biomebadges` or `/biomes`): turn each kind of badge on or off, and set its size, margin and gap. A preview shows your choices on Blizzard's minimap, or on FlareUI's if its Minimap module is running.
- `/biomebadges zone` prints where you are, its kinds of zone and the weather.
- Every game language: English, Spanish, German, French, Italian, Brazilian Portuguese, Russian, Korean and Chinese (simplified and traditional). Zones are recognised in every language.
- Works on its own: needs no other addon.
