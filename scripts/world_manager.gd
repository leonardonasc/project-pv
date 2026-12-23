extends Node

const TELEPORT_DIAGNOSTIC_THRESHOLD := 64.0

var _changing := false
var _change_queued := false
var transition_count := 0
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


func request_map_change(scene: PackedScene, entry: StringName, player: PlayerController) -> void:
	if _changing or _change_queued or scene == null or player == null:
		return
	_change_queued = true
	call_deferred("_perform_map_change", scene, entry, player)


func _perform_map_change(scene: PackedScene, entry: StringName, player: PlayerController) -> void:
	_change_queued = false
	if _changing or scene == null or player == null or not is_instance_valid(player):
		return
	_changing = true
	var source := get_tree().current_scene
	var source_id := StringName("none")
	if source is WorldMap:
		source_id = (source as WorldMap).map_id
	var source_position := player.global_position
	var source_camera_center := player.camera.get_screen_center_position()
	var source_zoom := player.camera.zoom
	var source_facing := player.facing_index
	var destination := scene.instantiate() as WorldMap
	if destination == null:
		_changing = false
		return
	if destination.map_id == source_id:
		destination.free()
		_changing = false
		return
	get_tree().root.add_child(destination)
	var placeholder := destination.find_player()
	if placeholder != null:
		destination.remove_child(placeholder)
		placeholder.free()
	var old_parent := player.get_parent()
	if old_parent != null:
		old_parent.remove_child(player)
	destination.add_child(player)
	var target_position := destination.to_global(destination.world_spawn(entry))
	player.global_position = target_position
	destination.apply_camera_limits(player)
	player.camera.reset_smoothing()
	player.camera.force_update_scroll()
	get_tree().current_scene = destination
	if source != null:
		source.queue_free()
	transition_count += 1
	if diagnostics_enabled:
		_pending_transition_reason = "%s -> %s at %s" % [source_id, destination.map_id, entry]
		print("[MapTransitionDiagnostic] #%d cause=Area2D source=%s destination=%s entry=%s player=%s->%s camera=%s->%s zoom=%s facing=%d" % [transition_count, source_id, destination.map_id, entry, source_position, player.global_position, source_camera_center, player.camera.get_screen_center_position(), player.camera.zoom, player.facing_index])
	_changing = false
