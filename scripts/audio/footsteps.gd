extends AudioStreamPlayer
class_name Footsteps
## Toca passos no ritmo da animação do personagem pai, só enquanto ele de fato
## se desloca. A movimentação não conhece este nó.

signal stepped(surface_id: StringName)

@export var library: FootstepLibrary
## Quadros de caminhada em que um pé toca o chão.
@export var contact_frames: PackedInt32Array = [0, 3]
## Evita passos colados ao trocar de direção rapidamente.
@export_range(0.0, 0.5, 0.01, "suffix:s") var minimum_interval := 0.12
## Encerramento curto ao parar, para o corte não estalar.
@export_range(0.0, 0.3, 0.01, "suffix:s") var stop_fade := 0.05

var _last_frame := -1
var _since_last_step := 1.0
var _base_volume_db := 0.0
var _fade: Tween

@onready var _player: PlayerController = get_parent()


func _ready() -> void:
	_base_volume_db = volume_db


func _physics_process(delta: float) -> void:
	_since_last_step += delta
	if not _player.is_effectively_moving():
		if _last_frame != -1:
			_last_frame = -1
			_fade_out()
		return
	var frame := _player.sprite.frame
	if frame != _last_frame and frame in contact_frames and _since_last_step >= minimum_interval:
		_step()
	_last_frame = frame


func _step() -> void:
	_since_last_step = 0.0
	var map := _player.get_parent() as WorldMap
	var surface := library.surface_for(map.surface_at(_player.global_position) if map != null else &"")
	if surface == null:
		return
	if _fade != null:
		_fade.kill()
	volume_db = _base_volume_db + surface.volume_db
	stream = surface.stream_for(_player.animation_state == "run")
	play()
	stepped.emit(surface.id)


func _fade_out() -> void:
	if not playing:
		return
	_fade = create_tween()
	_fade.tween_property(self, "volume_db", -60.0, stop_fade)
	_fade.tween_callback(stop)
