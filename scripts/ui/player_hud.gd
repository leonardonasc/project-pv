extends CanvasLayer
class_name PlayerHud
## Hotbar, janela do inventário e baú aberto. A hotbar e a janela mostram a mesma
## mochila, então nunca saem de sincronia.

const LOCK := &"inventory"

var hotbar_slots: Array[ItemSlot] = []
var inventory_slots: Array[ItemSlot] = []
var storage_slots: Array[ItemSlot] = []

var _storage: Inventory
var _on_storage_closed := Callable()

@onready var feed: NoticeFeed = %Feed
@onready var dialog: ConfirmDialog = %Dialog
@onready var status: StatusPanel = %Status

@onready var _player: PlayerController = get_parent()
@onready var _inventory: PlayerInventory = $"../Inventory"
@onready var _hotbar_panel: Control = %Hotbar
@onready var _hotbar: HBoxContainer = %HotbarSlots
@onready var _grid: GridContainer = %InventorySlots
@onready var _storage_box: Control = %Storage
@onready var _storage_grid: GridContainer = %StorageSlots
@onready var _window: Control = %InventoryWindow
@onready var _shade: Control = %Shade


func _ready() -> void:
	for index in mini(_inventory.hotbar_size, _inventory.bag.capacity):
		var slot := _add_slot(_hotbar, _inventory.bag, index)
		slot.pressed.connect(_on_slot_pressed)
		slot.key_number = index + 1
		hotbar_slots.append(slot)
	for index in _inventory.bag.capacity:
		var slot := _add_slot(_grid, _inventory.bag, index)
		slot.pressed.connect(_on_slot_pressed)
		slot.transfer_requested.connect(func(from: int) -> void: transfer(_inventory.bag, from, _storage))
		inventory_slots.append(slot)
	_grid.columns = maxi(hotbar_slots.size(), 1)
	_storage_grid.columns = _grid.columns
	_inventory.selection_changed.connect(_highlight)
	_highlight(_inventory.selected_index)
	_show_window(false)
	_inventory.bag.items_added.connect(feed.show_pickup)
	var tools := $"../ToolUser" as ToolUser
	tools.use_refused.connect(_on_refused)
	var interactor := $"../Interactor" as Interactor
	interactor.prompt_changed.connect(feed.show_prompt)
	interactor.refused.connect(_on_refused)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory_toggle") and not event.is_echo():
		if is_open() or not _player.controls_locked:
			set_open(not is_open())
		get_viewport().set_input_as_handled()
	elif is_open() and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("interact") and not event.is_echo()):
		set_open(false)
		get_viewport().set_input_as_handled()
	else:
		_select_by_input(event)


func is_open() -> bool:
	return _window.visible


func set_open(open: bool) -> void:
	if not open:
		_close_storage()
	_show_window(open)
	_highlight(_inventory.selected_index)
	_player.set_lock(LOCK, open)
	(get_node("/root/GameSession").clock as GameClock).set_paused(LOCK, open)


## Abre a janela com um baú acima da mochila. on_closed é chamada ao fechar.
func open_storage(contents: Inventory, on_closed := Callable()) -> void:
	_close_storage()
	_storage = contents
	_on_storage_closed = on_closed
	for index in contents.capacity:
		var slot := _add_slot(_storage_grid, contents, index)
		slot.transfer_requested.connect(func(from: int) -> void: transfer(_storage, from, _inventory.bag))
		storage_slots.append(slot)
	set_open(true)


## Passa a pilha inteira para o outro inventário, completando pilhas iguais. O que
## não couber fica onde está.
func transfer(from: Inventory, index: int, to: Inventory) -> void:
	if from == null or to == null or from.stack_at(index) == null:
		return
	var id := from.stack_at(index).item.id
	for target in to.capacity:
		var stack := to.stack_at(target)
		if from.stack_at(index) != null and stack != null and stack.item.id == id:
			from.move(index, target, -1, to)
	if from.stack_at(index) == null:
		return
	if to.first_empty() == -1:
		feed.notify("Não há espaço")
	else:
		from.move(index, to.first_empty(), -1, to)


func _close_storage() -> void:
	if _storage == null:
		return
	_storage = null
	for slot in storage_slots:
		slot.queue_free()
	storage_slots.clear()
	if _on_storage_closed.is_valid():
		_on_storage_closed.call()


func _show_window(open: bool) -> void:
	_window.visible = open
	_shade.visible = open
	_storage_box.visible = _storage != null
	# Com o baú aberto a janela ocupa a altura toda, e a primeira linha da mochila
	# já é a hotbar.
	_hotbar_panel.visible = not (open and _storage != null)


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


func _add_slot(container: Container, contents: Inventory, index: int) -> ItemSlot:
	var slot := ItemSlot.new()
	slot.name = "Slot%02d" % (index + 1)
	slot.setup(contents, index)
	container.add_child(slot)
	return slot


# Clicar em um slot da hotbar o torna ativo; nos demais, só o destaca.
func _on_slot_pressed(index: int) -> void:
	if index < hotbar_slots.size():
		_inventory.select(index)
	_highlight(index)


func _on_refused(reason: String) -> void:
	feed.notify(reason)
	if reason == ToolUser.NO_ENERGY:
		status.shake_energy()


func _highlight(index: int) -> void:
	for slot in hotbar_slots.size():
		hotbar_slots[slot].highlighted = slot == _inventory.selected_index
	for slot in inventory_slots.size():
		inventory_slots[slot].highlighted = slot == index
