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

## Quanto a hora do dia escurece este mapa: 1 ao ar livre, menos em interiores.
@export_range(0.0, 1.0, 0.05) var daylight_strength := 1.0

@export_group("Móveis")
## Permite reposicionar os objetos deste mapa que têm o nó Movable.
@export var furniture_editable := false
## Ao ar livre não há paredes para encostar: o objeto só segue o grid, e o que já existe
## no terreno conta como obstáculo.
@export var outdoors := false
## Até que distância do jogador se pega e se coloca, em tiles. 0 = no mapa inteiro.
@export_range(0, 20, 1) var furniture_reach := 0
## Distância entre os pontos testados ao procurar caminhos, em pixels. Mapas grandes
## pedem um passo maior.
@export_range(4, 16, 4) var path_step := 4
## Passo do alinhamento dos móveis, em pixels: meio tile por padrão.
@export_range(1, 16, 1) var furniture_grid := 8
## Nós que recebem o que o jogador coloca: no chão, tapetes e na parede.
@export var floor_objects: Node2D
@export var rugs: Node2D
@export var wall_objects: Node2D
## Face da parede em que cabem objetos de parede, em pixels do mapa.
@export var wall_area := Rect2()

@export_group("Novo dia")
## O que aparece sozinho neste mapa a cada dia.
@export var daily_spawns: Array[DailySpawn]

const SURFACE_DATA := "surface"
const SURFACE_ZONE_MASK := 1 << 3

# Camadas de tiles com superfície, da mais alta para a mais baixa.
var _surface_layers: Array[TileMapLayer] = []
## Objetos recolhíveis que vieram com a cena, pelo caminho, e os lugares deles por item:
## item -> [{"at": posição, "facing": orientação}].
## Preenchidos por FurnitureState.
var factory_decorations: PackedStringArray = []
## Muda sempre que um móvel ou decoração entra, sai ou troca de lugar.
var furniture_version := 0
var factory_spots: Dictionary[StringName, Array] = {}

# Coletáveis retirados deste mapa: caminho na cena -> dias desde a coleta.
var _harvested: Dictionary[String, int] = {}


func _ready() -> void:
	get_viewport().size_changed.connect(_on_viewport_resized)
	for layer: TileMapLayer in find_children("*", "TileMapLayer", true, false):
		if layer.tile_set != null and layer.tile_set.has_custom_data_layer_by_name(SURFACE_DATA):
			_surface_layers.push_front(layer)
	FurnitureState.register(self)
	(get_node("/root/GameSession").season_look as SeasonLook).apply(self)
	var player := find_player()
	if player != null:
		place_player(player, DEFAULT_ENTRY)


func find_player() -> PlayerController:
	return get_node_or_null("Player") as PlayerController


func place_player(player: PlayerController, entry: StringName) -> void:
	entry = _open_entry(entry)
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


## Superfície só pelo tile visível: não depende da física. Vazia sobre a água.
func surface_of_tile(point: Vector2) -> StringName:
	var tile := ground_tile_at(point)
	return StringName(tile.get_custom_data(SURFACE_DATA)) if tile != null else &""


func is_within_furniture_reach(feet: Vector2, area: Rect2) -> bool:
	return furniture_reach == 0 or feet.distance_to(feet.clamp(area.position, area.end)) <= furniture_reach * TILE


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
	_harvested[String(get_path_to(harvestable))] = 0


## O que o jogador mudou neste mapa desde que ele foi criado, em tipos simples
## compatíveis com JSON. Coletáveis são identificados pelo caminho na cena: não os
## renomeie depois de publicar.
func capture_state() -> Dictionary:
	var field := find_field()
	var chests := {}
	for chest in _chests():
		chests[chest.storage_key()] = chest.contents.to_data()
	var state := {"harvested": _harvested.keys(), "harvest_ages": Dictionary(_harvested), "field": field.save_state() if field != null else {}, "chests": chests, "furniture": FurnitureState.capture(self)}
	if not daily_spawns.is_empty():
		state["spawns"] = {"days": 0, "seed": 0}
	return state


## Aplica a passagem de um dia a um estado de capture_state().
static func pass_day(state: Dictionary, season: StringName) -> void:
	var ages: Dictionary = state.get_or_add("harvest_ages", {})
	for path: String in state.get("harvested", []):
		ages[path] = int(ages.get(path, 0)) + 1
	FarmField.pass_day(state.get("field", {}), season)
	# Só anota o dia: os objetos são gerados quando o mapa for montado.
	if state.has("spawns"):
		state.spawns = {"days": int(state.spawns.get("days", 0)) + 1, "seed": randi_range(1, 0x7fffffff)}


## Os objetos cujo prazo de renovação já passou ficam no mapa, inteiros.
func restore_state(state: Dictionary) -> void:
	var ages: Dictionary = state.get("harvest_ages", {})
	for path: String in state.get("harvested", []):
		var harvestable := get_node_or_null(path) as Harvestable
		var age := int(ages.get(path, 0))
		if harvestable != null and path not in _harvested and not harvestable.has_regrown(age):
			_harvested[path] = age
			harvestable.remove_from_map()
	var field := find_field()
	if field != null and state.has("field"):
		field.load_state(state.field)
	if state.has("furniture"):
		FurnitureState.restore(self, state.furniture, get_node("/root/GameSession").item_catalog)
	for chest in _chests():
		if state.get("chests", {}).has(chest.storage_key()):
			chest.restore(state.chests[chest.storage_key()])
	_spawn_new_days(state)


# Um mapa ainda não visitado, ou de um save anterior às regras, recebe um dia de objetos
# se o primeiro já passou. Depois de gerar, o contador volta a zero em capture_state().
func _spawn_new_days(state: Dictionary) -> void:
	if daily_spawns.is_empty():
		return
	var pending: Dictionary = state.get("spawns", {"days": mini(get_node("/root/GameSession").clock.day - 1, 1), "seed": randi_range(1, 0x7fffffff)})
	DailySpawner.run(self, int(pending.get("days", 0)), int(pending.get("seed", 1)))


# Acordar ao lado de uma cama que está guardada não é possível.
func _open_entry(entry: StringName) -> StringName:
	var point := get_node_or_null("EntryPoints/" + String(entry).to_pascal_case()) as EntryPoint
	return DEFAULT_ENTRY if point != null and point.is_waiting() else entry


## Nó em que entra um objeto colocado pelo jogador.
func furniture_parent(kind: Movable.Kind) -> Node2D:
	var parent: Node2D = {Movable.Kind.RUG: rugs, Movable.Kind.WALL: wall_objects}.get(kind, floor_objects)
	return parent if parent != null else self


func _chests() -> Array[StorageChest]:
	var found: Array[StorageChest] = []
	found.assign(find_children("*", "StorageChest", true, false))
	return found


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
