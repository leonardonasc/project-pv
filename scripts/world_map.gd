extends Node2D
class_name WorldMap

@export var map_id: StringName = &"test_meadow"
@export var map_size_tiles := Vector2i(36, 24)
@export var spawn_points: Dictionary = {"start": Vector2i(4, 4), "from_second": Vector2i(31, 18)}
@export_enum("none", "left", "right") var passage_direction: String = "none"
@export_range(1, 22, 1) var passage_center_tile: int = 12
@export var art_profile: WorldArtProfile = preload("res://resources/world/tiny_farm_art_profile.tres")

const TILE := 16
const TILE_GRASS := Vector2i(9, 2)
const ROAD_CELLS := [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)]
const TREE_BASE_COLLISION_SIZE := Vector2(11, 3)
const TREE_BASE_COLLISION_OFFSET := Vector2(0.5, -4.5)

var layers: Dictionary = {}


func _ready() -> void:
	_build_layers()
	_build_map()
	get_viewport().size_changed.connect(_fill_ground_margin)
	_build_bounds()
	var player := find_child("Player", true, false) as PlayerController
	if player != null:
		player.position = world_spawn(&"start")
		_apply_camera_limits(player)


func world_spawn(point: StringName) -> Vector2:
	var cell: Vector2i = spawn_points.get(point, spawn_points.get("start", Vector2i(2, 2)))
	return (Vector2(cell) + Vector2(0.5, 0.5)) * TILE + Vector2(0, TILE)


func _build_layers() -> void:
	y_sort_enabled = true
	for layer_name in ["Terrain", "Paths", "Decoration", "Vegetation", "Solids"]:
		var layer := TileMapLayer.new()
		layer.name = layer_name
		layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		layer.z_index = -20 if layer_name == "Terrain" else (-10 if layer_name == "Paths" else (-5 if layer_name == "Decoration" else 0))
		if layer_name in ["Vegetation", "Solids"]:
			layer.y_sort_enabled = true
		add_child(layer)
		layers[layer_name] = layer
	var grass_source := _atlas_source(art_profile.grass_tileset)
	var road_source := _atlas_source(art_profile.road_tileset)
	for layer_name in ["Terrain", "Paths", "Decoration", "Vegetation", "Solids"]:
		var tile_set := TileSet.new()
		tile_set.tile_size = Vector2i(TILE, TILE)
		if layer_name == "Terrain":
			tile_set.add_source(grass_source, 0)
		elif layer_name == "Paths":
			tile_set.add_source(road_source, 1)
		(layers[layer_name] as TileMapLayer).tile_set = tile_set


func _atlas_source(texture: Texture2D) -> TileSetAtlasSource:
	var source := TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = Vector2i(TILE, TILE)
	var size := texture.get_size()
	assert(int(size.x) % TILE == 0 and int(size.y) % TILE == 0, "Atlas dimensions must align to 16 px cells: " + texture.resource_path)
	for y in range(int(size.y) / TILE):
		for x in range(int(size.x) / TILE):
			source.create_tile(Vector2i(x, y))
	return source


func _build_map() -> void:
	_fill_ground_margin()
	if map_id == &"test_grove":
		_build_grove_demo()
	else:
		_build_clearing_demo()
	_build_map_indicators()


func _build_clearing_demo() -> void:
	# A winding cobblestone trail joins the spawn to the east passage.
	_fill_path(Rect2i(4, 5, 7, 2))
	_fill_path(Rect2i(9, 6, 2, 4))
	_fill_path(Rect2i(10, 8, 8, 2))
	_fill_path(Rect2i(16, 9, 2, 4))
	_fill_path(Rect2i(17, 11, 6, 2))
	_fill_path(Rect2i(21, 11, 2, 2))
	_fill_path(Rect2i(22, 11, 13, 2))
	_add_tree(Vector2i(8, 7), 0)
	_add_tree(Vector2i(25, 5), 0)
	_add_tree(Vector2i(26, 17), 0)
	_add_tree(Vector2i(12, 14), 1)
	_add_tree(Vector2i(22, 7), 1)
	_add_obstacle(Vector2(328, 192))


func _build_grove_demo() -> void:
	# Denser clusters and a short return trail distinguish the second test map.
	_fill_path(Rect2i(1, 6, 5, 2))
	_fill_path(Rect2i(4, 5, 2, 3))
	_fill_path(Rect2i(4, 7, 2, 2))
	for cell in [Vector2i(7, 1), Vector2i(14, 0), Vector2i(23, 2), Vector2i(5, 10), Vector2i(14, 9), Vector2i(23, 10), Vector2i(9, 15), Vector2i(20, 15)]:
		_add_tree(cell, 0)
	for cell in [Vector2i(11, 5), Vector2i(18, 6), Vector2i(27, 7), Vector2i(4, 15), Vector2i(17, 14), Vector2i(26, 16)]:
		_add_tree(cell, 1)
	_add_obstacle(Vector2(208, 208))
	_add_obstacle(Vector2(400, 112))


func _fill_path(rect: Rect2i) -> void:
	var paths: TileMapLayer = layers.Paths
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var cell := Vector2i(x, y)
			var atlas_cell: Vector2i = ROAD_CELLS[posmod(x * 17 + y * 31 + x * y * 3, ROAD_CELLS.size())]
			paths.set_cell(cell, 1, atlas_cell)


