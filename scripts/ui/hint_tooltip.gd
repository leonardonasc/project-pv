extends PanelContainer
class_name HintTooltip
## Dica do que está sob o mouse, no tamanho escolhido para a interface (as dicas do
## Godot são janelas à parte e ignoram a escala). Um Control participa com o metadado
## "hint", um texto, ou com o método tooltip_content(), que devolve um Control.

const DELAY := 0.35
const OFFSET := Vector2(18, 24)
const META := &"hint"

var _source: Control
var _content: Control
var _waited := 0.0


func _ready() -> void:
	hide()


func _process(delta: float) -> void:
	var hovered := get_viewport().gui_get_hovered_control() if not get_viewport().gui_is_dragging() else null
	if hovered != _source or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_source = hovered
		_waited = 0.0
		_clear()
	elif _source != null and not visible:
		_waited += delta
		if _waited >= DELAY:
			show_for(_source)
	if visible:
		_follow_mouse()


func show_for(source: Control) -> void:
	_clear()
	if source.has_method("tooltip_content"):
		_content = source.call("tooltip_content")
	elif source.has_meta(META):
		_content = Label.new()
		(_content as Label).text = str(source.get_meta(META))
	if _content == null:
		return
	_content.name = "Content"
	add_child(_content)
	reset_size()
	show()
	_follow_mouse()


func _clear() -> void:
	hide()
	if _content != null:
		remove_child(_content)
		_content.queue_free()
		_content = null


func _follow_mouse() -> void:
	# O texto só sabe quantas linhas ocupa depois de receber a largura.
	reset_size()
	var space := get_parent_control()
	var at := space.get_local_mouse_position() + OFFSET
	if at.y + size.y > space.size.y:
		at.y -= size.y + OFFSET.y * 1.5
	position = at.clamp(Vector2.ZERO, (space.size - size).max(Vector2.ZERO)).round()
