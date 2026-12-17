# Asset inventory and licenses

This inventory reflects the organized asset tree. PNG contents are unchanged; filenames and folders use lowercase snake_case. Godot `.import` sidecars accompany imported sources to preserve UIDs and importer settings.

## Active Phase 03 resources
- Player: `assets/characters/player/tiny_farm_rpg/idle.png` and `walk.png`, used by `resources/player/tiny_farm_visual_profile.tres`.
- World art: `assets/environments/tilesets/tiny_farm_rpg/tileset_grass_spring.png`, `assets/environments/props/static/tiny_farm_rpg/road_copiar.png`, and `maple_tree.png`, used by `resources/world/tiny_farm_art_profile.tres`.
- Demo maps remain technical samples. No other assets are removed because they are currently unused.

## Organized categories
- `characters/player/`: Tiny Farm RPG character, plus original provisional direction reference.
- `environments/tilesets/`: Bloomseed sheets and Tiny Farm RPG grass.
- `environments/props/animated/` and `static/`: Bloomseed props and Tiny Farm RPG objects.
- `environments/structures/` and `interiors/`: Bloomseed/Tiny Farm structures and interiors, plus retained provisional interior.
- `mobs/animals/` and `creatures/`: Bloomseed and Tiny Farm animals, plus bat/slime sheets.
- `equipment/tools/`, `equipment/weapons/`: existing tool and weapon spritesheets.
- `items/crops/`: Tiny Farm RPG spring crops.
- `customization/hair/` and `clothes/`: MetroCity resources reserved for future use.
- `ui/icons/` and `ui/portraits/`: icon sheets and Tiny Farm RPG portrait.
- `licenses/`: source and license notes.

## Sources and terms
- Tiny Farm RPG, Maeve Devs: [official page](https://maevedevs.itch.io/farm-rpg). Commercial use and modification are permitted; redistribution of the pack/source assets is prohibited. Required requested credit: **Maeve Devs**. The pack files remain local and ignored by Git.
- Bloomseed, Cocophany: [official page](https://cocophany.itch.io/bloomseed). Credit: **Assets from Bloomseed by Cocophany**. Redistribution of the pack/source assets is prohibited. Environment assets are preserved.
- MetroCity, JIK-A-4: [official page](https://jik-a-4.itch.io/metrocity-free-topdown-character-pack). The source page marks CC0 1.0. Assets are retained for future use and remain ignored by Git.
- Kettoman: [official pack page](https://kettoman.itch.io/free-pixel-characters-pack-32x32). The four unreferenced player PNGs were removed after explicit user authorization; no other assets were removed.

The prototype remains functional-first. Third-party placeholder art can later be replaced with original art through the existing visual profiles.

## Active Phase 04 farm resources
- assets/environments/structures/tiny_farm_rpg/house.png: the manually authored House uses region Rect2(145,2.0098782,79,96.3792) from the 224x112 sheet. Credit: Maeve Devs.
- assets/environments/tilesets/bloomseed/water_tileset.png: 320x368 sheet; its 16x16 water surface cell supplies the river and pond. Credit: Assets from Bloomseed by Cocophany.
- assets/environments/tilesets/bloomseed/grass_tileset.png: 304x336 sheet; measured 16x16 soil cells supply dirt paths and shoreline. Credit: Assets from Bloomseed by Cocophany.
- Existing Tiny Farm RPG maple regions and Bloomseed bushes.png remain unchanged. All third-party source assets stay local under the existing asset policy.
- Editable map resources in `resources/world/tilesets/` reference these original sheets; reusable prop scenes in `scenes/objects/` reference the original maple, bushes, rocks, and farmhouse sprites. These `.tres` and `.tscn` files contain references and atlas regions only; no source PNG was edited or copied.
