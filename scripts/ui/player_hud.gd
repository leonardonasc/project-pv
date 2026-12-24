extends CanvasLayer
class_name PlayerHud
## Hotbar, janela do inventário e baú aberto. A hotbar e a janela mostram a mesma
## mochila, então nunca saem de sincronia.

const LOCK := &"inventory"
const HOTBAR_MARGIN := 12.0
## Espaço livre em volta do jogador, em pixels do mundo, antes de a hotbar mudar de
## lado. A folga extra evita que ela fique alternando na borda.
const HOTBAR_CLEARANCE := 28.0
const HOTBAR_SLACK := 8.0

var hotbar_slots: Array[ItemSlot] = []
var inventory_slots: Array[ItemSlot] = []
var storage_slots: Array[ItemSlot] = []

var _storage: Inventory
var _on_storage_closed := Callable()

@onready var feed: NoticeFeed = %Feed
@onready var dialog: ConfirmDialog = %Dialog
@onready var status: StatusPanel = %Status
@onready var vitals: VitalsPanel = %Vitals
@onready var settings_menu: SettingsMenu = %SettingsMenu
@onready var dialogue: DialogueBox = %Dialogue
@onready var shop: ShopWindow = %Shop
@onready var map_window: MapWindow = %MapWindow
@onready var settings_button: Button = %SettingsButton

@onready var _player: PlayerController = get_parent()
@onready var _inventory: PlayerInventory = $"../Inventory"
@onready var _placer: DecorationPlacer = $"../DecorationPlacer"
@onready var _mover: FurnitureMover = $"../FurnitureMover"
@onready var _hotbar_panel: Control = %Hotbar
@onready var _hotbar: HBoxContainer = %HotbarSlots
@onready var _grid: GridContainer = %InventorySlots
@onready var _storage_box: Control = %Storage
@onready var _storage_grid: GridContainer = %StorageSlots
@onready var _window: Control = %InventoryWindow
@onready var _shade: Control = %Shade
@onready var _root: UiRoot = $Root


func _ready() -> void:
	for index in mini(_inventory.hotbar_size, _inventory.bag.capacity):
		var slot := _add_slot(_hotbar, _inventory.bag, index)
		slot.pressed.connect(_on_slot_pressed)
		slot.key_number = InputIcons.digit_for_action("hotbar_%d" % (index + 1))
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
	(get_node("/root/GameSession").wallet as Wallet).collected.connect(feed.show_coins)
	var tools := $"../ToolUser" as ToolUser
	tools.use_refused.connect(_on_refused)
	var interactor := $"../Interactor" as Interactor
	interactor.prompt_changed.connect(func(text: String) -> void: feed.set_hints(&"interactor", {&"interact": text} if not text.is_empty() else {}))
	_mover.hints_changed.connect(func(hints: Dictionary) -> void: feed.set_hints(&"furniture", hints))
	_mover.refused.connect(_on_refused)
	_placer.hints_changed.connect(func(hints: Dictionary) -> void: feed.set_hints(&"decoration", hints))
	_placer.refused.connect(_on_refused)
	interactor.refused.connect(_on_refused)
	settings_button.pressed.connect(_open_settings)
	settings_menu.save_failed.connect(feed.notify.bind("Não foi possível salvar as configurações."))


func _process(_delta: float) -> void:
	_keep_hotbar_off_player()
	vitals.visible = not (is_open() or dialogue.visible or shop.visible or map_window.visible)
	vitals.place(_hotbar_panel)


func _input(event: InputEvent) -> void:
	if dialog.visible or settings_menu.visible or dialogue.visible or shop.visible or map_window.visible:
		return
	if event.is_action_pressed("inventory_toggle") and not event.is_echo():
		if is_open() or not _player.controls_locked:
			set_open(not is_open())
		get_viewport().set_input_as_handled()
	elif is_open() and event.is_action_pressed("ui_cancel"):
		set_open(false)
		get_viewport().set_input_as_handled()
	else:
		_select_by_input(event)


