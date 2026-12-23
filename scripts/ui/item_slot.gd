extends Control
class_name ItemSlot
## Desenha um slot de inventário e trata arrastar, soltar e dividir. Não guarda
## itens: lê sempre do Inventory que recebeu.

signal pressed(index: int)
## Clique duplo: passar a pilha para o outro inventário aberto.
signal transfer_requested(index: int)

const PIXEL := 3
const SIDE := 20 * PIXEL
const FRAME := preload("res://resources/ui/slot.png")
const FRAME_ACTIVE := preload("res://resources/ui/slot_active.png")
const DIGITS := preload("res://resources/ui/digits.png")
const DIGIT_SIZE := Vector2(5, 7)

## Slot ativo da hotbar ou selecionado no inventário.
var highlighted := false:
	set(value):
		highlighted = value
		queue_redraw()
## Número da tecla mostrado no canto; 0 esconde.
var key_number := 0

var _inventory: Inventory
var _index := -1


func _init() -> void:
	custom_minimum_size = Vector2(SIDE, SIDE)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	focus_mode = Control.FOCUS_NONE


func setup(inventory: Inventory, index: int) -> void:
	_inventory = inventory
	_index = index
	inventory.slot_changed.connect(_on_slot_changed)


func stack() -> ItemStack:
	return _inventory.stack_at(_index) if _inventory != null else null


func _on_slot_changed(index: int) -> void:
	if index == _index:
		queue_redraw()


func _draw() -> void:
	draw_texture_rect(FRAME_ACTIVE if highlighted else FRAME, Rect2(Vector2.ZERO, size), false)
	if key_number > 0:
		_draw_number(key_number, Vector2(2, 2) * PIXEL, Color(1, 1, 1, 0.55))
	var content := stack()
	if content == null:
		return
	if content.item.icon != null:
		var icon_size := content.item.icon.get_size() * PIXEL
		draw_texture_rect(content.item.icon, Rect2(((size - icon_size) * 0.5).round(), icon_size), false)
	if content.quantity > 1:
		var width := str(content.quantity).length() * (DIGIT_SIZE.x - 1) + 1
		_draw_number(content.quantity, size - Vector2(width + 1, DIGIT_SIZE.y + 1) * PIXEL, Color.WHITE)


func _draw_number(value: int, at: Vector2, tint: Color) -> void:
	for digit in str(value):
		draw_texture_rect_region(DIGITS, Rect2(at, DIGIT_SIZE * PIXEL), Rect2(Vector2(int(digit) * DIGIT_SIZE.x, 0), DIGIT_SIZE), tint)
		at.x += (DIGIT_SIZE.x - 1) * PIXEL


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click == null or not click.pressed:
		return
	if click.button_index == MOUSE_BUTTON_LEFT:
		pressed.emit(_index)
		if click.double_click:
			transfer_requested.emit(_index)
	elif click.button_index == MOUSE_BUTTON_RIGHT:
		_inventory.split(_index)


func _get_drag_data(_at: Vector2) -> Variant:
	var content := stack()
	if content == null:
		return null
	# Shift leva metade da pilha.
	var amount := content.quantity
	if Input.is_key_pressed(KEY_SHIFT) and amount > 1:
		@warning_ignore("integer_division")
		amount = amount / 2
	set_drag_preview(_drag_preview(content.item))
	return {"inventory": _inventory, "index": _index, "quantity": amount}


func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.get("inventory") is Inventory


func _drop_data(_at: Vector2, data: Variant) -> void:
	if (data.inventory as Inventory).move(data.index, _index, data.quantity, _inventory):
		pressed.emit(_index)


func _drag_preview(item: ItemData) -> Control:
	var holder := Control.new()
	if item.icon != null:
		var picture := TextureRect.new()
		picture.texture = item.icon
		picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		picture.size = item.icon.get_size() * PIXEL
		picture.position = -picture.size * 0.5
		holder.add_child(picture)
	return holder


func _get_tooltip(_at: Vector2) -> String:
	var content := stack()
	return content.item.display_name if content != null else ""


func _make_custom_tooltip(_text: String) -> Object:
	var content := stack()
	if content == null:
		return null
	var panel := PanelContainer.new()
	var lines := VBoxContainer.new()
	panel.add_child(lines)
	var heading := Label.new()
	heading.text = content.item.display_name
	heading.theme_type_variation = &"HeaderLabel"
	lines.add_child(heading)
	var kind := Label.new()
	kind.text = content.item.category_name()
	if content.item.max_stack > 1:
		kind.text += " • %d de %d" % [content.quantity, content.item.max_stack]
	kind.theme_type_variation = &"HintLabel"
	lines.add_child(kind)
	var description := Label.new()
	description.text = content.item.description
	description.custom_minimum_size.x = 260
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lines.add_child(description)
	return panel