func _build_map_indicators() -> void:
	var hud := CanvasLayer.new()
	hud.name = "DemoMapIndicators"
	hud.layer = 10
	add_child(hud)
	var title := Label.new()
	title.name = "MapName"
	title.text = "MAPA 02 | BOSQUE DE TESTE" if map_id == &"test_grove" else "MAPA 01 | CLAREIRA"
	title.position = Vector2(8, 8)
	_configure_indicator(title)
	hud.add_child(title)
	var passage := Label.new()
	passage.name = "PassageHint"
	passage.text = "< RETORNO: MAPA 01" if passage_direction == "left" else "SAIDA > MAPA 02"
	passage.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT if passage_direction == "left" else Control.PRESET_CENTER_RIGHT)
	passage.position = Vector2(8, -10) if passage_direction == "left" else Vector2(-150, -10)
	passage.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if passage_direction == "left" else HORIZONTAL_ALIGNMENT_RIGHT
	_configure_indicator(passage)
	hud.add_child(passage)


func _configure_indicator(label: Label) -> void:
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", Color("fff1cf"))
	label.add_theme_color_override("font_outline_color", Color("302b35"))
	label.add_theme_constant_override("outline_size", 2)
	label.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _fill_ground_margin() -> void:
	if not layers.has("Terrain"):
		return
	var player := find_child("Player", true, false) as PlayerController
	var min_zoom := player.minimum_camera_zoom if player != null else 1.0
	var viewport_size := get_viewport_rect().size
	var padding := Vector2i(ceili(viewport_size.x / min_zoom / TILE / 2.0) + 1, ceili(viewport_size.y / min_zoom / TILE / 2.0) + 1)
	var terrain: TileMapLayer = layers.Terrain
	for y in range(-padding.y, map_size_tiles.y + padding.y):
		for x in range(-padding.x, map_size_tiles.x + padding.x):
			var cell := Vector2i(x, y)
			if terrain.get_cell_source_id(cell) == -1:
				terrain.set_cell(cell, 0, art_profile.grass_tile)


func _add_tree(cell: Vector2i, region_index: int) -> void:
	var region: Rect2i = art_profile.tree_regions[region_index]
	var foot := Vector2(cell * TILE) + Vector2(16, 48)
	var sprite := Sprite2D.new()
	sprite.name = "Tree_%d_%d" % [cell.x, cell.y]
	sprite.texture = art_profile.maple_tree_sheet
	sprite.region_enabled = true
	sprite.region_filter_clip_enabled = true
	sprite.region_rect = Rect2(region)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = foot
	sprite.offset = Vector2(0, -24)
	sprite.y_sort_enabled = true
	add_child(sprite)
	_add_trunk(cell, foot)


func _add_trunk(cell: Vector2i, foot: Vector2) -> void:
	var trunk := StaticBody2D.new()
	trunk.name = "TreeTrunk_%d_%d" % [cell.x, cell.y]
	trunk.position = foot
	trunk.collision_layer = 1
	trunk.collision_mask = 1
	trunk.y_sort_enabled = true
	add_child(trunk)
	var shape := CollisionShape2D.new()
	shape.name = "TrunkCollision"
	var rectangle := RectangleShape2D.new()
	rectangle.size = TREE_BASE_COLLISION_SIZE
	shape.shape = rectangle
	shape.position = TREE_BASE_COLLISION_OFFSET
	trunk.add_child(shape)


func _add_obstacle(position_px: Vector2) -> void:
	var region: Rect2i = art_profile.tree_regions[1]
	var body := StaticBody2D.new()
	body.name = "SolidObstacle"
	body.position = position_px
	body.collision_layer = 1
	body.collision_mask = 1
	body.y_sort_enabled = true
	add_child(body)
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = TREE_BASE_COLLISION_SIZE
	shape.shape = rectangle
	shape.position = TREE_BASE_COLLISION_OFFSET
	body.add_child(shape)
	var visual := Sprite2D.new()
	visual.name = "ObstacleTree"
	visual.texture = art_profile.maple_tree_sheet
	visual.region_enabled = true
	visual.region_filter_clip_enabled = true
	visual.region_rect = Rect2(region)
	visual.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visual.offset = Vector2(0, -24)
	body.add_child(visual)


func _build_bounds() -> void:
	var size := Vector2(map_size_tiles) * TILE
	_add_boundary(Rect2(0, 0, size.x, TILE))
	_add_boundary(Rect2(0, size.y - TILE, size.x, TILE))
	var passage_center := passage_center_tile * TILE
	var opening_half := 32.0
	var opening_top := passage_center - opening_half
	var opening_bottom := passage_center + opening_half
	if passage_direction == "left" or passage_direction == "right":
		var wall_x := 0.0 if passage_direction == "left" else size.x - TILE
		var opposite_wall_x := size.x - TILE if passage_direction == "left" else 0.0
		_add_boundary(Rect2(opposite_wall_x, TILE, TILE, size.y - 2 * TILE))
		if opening_top > TILE:
			_add_boundary(Rect2(wall_x, TILE, TILE, opening_top - TILE))
		if opening_bottom < size.y - TILE:
			_add_boundary(Rect2(wall_x, opening_bottom, TILE, size.y - TILE - opening_bottom))
	else:
		_add_boundary(Rect2(0, TILE, TILE, size.y - 2 * TILE))
		_add_boundary(Rect2(size.x - TILE, TILE, TILE, size.y - 2 * TILE))


func _add_boundary(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.name = "MapBoundary"
	body.add_to_group("map_bounds")
	body.position = rect.position + rect.size * 0.5
	body.collision_layer = 1
	body.collision_mask = 1
	add_child(body)
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = rect.size
	shape.shape = rectangle
	body.add_child(shape)


func camera_limits() -> Rect2i:
	return Rect2i(Vector2i.ZERO, map_size_tiles * TILE)


func _apply_camera_limits(player: PlayerController) -> void:
	var limits := camera_limits()
	player.camera.limit_left = limits.position.x
	player.camera.limit_top = limits.position.y
	player.camera.limit_right = limits.end.x
	player.camera.limit_bottom = limits.end.y
	player.camera.limit_smoothed = false
