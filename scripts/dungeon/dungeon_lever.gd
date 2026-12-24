extends StaticBody2D
class_name DungeonLever
## Alavanca que abre um portão, uma vez só. O DungeonMap guarda se ela já foi puxada.

signal pulled

## Largura de cada quadro da alavanca: parada, no meio e puxada.
const FRAME_WIDTH := 16.0
const MOVE_TIME := 0.12

## Portão que ela abre.
@export var gate: DungeonGate
## O que o jogador lê ao puxá-la.
@export var notice := "Um portão se abriu"

var is_pulled := false

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _point: InteractionPoint = $InteractionPoint
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	_point.interacted.connect(_on_interacted)


## Volta ao estado guardado, sem som nem aviso.
func restore_pulled() -> void:
	_mark_pulled()
	_show_frame(2)
	if gate != null:
		gate.open(false)


func _on_interacted(_from: InteractionPoint, player: PlayerController) -> void:
	if is_pulled:
		return
	_mark_pulled()
	_sound.play()
	if gate != null:
		gate.open()
	(player.get_node("Hud") as PlayerHud).feed.notify(notice)
	pulled.emit()
	_show_frame(1)
	var move := create_tween()
	move.tween_interval(MOVE_TIME)
	move.tween_callback(_show_frame.bind(2))


func _mark_pulled() -> void:
	is_pulled = true
	_point.enabled = false


func _show_frame(index: int) -> void:
	_sprite.region_rect.position.x = index * FRAME_WIDTH
