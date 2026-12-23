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


func _ready() -> void:
	get_viewport().size_changed.connect(_on_viewport_resized)
	var player := find_player()
	if player != null:
		player.position = world_spawn(DEFAULT_ENTRY)
		apply_camera_limits(player)


func find_player() -> PlayerController:
	return get_node_or_null("Player") as PlayerController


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
