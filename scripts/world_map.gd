extends Node2D
class_name WorldMap
## Base de todo mapa jogável. O conteúdo é composto no editor; este script só
## posiciona o jogador e ajusta a câmera ao tamanho do mapa.

const TILE := 16
const DEFAULT_ENTRY := &"start"

## Identificador estável do mapa, usado nas transições e, no futuro, nos saves.
@export var map_id: StringName = &"test_meadow"
## Área visível pela câmera, em tiles, a partir da origem do mapa.
@export var map_size_tiles := Vector2i(36, 24)
## Impede que o zoom mostre a área fora do mapa. Desligue apenas em mapas que
## preenchem o terreno além dos limites.
@export var fit_zoom_to_map := false

const SURFACE_DATA := "surface"
const SURFACE_ZONE_MASK := 1 << 3

# Camadas de tiles com superfície, da mais alta para a mais baixa.
var _surface_layers: Array[TileMapLayer] = []
# Caminhos dos coletáveis já retirados deste mapa.
var _harvested: Array[NodePath] = []


func _ready() -> void:
	get_viewport().size_changed.connect(_on_viewport_resized)
	for layer: TileMapLayer in find_children("*", "TileMapLayer", true, false):
		if layer.tile_set != null and layer.tile_set.has_custom_data_layer_by_name(SURFACE_DATA):
			_surface_layers.push_front(layer)
	var player := find_player()
	if player != null:
		place_player(player, DEFAULT_ENTRY)


func find_player() -> PlayerController:
	return get_node_or_null("Player") as PlayerController


func place_player(player: PlayerController, entry: StringName) -> void:
	player.position = world_spawn(entry)
	var point := get_node_or_null("EntryPoints/" + String(entry).to_pascal_case()) as EntryPoint
	if point != null and point.facing != EntryPoint.Facing.KEEP:
		player.face(point.facing)
	apply_camera_limits(player)


## Superfície sob um ponto, ou vazio se o mapa não a informa. SurfaceZone tem
## prioridade; depois vale o tile mais alto com o dado "surface" preenchido.
func surface_at(point: Vector2) -> StringName:
	var query := PhysicsPointQueryParameters2D.new()
	query.position = point
	query.collision_mask = SURFACE_ZONE_MASK
	query.collide_with_areas = true
	query.collide_with_bodies = false
	for hit in get_world_2d().direct_space_state.intersect_point(query):
		if hit.collider is SurfaceZone:
			return hit.collider.surface
	var tile := ground_tile_at(point)
	return StringName(tile.get_custom_data(SURFACE_DATA)) if tile != null else &""


## Tile de chão visível em um ponto: o mais alto com o dado "surface" preenchido.
func ground_tile_at(point: Vector2) -> TileData:
	for layer in _surface_layers:
		var tile := layer.get_cell_tile_data(layer.local_to_map(layer.to_local(point)))
		if tile != null and tile.get_custom_data(SURFACE_DATA) != "":
			return tile
	return null


## Terra cultivável do mapa, se houver.
func find_field() -> FarmField:
	return get_node_or_null("Field") as FarmField


func record_harvest(harvestable: Harvestable) -> void:
	_harvested.append(get_path_to(harvestable))


## O que o jogador mudou neste mapa desde que ele foi criado.
func capture_state() -> Dictionary:
	var field := find_field()
	return {"harvested": _harvested.duplicate(), "field": field.save_state() if field != null else {}}


func restore_state(state: Dictionary) -> void:
	for path: NodePath in state.get("harvested", []):
		var harvestable := get_node_or_null(path) as Harvestable
		if harvestable != null:
			_harvested.append(path)
			harvestable.remove_from_map()
	var field := find_field()
	if field != null and state.has("field"):
		field.load_state(state.field)


## Posição local de um ponto de chegada: um Marker2D dentro de EntryPoints com o
## nome da entrada em PascalCase ("from_village" -> "FromVillage").
func world_spawn(point: StringName) -> Vector2:
	var marker := get_node_or_null("EntryPoints/" + String(point).to_pascal_case()) as Marker2D
	if marker == null:
		push_warning("Mapa '%s' não tem o ponto de chegada '%s'." % [map_id, point])
		marker = get_node_or_null("EntryPoints/" + String(DEFAULT_ENTRY).to_pascal_case()) as Marker2D
	return to_local(marker.global_position) if marker != null else Vector2.ZERO


func camera_limits() -> Rect2i:
	return Rect2i(Vector2i.ZERO, map_size_tiles * TILE)


func apply_camera_limits(player: PlayerController) -> void:
	var limits := camera_limits()
	player.camera.limit_left = limits.position.x
	player.camera.limit_top = limits.position.y
	player.camera.limit_right = limits.end.x
	player.camera.limit_bottom = limits.end.y
	player.camera.limit_smoothed = false
	player.set_map_minimum_zoom(_zoom_that_fits(limits.size) if fit_zoom_to_map else 0.0)


func _zoom_that_fits(map_size: Vector2i) -> float:
	var view := get_viewport_rect().size
	return maxf(view.x / map_size.x, view.y / map_size.y)


func _on_viewport_resized() -> void:
	var player := find_player()
	if player != null:
		apply_camera_limits(player)