# Vem depois do _input das janelas: aqui só chega o que nenhuma delas usou.
func _unhandled_input(event: InputEvent) -> void:
	if _player.controls_locked or event.is_echo():
		return
	if event.is_action_pressed("ui_cancel"):
		_open_settings()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("use_item") and _inventory.selected_item() is MapItem:
		map_window.open()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("open_map"):
		if _inventory.bag.has_kind(MapItem):
			map_window.open()
		else:
			feed.notify("Você não tem um mapa")
		get_viewport().set_input_as_handled()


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


## Conversa com um personagem. on_closed é chamada ao fim.
func talk(data: NpcData, on_closed := Callable()) -> void:
	dialogue.talk(data, on_closed)


func open_shop(data: ShopData) -> void:
	shop.open(data)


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
	if not to.accepts(from.stack_at(index).item):
		feed.notify("Um baú não cabe em outro baú")
	elif to.first_empty() == -1:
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
	# Com Ctrl a roda controla o zoom, e o Input Map aceita Ctrl nas duas ações.
	if event.is_action("zoom_in") or event.is_action("zoom_out"):
		return
	if event.is_action_pressed("hotbar_previous"):
		_inventory.select(_inventory.selected_index - 1)
	elif event.is_action_pressed("hotbar_next"):
		_inventory.select(_inventory.selected_index + 1)


func _open_settings() -> void:
	if not _player.controls_locked:
		settings_menu.open()


# Perto da borda de baixo do mapa a hotbar taparia os alvos do mouse; ela passa
# para o topo enquanto o jogador estiver ali, ou enquanto ela taparia o chão em que o
# objeto da mão pode ser colocado.
func _keep_hotbar_off_player() -> void:
	if is_open() or not _player.is_inside_tree():
		return
	var on_top := _hotbar_panel.anchor_top == 0.0
	var screen := _player.get_viewport().get_canvas_transform()
	var clearance := HOTBAR_CLEARANCE + (HOTBAR_SLACK if on_top else 0.0)
	var lowest := (screen * Vector2(0, maxf(_player.global_position.y + clearance, _placer.lowest_floor()))).y / _root.scale.y
	var limit := _root.size.y - _hotbar_panel.size.y - HOTBAR_MARGIN
	var should_be_on_top := lowest > limit
	if should_be_on_top:
		_fit_hotbar_at_top.call_deferred()
	if should_be_on_top == on_top:
		return
	feed.set_low(should_be_on_top)
	_hotbar_panel.scale = Vector2.ONE
	var preset := Control.PRESET_CENTER_TOP if should_be_on_top else Control.PRESET_CENTER_BOTTOM
	_hotbar_panel.grow_vertical = Control.GROW_DIRECTION_END if should_be_on_top else Control.GROW_DIRECTION_BEGIN
	_hotbar_panel.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE, int(HOTBAR_MARGIN))


# No topo a hotbar divide a linha com a engrenagem e o relógio. Se não couber entre
# eles no tamanho escolhido, encolhe.
func _fit_hotbar_at_top() -> void:
	var left := settings_button.position.x + settings_button.size.x + HOTBAR_MARGIN
	var right := status.position.x - HOTBAR_MARGIN
	var width := _hotbar_panel.size.x
	var centered := (_root.size.x - width) * 0.5
	var fits := centered >= left and centered + width <= right
	var factor := 1.0 if fits else (right - left) / width
	_hotbar_panel.scale = Vector2.ONE * factor
	_hotbar_panel.position = Vector2(centered if fits else (left + right - width * factor) * 0.5, HOTBAR_MARGIN)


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
		vitals.stamina.flash()


func _highlight(index: int) -> void:
	for slot in hotbar_slots.size():
		hotbar_slots[slot].highlighted = slot == _inventory.selected_index
	for slot in inventory_slots.size():
		inventory_slots[slot].highlighted = slot == index
