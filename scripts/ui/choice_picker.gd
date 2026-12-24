extends HBoxContainer
class_name ChoicePicker
## Escolhe uma opção de uma lista com as setas dos lados. Dá a volta nas pontas.

signal chosen(index: int)

const ARROWS := { -1: preload("res://assets/ui/gui/sprout_lands/derived/arrow_left.png"), 1: preload("res://assets/ui/gui/sprout_lands/derived/arrow_right.png") }

var selected := 0

var _names: Array = []
var _icons: Array = []
var _text := Label.new()
var _icon := TextureRect.new()


func _init(width := 230.0) -> void:
	add_theme_constant_override("separation", 6)
	_icon.custom_minimum_size = Vector2(32, 32)
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_text.custom_minimum_size.x = width
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.clip_text = true
	add_child(_arrow(-1))
	add_child(_icon)
	add_child(_text)
	add_child(_arrow(1))


## icons pode faltar; uma posição nula fica sem desenho.
func setup(names: Array, icons: Array = []) -> void:
	_names = names
	_icons = icons
	_icon.visible = not icons.is_empty()
	select(mini(selected, names.size() - 1))


## Mostra uma opção sem avisar ninguém.
func select(index: int) -> void:
	selected = clampi(index, 0, maxi(_names.size() - 1, 0))
	_text.text = str(_names[selected]) if not _names.is_empty() else ""
	_icon.texture = _icons[selected] if selected < _icons.size() else null


func step(by: int) -> void:
	if _names.is_empty():
		return
	select(posmod(selected + by, _names.size()))
	chosen.emit(selected)


func _arrow(by: int) -> Button:
	var button := Button.new()
	button.icon = ARROWS[by]
	button.theme_type_variation = &"PickerButton"
	button.pressed.connect(step.bind(by))
	return button
