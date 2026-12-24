extends HBoxContainer
class_name InputHint
## Ícones de um comando e o que ele faz. Com action, mostra o comando configurado no
## Input Map; keys e button servem para gestos fixos da interface, como arrastar.

const PIXEL := 3

@export var action: StringName
@export var text := ""
@export var keys: Array[Key]
@export var button := MOUSE_BUTTON_NONE

var icons: Array[Texture2D] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	add_theme_constant_override("separation", PIXEL * 2)
	visibility_changed.connect(_on_visibility_changed)
	refresh()


static func create(for_action: StringName, label: String) -> InputHint:
	var hint := InputHint.new()
	hint.name = String(for_action).to_pascal_case()
	hint.action = for_action
	hint.text = label
	return hint


## Relê o Input Map. Roda sozinho sempre que a dica reaparece.
func refresh() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	icons = InputIcons.for_action(action) if not action.is_empty() else ([] as Array[Texture2D])
	for code in keys:
		icons.append(InputIcons.key(code))
	if button != MOUSE_BUTTON_NONE:
		icons.append(InputIcons.mouse(button))
	for index in icons.size():
		var picture := TextureRect.new()
		picture.name = "Icon%d" % index
		picture.texture = icons[index]
		picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.custom_minimum_size = icons[index].get_size() * PIXEL
		picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(picture)
	var label := Label.new()
	label.name = "Text"
	# Sem desenho para a tecla, o nome dela aparece por escrito.
	label.text = text if not icons.is_empty() or action.is_empty() else "%s: %s" % [_action_name(), text]
	add_child(label)


func _action_name() -> String:
	var events := InputMap.action_get_events(action) if InputMap.has_action(action) else ([] as Array[InputEvent])
	return events[0].as_text() if not events.is_empty() else "Sem comando"


func _on_visibility_changed() -> void:
	if is_visible_in_tree():
		refresh.call_deferred()
