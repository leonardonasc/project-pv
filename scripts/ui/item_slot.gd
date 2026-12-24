extends Control
class_name ItemSlot
## Desenha um slot de inventário e trata arrastar, soltar e dividir. Não guarda
## itens: lê sempre do Inventory que recebeu.

signal pressed(index: int)
## Clique duplo: passar a pilha para o outro inventário aberto.
signal transfer_requested(index: int)

const PIXEL := 3
const SIDE := 20 * PIXEL
const FRAME := preload("res://assets/ui/gui/sprout_lands/derived/slot.png")
const FRAME_ACTIVE := preload("res://assets/ui/gui/sprout_lands/derived/slot_active.png")
## Cantos da seleção: quatro pedaços de CORNER, desenhados para fora do slot.
const SELECTION := preload("res://assets/ui/gui/sprout_lands/derived/selection.png")
const CORNER := Vector2(5, 6)
const OVERHANG := 1.0
const DIGITS := preload("res://resources/ui/digits.png")
const DIGIT_SIZE := Vector2(5, 7)

## Slot ativo da hotbar ou selecionado no inventário.
var highlighted := false:
	set(value):
		highlighted = value
		# Os cantos passam por cima dos slots vizinhos.
		z_index = 1 if value else 0
		queue_redraw()
## Número da tecla mostrado no canto; -1 esconde.
var key_number := -1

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
	if highlighted:
		_draw_selection()
	if key_number >= 0:
		_draw_number(key_number, Vector2.ONE * (4 if highlighted else 2) * PIXEL, Color(1, 1, 1, 0.85))
	var content := stack()
	if content == null:
		return
	if content.item.icon != null:
		var icon_size := _icon_size(content.item.icon)
		draw_texture_rect(content.item.icon, Rect2(((size - icon_size) * 0.5).round(), icon_size), false)
	if content.quantity > 1:
		var width := str(content.quantity).length() * (DIGIT_SIZE.x - 1) + 1
		_draw_number(content.quantity, size - Vector2(width + 1, DIGIT_SIZE.y + 1) * PIXEL, Color.WHITE)


func _draw_selection() -> void:
	var around := Rect2(Vector2.ZERO, size).grow(OVERHANG * PIXEL)
	for corner: Vector2 in [Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN, Vector2.ONE]:
		var at := around.position + corner * (around.size - CORNER * PIXEL)
		draw_texture_rect_region(SELECTION, Rect2(at, CORNER * PIXEL), Rect2(corner * CORNER, CORNER))


func _draw_number(value: int, at: Vector2, tint: Color) -> void:
	for digit in str(value):
		draw_texture_rect_region(DIGITS, Rect2(at, DIGIT_SIZE * PIXEL), Rect2(Vector2(int(digit) * DIGIT_SIZE.x, 0), DIGIT_SIZE), tint)
		at.x += (DIGIT_SIZE.x - 1) * PIXEL


# Desenhos maiores que o slot, como o do tapete, diminuem em passos inteiros.
func _icon_size(icon: Texture2D) -> Vector2:
	var room := float(SIDE - 2 * PIXEL)
	var across := icon.get_size()
	return across * clampf(floorf(room / maxf(across.x, across.y)), 1.0, PIXEL)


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
	# A prévia fica fora da interface, então não herda a escala dela.
	holder.scale = get_global_transform().get_scale()
	if item.icon != null:
		var picture := TextureRect.new()
		picture.texture = item.icon
		picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.size = _icon_size(item.icon)
		picture.position = -picture.size * 0.5
		holder.add_child(picture)
	return holder


## Conteúdo da dica, ou null com o slot vazio. Mostrado por HintTooltip.
func tooltip_content() -> Control:
	var content := stack()
	if content == null:
		return null
	var lines := VBoxContainer.new()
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
	# Um título mais largo alarga a dica: o texto já nasce com essa largura.
	description.custom_minimum_size.x = maxf(320, heading.get_combined_minimum_size().x)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lines.add_child(description)
	return lines
