extends Control
class_name ModalWindow
## Janela que trava o jogador e o relógio enquanto aberta. Esc fecha.

@onready var _player: PlayerController = owner.get_parent()
@onready var _session: Node = get_node("/root/GameSession")


func _ready() -> void:
	hide()


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


func close() -> void:
	_set_open(false)


func _set_open(open: bool) -> void:
	visible = open
	_player.set_lock(name, open)
	(_session.clock as GameClock).set_paused(name, open)
