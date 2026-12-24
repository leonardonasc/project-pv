extends Node
## Troca de mapas: trava os controles, cobre a tela, troca a cena e a revela.
## O mesmo jogador é levado de um mapa para o outro, com perfil visual e zoom.

signal map_change_started
signal map_change_finished

const TELEPORT_DIAGNOSTIC_THRESHOLD := 64.0
const LOCK := &"map_change"

## Mapas fora do jogo por enquanto: as passagens até eles não funcionam e eles não
## aparecem no mapa. As cenas continuam no projeto; esvazie a lista para reabrir tudo.
@export var closed_maps: Array[StringName] = [&"rural_path", &"village", &"wild_fields"]

var _changing := false
var transition_count := 0
## Estado dos mapas já visitados, por map_id. GameSession o grava no save.
var map_states: Dictionary = {}
## Registra trocas de mapa e saltos inesperados do jogador ou da câmera.
## Desligado por padrão; ligue só para investigar um problema.
var diagnostics_enabled := false:
	set(value):
		diagnostics_enabled = value
		_observed_player = null
		set_process(value)
var _observed_player: PlayerController
var _last_player_position := Vector2.ZERO
var _last_camera_center := Vector2.ZERO
var _pending_transition_reason := ""

@onready var screen_transition: ScreenTransition = $ScreenTransition


func _ready() -> void:
	set_process(diagnostics_enabled)


func _process(_delta: float) -> void:
	var map := get_tree().current_scene as WorldMap
	if map == null:
		return
	var player := map.find_player()
	if player == null:
		return
	var player_position := player.global_position
	var camera_center := player.camera.get_screen_center_position()
	if player != _observed_player:
		_observed_player = player
		_last_player_position = player_position
		_last_camera_center = camera_center
		return
	var player_jump := _last_player_position.distance_to(player_position)
	var camera_jump := _last_camera_center.distance_to(camera_center)
	if player_jump > TELEPORT_DIAGNOSTIC_THRESHOLD or camera_jump > TELEPORT_DIAGNOSTIC_THRESHOLD:
		var cause := _pending_transition_reason if not _pending_transition_reason.is_empty() else "UNEXPECTED movement/camera discontinuity"
		var report := "[MapMotionDiagnostic] cause=%s player=%s->%s delta=%.1f camera=%s->%s delta=%.1f zoom=%s" % [cause, _last_player_position, player_position, player_jump, _last_camera_center, camera_center, camera_jump, player.camera.zoom]
		if _pending_transition_reason.is_empty():
			push_warning(report)
		else:
			print(report)
	_last_player_position = player_position
	_last_camera_center = camera_center
	_pending_transition_reason = ""


func is_open(map_id: StringName) -> bool:
	return map_id not in closed_maps


func is_changing_map() -> bool:
	return _changing


## Pedidos feitos durante uma troca são ignorados. while_covered roda com a tela
## coberta, quando todos os mapas são só estado guardado em map_states.
func request_map_change(scene_path: String, entry: StringName, player: PlayerController, while_covered := Callable()) -> void:
	if _changing or player == null:
		return
	if not ResourceLoader.exists(scene_path, "PackedScene"):
		push_error("Passagem aponta para uma cena inexistente: " + scene_path)
		return
	_changing = true
	player.set_lock(LOCK, true)
	map_change_started.emit()
	ResourceLoader.load_threaded_request(scene_path, "PackedScene")
	# A troca nunca pode acontecer dentro do callback de física que a pediu.
	await get_tree().process_frame
	await screen_transition.cover()
	_swap_map(ResourceLoader.load_threaded_get(scene_path) as PackedScene, entry, player, while_covered)
	await screen_transition.reveal()
	player.set_lock(LOCK, false)
	_changing = false
	map_change_finished.emit()


## Abre o primeiro mapa da partida, sem animação, no lugar da cena atual.
func open_first_map(scene_path: String, entry: StringName, appearance: PlayerVisualProfile = null) -> PlayerController:
	var map := (load(scene_path) as PackedScene).instantiate() as WorldMap
	var player := map.find_player()
	if appearance != null:
		player.visual_profile = appearance
	var previous := get_tree().current_scene
	get_tree().root.add_child(map)
	get_tree().current_scene = map
	map.restore_state(map_states.get(String(map.map_id), {}))
	map.place_player(player, entry)
	if previous != null:
		previous.queue_free()
	return player


func _swap_map(scene: PackedScene, entry: StringName, player: PlayerController, while_covered: Callable) -> void:
	var destination := scene.instantiate() as WorldMap if scene != null else null
	if destination == null:
		push_error("A cena de destino não é um WorldMap.")
		return
	var source := get_tree().current_scene
	var source_id: StringName = (source as WorldMap).map_id if source is WorldMap else &"none"
	var source_position := player.global_position
	if source is WorldMap:
		map_states[String(source_id)] = source.capture_state()
		ObjectIds.clean(map_states, (player.get_node("Inventory") as PlayerInventory).bag.to_data())
	if while_covered.is_valid():
		while_covered.call()
	var placeholder := destination.find_player()
	if placeholder != null:
		destination.remove_child(placeholder)
		placeholder.free()
	player.get_parent().remove_child(player)
	get_tree().root.add_child(destination)
	destination.restore_state(map_states.get(String(destination.map_id), {}))
	destination.add_child(player)
	destination.place_player(player, entry)
	player.camera.reset_smoothing()
	player.camera.force_update_scroll()
	get_tree().current_scene = destination
	if source != null:
		source.queue_free()
	transition_count += 1
	if diagnostics_enabled:
		_pending_transition_reason = "%s -> %s at %s" % [source_id, destination.map_id, entry]
		print("[MapTransitionDiagnostic] #%d %s entry=%s player=%s->%s zoom=%s facing=%d" % [transition_count, _pending_transition_reason, entry, source_position, player.global_position, player.camera.zoom, player.facing_index])
