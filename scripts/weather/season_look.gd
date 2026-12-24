extends Node
class_name SeasonLook
## Veste os mapas ao ar livre com as cores e os enfeites da estação. Só muda o desenho:
## nada disto é salvo nem ocupa lugar.

const SHADER := preload("res://resources/world/season.gdshader")
const DETAILS := "SeasonDetails"
const GRASS_LAYERS: Array[String] = ["Ground/Grass", "Ground/ForestFloor"]
const FOLIAGE_GROUPS: Array[String] = ["Trees", "Bushes", "TallGrass", "Flowers", "GrassTufts"]
const GRASS_SURFACE := &"grass"

@export var clock: GameClock

var _materials: Dictionary[Gradient, ShaderMaterial] = {}


func _ready() -> void:
	clock.season_changed.connect(func(_season: SeasonData) -> void: apply(get_tree().current_scene as WorldMap))


func apply(map: WorldMap) -> void:
	if map == null or not map.has_node(GRASS_LAYERS[0]):
		return
	var season := clock.season()
	for path in GRASS_LAYERS:
		var layer := map.get_node_or_null(path) as TileMapLayer
		if layer != null:
			layer.material = _material(season.grass, season)
	for group in FOLIAGE_GROUPS:
		var parent := map.get_node_or_null(group)
		if parent != null:
			for sprite: CanvasItem in parent.find_children("*", "Sprite2D", true, false):
				sprite.material = _material(season.foliage, season)
	_scatter(map, season)


func _material(colors: Gradient, season: SeasonData) -> ShaderMaterial:
	if colors == null:
		return null
	if not _materials.has(colors):
		var ramp := GradientTexture1D.new()
		ramp.gradient = colors
		var made := ShaderMaterial.new()
		made.shader = SHADER
		made.set_shader_parameter("ramp", ramp)
		made.set_shader_parameter("blossoms", season.recolors_blossoms)
		_materials[colors] = made
	return _materials[colors]


# Sempre nos mesmos lugares em cada mapa e estação. A terra da plantação fica livre.
func _scatter(map: WorldMap, season: SeasonData) -> void:
	var old := map.get_node_or_null(DETAILS)
	if old != null:
		map.remove_child(old)
		old.free()
	if season.ground_details.is_empty():
		return
	var details := Node2D.new()
	details.name = DETAILS
	details.z_index = -9
	details.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	map.add_child(details)
	var field := map.find_field()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([String(map.map_id), String(season.id)])
	for y in range(1, map.map_size_tiles.y - 1):
		for x in range(1, map.map_size_tiles.x - 1):
			if rng.randi_range(1, season.tiles_per_detail) != 1:
				continue
			var picture := season.ground_details[rng.randi_range(0, season.ground_details.size() - 1)]
			var at := Vector2(x, y) * WorldMap.TILE + Vector2(8, 8)
			if not _is_grass(map, at) or field != null and field.is_farmland(at):
				continue
			var sprite := Sprite2D.new()
			sprite.name = "Detail%dx%d" % [x, y]
			sprite.texture = picture
			sprite.position = at
			details.add_child(sprite)


# As beiradas do gramado também são "grama": só vale longe delas.
func _is_grass(map: WorldMap, at: Vector2) -> bool:
	for offset: Vector2 in [Vector2.ZERO, Vector2(-16, 0), Vector2(16, 0), Vector2(0, -16), Vector2(0, 16)]:
		if map.surface_of_tile(at + offset) != GRASS_SURFACE:
			return false
	return true
