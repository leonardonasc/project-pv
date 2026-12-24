extends HSlider
class_name SteadySlider
## Controle deslizante que segue o mouse mesmo quando muda de tamanho durante o arraste,
## como o do tamanho dos menus. O arraste padrão mede o mouse em relação ao trilho e
## pularia a cada mudança; este mede na tela, com a largura do início do arraste.

var _dragging := false
var _drag_from := 0.0
var _drag_ratio := 0.0
var _drag_width := 1.0


func _init() -> void:
	custom_minimum_size = Vector2(260, 30)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	visibility_changed.connect(func() -> void: _dragging = false)


func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		_dragging = button.pressed
		if button.pressed:
			_start_drag(button)
		accept_event()
	elif event is InputEventMouseMotion and _dragging:
		ratio = _drag_ratio + (_screen_x(event) - _drag_from) / _drag_width
		accept_event()


# Um clique no trilho leva o controle até ali; no próprio controle, não o tira do lugar.
func _start_drag(event: InputEventMouseButton) -> void:
	var knob := get_theme_icon(&"grabber").get_size().x
	var track := maxf(size.x - knob, 1.0)
	_drag_from = _screen_x(event)
	_drag_width = track * get_global_transform().get_scale().x
	_drag_ratio = ratio
	if absf(event.position.x - knob * 0.5 - ratio * track) > knob * 0.5:
		_drag_ratio = clampf((event.position.x - knob * 0.5) / track, 0.0, 1.0)
		ratio = _drag_ratio
	grab_focus()


func _screen_x(event: InputEventMouse) -> float:
	return (get_global_transform() * event.position).x
