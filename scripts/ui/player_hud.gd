extends CanvasLayer
class_name PlayerHud
## Hotbar e janela do inventário. As duas mostram a mesma mochila, então nunca
## saem de sincronia.

const LOCK := &"inventory"

var hotbar_slots: Array[ItemSlot] = []
var inventory_slots: Array[ItemSlot] = []

@onready var _player: PlayerController = get_parent()
@onready var _inventory: PlayerInventory = $"../Inventory"
@onready var _hotbar: HBoxContainer = %HotbarSlots
@onready var _grid: GridContainer = %InventorySlots
@onready var _window: Control = %InventoryWindow
@onready var _shade: Control = %Shade


func _ready() -> void:
	for index in mini(_inventory.hotbar_size, _inventory.bag.capacity):
		var slot := _add_slot(_hotbar, index)
		slot.key_number = index + 1
		hotbar_slots.append(slot)
	for index in _inventory.bag.capacity:
		inventory_slots.append(_add_slot(_grid, index))
	_grid.columns = maxi(hotbar_slots.size(), 1)
	_inventory.selection_changed.connect(_highlight)
	_highlight(_inventory.selected_index)
	_show_window(false)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory_toggle") and not event.is_echo():
		if is_open() or not _player.controls_locked:
			set_open(not is_open())
		get_viewport().set_input_as_handled()
	elif is_open() and event.is_action_pressed("ui_cancel"):
		set_open(false)
		get_viewport().set_input_as_handled()
	else:
		_select_by_input(event)


func is_open() -> bool:
	return _window.visible


func set_open(open: bool) -> void:
	_show_window(open)
	_highlight(_inventory.selected_index)
	_player.set_lock(LOCK, open)


func _show_window(open: bool) -> void:
	_window.visible = open
	_shade.visible = open


func _select_by_input(event: InputEvent) -> void:
	for index in hotbar_slots.size():
		var action := "hotbar_%d" % (index + 1)
		if InputMap.has_action(action) and event.is_action_pressed(action):
			_inventory.select(index)
			return
	var wheel := event as InputEventMouseButton
	# Com Ctrl a roda controla o zoom.
	if wheel == null or not wheel.pressed or wheel.ctrl_pressed:
		return
	if wheel.button_index == MOUSE_BUTTON_WHEEL_UP:
		_inventory.select(_inventory.selected_index - 1)
	elif wheel.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		_inventory.select(_inventory.selected_index + 1)


func _add_slot(container: Container, index: int) -> ItemSlot:
	var slot := ItemSlot.new()
	slot.name = "Slot%02d" % (index + 1)
	slot.setup(_inventory.bag, index)
	slot.pressed.connect(_on_slot_pressed)
	container.add_child(slot)
	return slot


# Clicar em um slot da hotbar o torna ativo; nos demais, só o destaca.
func _on_slot_pressed(index: int) -> void:
	if index < hotbar_slots.size():
		_inventory.select(index)
	_highlight(index)


func _highlight(index: int) -> void:
	for slot in hotbar_slots.size():
		hotbar_slots[slot].highlighted = slot == _inventory.selected_index
	for slot in inventory_slots.size():
		inventory_slots[slot].highlighted = slot == index
