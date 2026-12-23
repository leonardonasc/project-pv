extends Control
class_name ConfirmDialog
## Pergunta com duas respostas. Trava o jogador e o relógio enquanto aberta.

const LOCK := &"dialog"

var _on_accept := Callable()

@onready var _player: PlayerController = owner.get_parent()
@onready var _question: Label = %Question
@onready var _accept: Button = %Accept
@onready var _cancel: Button = %Cancel


func _ready() -> void:
	_accept.pressed.connect(_close.bind(true))
	_cancel.pressed.connect(_close.bind(false))
	hide()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		_close(false)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("move_left") or event.is_action_pressed("move_right"):
		(_cancel if _accept.has_focus() else _accept).grab_focus()
	elif event.is_action_pressed("interact") and not event.is_echo():
		_close(_accept.has_focus())
		get_viewport().set_input_as_handled()


func ask(question: String, accept: String, cancel: String, on_accept: Callable) -> void:
	_question.text = question
	_accept.text = accept
	_cancel.text = cancel
	_on_accept = on_accept
	_set_open(true)
	_accept.grab_focus()


func _close(accepted: bool) -> void:
	if not visible:
		return
	_set_open(false)
	if accepted:
		_on_accept.call()


func _set_open(open: bool) -> void:
	visible = open
	_player.set_lock(LOCK, open)
	(get_node("/root/GameSession").clock as GameClock).set_paused(LOCK, open)
