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
All regions are atlas references; no source PNG was edited or copied.
- Bloomseed (credit: **Assets from Bloomseed by Cocophany**): `tilesets/bloomseed/grass_tileset.png` (soil, light grass, dark grass), `tilesets/bloomseed/water_tileset.png` (animated shore, depth, glints), `props/animated/water_props/all_water_props.png` (lilies, water rocks), and `props/static/bloomseed/` `trees`, `bushes`, `rocks`, `stumps`, `wood`, `all_props` (barrels and crates).
- Tiny Farm RPG (credit: **Maeve Devs**): `structures/tiny_farm_rpg/house.png` as separate wall, chimney, window, door and step regions; `props/static/tiny_farm_rpg/maple_tree.png`; `props/static/tiny_farm_rpg/fence_s_copiar.png`.

## Active Phase 05 resources
- Footsteps SFX Lite, Walrus Sound Queen: [official page](https://walrussoundqueen.itch.io/footsteps-sfx). Commercial use and editing allowed; redistributing the files on their own is prohibited; credit appreciated: **Footsteps by Walrus Sound Queen**. 20 WAV files in `assets/audio/sfx/footsteps/walrus_sound_queen/`; the same 20 sounds as OGG in `assets/audio/unused_formats/footsteps_sfx_lite_ogg/`, not imported. License and credits in `assets/licenses/footsteps_sfx_lite/`.
- From this pack only carpet is in use; the other surfaces are reserved.
- WASD Sound, free footstep bundle: commercial use and in-project editing allowed; redistributing the files on their own and AI training prohibited; credit appreciated: **Sound effects by WASD Sound**. 144 WAV files in `assets/audio/sfx/footsteps/wasd_sound/` (dirt, grass, stone, wood; walk, run, sneak, shuffle, jump, drop; six samples each). Walk and run are the main footsteps; the other actions are reserved. Original Unity files in `assets/audio/unused_formats/wasd_sound_unity/`, not imported. License in `assets/licenses/wasd_sound/`.
- House interior: `interiors/tiny_farm_rpg/interior.png` (furniture and decor) and `props/animated/tiny_farm_rpg/chest.png`, credit **Maeve Devs**; `structures/bloomseed/walls_and_floors.png` (walls and floor), credit **Assets from Bloomseed by Cocophany**.
- New files arrive through `assets/pre-assets/`; the procedure is in `AGENTS.md`.

## Active Phase 06 and 07 resources
- Tools: `equipment/tools/` (wood tier in use; iron and gold reserved) and `ui/icons/equipment/tool_icons.png`. They came with the project's existing pack; confirm their source page before publishing a build.
- Prepared soil: `environments/tilesets/bloomseed/tilled_ground_tileset.png`. Wood and stone icons reuse `wood.png` and `rocks.png`. Credit **Assets from Bloomseed by Cocophany**.
- Tool sounds: WASD Sound drop and shuffle samples; the watering can uses the Walrus Sound Queen puddle step.
- `resources/ui/digits.png` was drawn for this project and is tracked by Git. The panel, buttons, check boxes, gear and active slot of the previous interfaces are no longer used: they are kept in `assets/ui/gui/previous_interface/`, outside Git.

## Active Phase 08 resources
- `items/crops/tiny_farm_rpg/spring_crops.png` (Tiny Farm RPG): growth stages, seed packets and produce for potato, onion and strawberry. The fourth crop on the sheet (white root) is unused.
- `environments/props/animated/tiny_farm_rpg/chest.png` (Tiny Farm RPG): closed and open chest.
- WASD Sound samples reused for planting (`dirt_shuffle`), harvesting (`grass_shuffle`) and the chest (`wood_drop`).
- Status panel, energy bar and buttons are drawn by the project.

## Playtest adjustments (2026-12-23)
- `assets/pre-assets/` was checked: no new files.
- `equipment/tools/pickaxe/pickaxe_iron_*.png` and the iron pickaxe in `tool_icons.png` are now in use, for the test pickaxe.
- WASD Sound `wood_drop_01` and `dirt_walk_01` are also the volume samples in the settings menu.

## Second playtest (2026-12-23)
| Pack | Author and source | Terms | Location | In use |
|---|---|---|---|---|
| Controller & Keyboard Icons | Vryell, https://vryell.itch.io/controller-keyboard-icons | Personal and commercial use; credit optional; no resale or redistribution | `assets/ui/input/vryell/` | `kb_light_all.png` and `mouse.png` (16x16 cells). Gamepad, cursor and dark sheets are kept for later. |
| Bubble Emotes | Kicked-in-Teeth, https://kicked-in-teeth.itch.io/emoticons | CC BY-SA, version not stated; commercial use and editing allowed; **credit required** | `assets/ui/emotes/kicked_in_teeth/` | `bubble_emotes.png` (192x208, 16x16 cells, 3 frames per emote), also the sun and moon of the clock. |

- `MiniOdyssey-UI-FreeVersion-Sheet.png` stays in `assets/pre-assets/`: no author or licence was found. Not used.
- `resources/ui/mouse_right.png`, drawn for the project, was removed: replaced by the Vryell icon.

## Third playtest (2026-12-23): keyboard keys
| Pack | Author and source | Terms | Location | In use |
|---|---|---|---|---|
| Simple Keys | beamedeighth, https://beamedeighth.itch.io/simplekeys-animated-pixel-keyboard-keys | Personal and commercial use; credit appreciated; selling prohibited; no licence name, redistribution not mentioned (kept out of Git) | `assets/ui/input/simple_keys/` | `classic_light/`: 65 PNG, one per key (17x16; wider for Shift, Ctrl, Space and others). |

- The other 480 files (dark and Jumbo versions, animated sheets, Aseprite sources) are in `simple_keys/source/`, behind a `.gdignore`, not imported. All 545 files were checked by hash after the move; none duplicates another asset.
- Names are snake_case: `ARROWUP.png` -> `arrow_up.png`, `Single PNGs/` -> `single/`. The pack has no licence file; the terms on its page are in `assets/licenses/beamedeighth_simple_keys/`.
- Only PC keys were replaced (`scripts/ui/input_icons.gd`). The pack has no Esc, F1 to F12, minus, Insert, Delete, Home or End: those still use the Vryell sheet, as do the mouse icons.
- `MiniOdyssey-UI-FreeVersion-Sheet.png` is no longer in `assets/pre-assets/` nor anywhere in the project.
- Fences use the same Tiny Farm RPG sheet as before (`fence_s_copiar.png`), now one object per tile. The plant fibre icon is a temporary region of `tileset_grass_spring.png`. Breaking and collecting sounds reuse the WASD Sound footstep files.

## Interface font (2026-12-23)
- monogram, by Vinícius Menézio (datagoblin), https://datagoblin.itch.io/monogram. CC0; credit not required. Downloaded from the author's page with the user's authorization.
- `assets/ui/fonts/datagoblin_monogram/monogram_extended.ttf` is the only file in use, set in `pokevalley_theme.tres`. It has every character used by the interface. Imported without antialiasing, hinting, subpixel positioning or system fallback.
- The rest of the pack is in `source/`, behind a `.gdignore`. Credits in `assets/licenses/datagoblin_monogram/`.

## Interface packs, economy and regions (2026-12-23)
| Pack | Author and source | Terms | Location | In use |
|---|---|---|---|---|
| UI assets pack 2 | Dogobongocat, https://dogobongocat.itch.io/ui-assets-pack-2 | CC0 1.0 | `assets/ui/gui/dogobongocat/` | Windows, buttons, sky paintings, coin (`books_and_more.png`, 401,209 14x14). The unused files are in `source/`. |
| Modular Inventory Sprites | Bragorn, https://bragorn.itch.io/modular-inventory-sprites | CC BY 4.0, **credit required** | `assets/ui/gui/bragorn/` | `resources/ui/slot.png`, on the shop signs. The slots now use Sunnyside World. |

Provisional art derived or drawn for the project, to be replaced:
- `assets/characters/player/tiny_farm_rpg/carry_*.png`: raised arms, derived from the Tiny Farm RPG player.
- `assets/characters/npcs/provisional/*.png`: the two merchants are the player sheet with other colours (Tiny Farm RPG, Maeve Devs).
- `assets/environments/structures/tiny_farm_rpg/provisional/house_*.png`: `house.png` with other roof colours.
- `resources/world/vegetation/tall_grass_*.png`: drawn for the project.
- The plaza uses the stones of `road_copiar.png` and the bridge the floor of the house.
- The coin sound is a Walrus Sound Queen step (`concrete_walk_01`) at a higher pitch.
- Withered crops are the living drawings recoloured by `resources/crops/withered.gdshader`.

Basic Pixel Health bar and Scroll bar (BDragon1727, https://bdragon1727.itch.io/basic-pixel-health-bar-and-scroll-bar): bars, buttons, frames, stars, hearts and badges. Kept in `assets/ui/gui/bdragon1727/source/`, behind a `.gdignore`, **not in use**: its metallic style differs from the current windows. `00.png` to `07.png` and `All.png` became `pixel_ui_*.png`. Before a commercial release that uses it, the author asks for a contribution of any value.

## Character, houses, seasons and sound (2026-12-23)
| Pack | Author and source | Terms | Location | In use |
|---|---|---|---|---|
| Top-Down Retro Interior | Penzilla, https://penzilla.itch.io/top-down-retro-interior | Royalty free; US$ 8 for commercial use; **credit required** | `assets/environments/interiors/penzilla/` | The furniture of the farmhouse and of the five village houses. `chairs.png` is derived: the wooden chair with a mirrored left side. |
| Cozy Clothes Icons | Pixel-Banner, https://pixel-banner.itch.io/cozy-clothes-icons-pixel-art | Personal and commercial; no redistribution, even modified | `assets/customization/clothes/pixel_banner/` | Not in use: the character editor was removed. |
| Pixel Farm Seasons Tileset Vol. 2 | reodesuxz, https://reodesuxz.itch.io/free-pixel-farm-seasons-tileset-vol-2-16x16 | Personal and commercial; no redistribution or AI training | `assets/environments/seasons/reodesuxz/` | Filed, not in use: the user preferred the ground without them. |
| Male and female bases | Craftpix | **Not verified**: the pack only links to a page that refused the automated visit | `assets/characters/player/craftpix/source/` | Not in use: the character editor was removed. |
| Basic Pixel Health bar | BDragon1727 (see above) | Non-commercial | `assets/ui/gui/bdragon1727/pixel_ui_04.png` | Not in use: replaced by Sunnyside World. |

Generated from these packs, provisional and kept out of Git:
- `assets/characters/player/craftpix/source/customization_off/` (**not in use**, with the scripts of the editor, behind a `.gdignore`): skins, hair and worn clothes, one 896x96 sheet per option (28 frames of 32x32 by down, up and right). Craftpix has no hair or clothes and Pixel-Banner only has icons, so the worn drawings take the colours of the icons. The raised arms were also drawn.
- `assets/generated/world_map/*.png`: pictures of the maps, made by `scripts/dev/render_map_pictures.gd`.

`resources/items/tools/world_map.png` was drawn for the project. The season tiles are filed but not in use. The greens of the Bloomseed trees and bushes are recoloured by `resources/world/season.gdshader`.

Background sounds: added by the user on 2026-12-23 to `assets/audio/ambience/`. Personal use only; **terms not verified**; never to be redistributed. The names match the five videos the user chose, but the source of each file was not confirmed.
| File | Length | Video chosen for it |
|---|---|---|
| `day.mp3` | 18:47 | youtube z3sFgl_kw0o |
| `night.mp3` | 3:00 | youtube Am7YlqM6WCc |
| `rain.mp3` | 1:44 | youtube C-hzP3mOBGY |
| `thunder.mp3` | 1:00 | youtube xK_m77VZYnc |
| `snow.mp3` | 0:53 | youtube UxFH72V5nPc |
| `night-forest.mp3` | 2:00 | unknown; not in use |

`Ambience.GAINS` evens out their volumes; the files are unchanged.

## Ground, interface and furniture (2026-12-23)
| Pack | Author and source | Terms | Location | In use |
|---|---|---|---|---|
| Super Retro World, Exterior Pack (free version) | Gif, https://farm-animal.itch.io/exterior-pack | Personal and commercial; no redistribution; **credit required**: Gif, Noiracide, Romi | `assets/environments/tilesets/super_retro_world/` | Grass and dirt of every outdoor map, in `farm_ground.png`. |
| Sunnyside World V2.1 | danieldiggle, https://danieldiggle.itch.io/sunnyside | Personal and commercial; no repackaging | `assets/ui/gui/sunnyside/` | Bars, their symbols, slots, selection corners and target marker. |
| Traditional Japanese Buildings (demo) | vectoraith, https://vectoraith.itch.io/traditional-japanese-buildings-tileset-pack | Personal and commercial; no redistribution | `assets/environments/structures/vectoraith/source/` | Not in use: waiting for the choice of houses. |

The original zips are in each `source/` folder, behind a `.gdignore`. Derived art, provisional:
- `farm_ground.png` has the layout of the Bloomseed `grass_tileset.png`, so no map changed. The free pack only has light grass and a dirt path: the dark grass is recoloured and the small tufts and dirt marks keep the Bloomseed shapes. To go back, point `farm_grass.tres` and `farm_soil.tres` to the Bloomseed sheet.
- `slot.png`, `slot_active.png` and `selection.png` were assembled from the Sunnyside pieces.

Penzilla has no bed and no chest, so those two are still Tiny Farm RPG, like the windows.

## Workbench, vegetation, buildings and font (2026-12-23)
| Pack | Author and source | Terms | Location | In use |
|---|---|---|---|---|
| Clover Valley V2 Free | Josee, https://n3cloud.itch.io/clover-valley-1616-farming-rpg-asset-pack | **Non-commercial only**; editing allowed; no redistribution | `assets/environments/props/static/clover_valley/` | Workbench: `objects.png`, region 16,6 16x26. Farmhouse: `assets/environments/structures/clover_valley/premade_buildings.png`, region 104,15 64x68 (small wooden house with a red roof). |
| Pocket Creature Tamer DEMO | Josee, https://n3cloud.itch.io/pocket-creature-tamer-adventure-kit-16-x16-rpg-asset-pack | **Non-commercial only**; editing allowed; no redistribution | `assets/environments/props/static/pocket_creature_tamer/`, `assets/environments/structures/pocket_creature_tamer/` | Bush, flowers and grass tufts of the outdoor maps; the shops and the village houses. |
| Super Mario Bros. NES | TheWolfBunny (FontStruct) | Open Font License, according to the file; the name and style are Nintendo's, so personal use only | `assets/ui/fonts/thewolfbunny/` | Font of the whole interface, through the theme. Only sizes that are multiples of 8. |

- `grass_details.png` is derived: the marks of the pack's grass tiles, without their background.
- The demo has no trees; the paid version does. The trees are still Bloomseed.
- The other files of both packs stay in the zips, in each `source/` folder.
- Replaced and kept, not in use: Tiny Farm RPG `house.png` and its recoloured versions, and the monogram font.

## Coins (2026-12-23)
- Animated pixel coins, by TotusLotus: https://totuslotus.itch.io/pixel-coins. Terms on the page: "For personal and commercial use"; credit optional. Editing and redistribution are not mentioned, so the files are not redistributed.
- Location: `assets/ui/icons/totuslotus/`. Six horizontal strips with a spinning coin, 16 and 20 px high. In use: first frame of `coin3_16x16.png` (region 1,1 14x14) as the money icon, through `resources/economy/currency.tres`. The others are not in use.

## Sprout Lands (2026-12-23)
| Pack | Author and source | Terms | Location | In use |
|---|---|---|---|---|
| Sprout Lands, Sorry Pack | Cup Nooble, https://cupnooble.itch.io/sorry-package | **Non-commercial only**; editing allowed; no redistribution; **credit required**: "Assets - From: Sprout Lands - By: Cup Nooble" | `cup_nooble/` folders under `assets/environments/{structures,dungeon,props/static,tilesets}` and `assets/characters/npc` | Grass, trees, bushes, stumps, flowers and tufts of the outdoor maps; shops and houses A, B and C; picnic, beehives and water lilies; the test dungeon. |
| Sprout Lands, UI Pack (Basic) | Cup Nooble, https://cupnooble.itch.io/sprout-lands-ui-pack | **Non-commercial only**; editing allowed; no redistribution | `assets/ui/gui/sprout_lands/` | HUD, menus and windows. |

Derived art, in `derived/` folders:
- `farm_ground.png` keeps the layout of the previous sheet, so no map had to be repainted. Whole tiles come from `grass_tile_layers3.png` and `grass_tile_layers4.png`; the edges are the previous ones in the new colors.
- `water.png` and `water_props.png`: the Bloomseed water in the pack's colors, with its water lilies.
- `ground_plants.png`: flowers and tufts of the grass tiles, without their background.
- `resources/world/vegetation/tall_grass_*.png` were recolored too.

- `assets/ui/gui/sprout_lands/derived/`: 36 pieces cut from the UI pack (windows, buttons, slots, bars, sliders, sky dial, pointer) and used by `pokevalley_theme.tres`.

Not filed one by one, only in the zip in `source/`: audio, Halloween, ocean and winter files, and the tree animations. The characters of the pack are filed and not in use.
Replaced and kept, not in use: Super Retro World ground, Bloomseed trees and bushes, Pocket Creature Tamer vegetation and buildings. The farmhouse is still the Clover Valley one; rocks, logs, crates, barrels and fences did not change.

## HUD bars (2026-12-23)
- `bar_upright.png`, `vital_health.png`, `vital_stamina.png` and `vital_water.png`, in `assets/ui/gui/sprout_lands/derived/`, were drawn for the project with the Sprout Lands UI frame colours.

## Cozy People, free version (2026-12-23)
- shubibubi, https://shubibubi.itch.io/cozy-people. Free version: **non-commercial** projects only; editing allowed; redistribution prohibited, even modified; credit appreciated.
- Location: `assets/characters/npc/shubibubi/`. `cozy_people_walk_side.png` has 8 frames of 32x32 per row: body, hair, shirt, pants, shoes and pumpkin hat, in layers, each walking right and left.
- Not in use: it only walks sideways, and the game's NPCs need front and back too. The full version (US$ 3.99) has more animations and clothes.
