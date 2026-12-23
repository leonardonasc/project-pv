extends SceneTree

const WOOD := preload("res://resources/items/materials/wood.tres")

var checks := 0
var failures: Array[String] = []
var player: PlayerController
var inventory: PlayerInventory
var hud: PlayerHud


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var farm := (load("res://scenes/levels/farm.tscn") as PackedScene).instantiate() as WorldMap
	root.add_child(farm)
	current_scene = farm
	player = farm.find_player()
	inventory = player.get_node("Inventory")
	hud = player.get_node("Hud")
	for id: StringName in [&"hoe", &"watering_can", &"axe", &"pickaxe", &"sickle"]:
		var item := ItemData.new()
		item.id = id
		item.max_stack = 1
		inventory.bag.add(item, 1)
	await _wait(2)
	_check(inventory.bag.capacity == 24 and hud.inventory_slots.size() == 24 and hud.hotbar_slots.size() == 8, "24 slots in the inventory and 8 in the hotbar")
	_check(_ids().slice(0, 5) == [&"hoe", &"watering_can", &"axe", &"pickaxe", &"sickle"], "items fill the first slots in order")
	await _check_selection()
	await _check_window()
	_check_sync()
	_check_drag()
	await _check_layout()
	_finish("hud")


func _check_selection() -> void:
	var all_keys := true
	for number in range(8, 0, -1):
		await _press(KEY_0 + number)
		all_keys = all_keys and inventory.selected_index == number - 1 and _active() == [number - 1]
	_check(all_keys, "keys 1 to 8 select and highlight one slot")
	await _wheel(MOUSE_BUTTON_WHEEL_DOWN)
	_check(inventory.selected_index == 1, "wheel down selects the next slot")
	await _wheel(MOUSE_BUTTON_WHEEL_UP)
	await _wheel(MOUSE_BUTTON_WHEEL_UP)
	_check(inventory.selected_index == 7, "wheel up wraps around")
	var zoom := player.camera.zoom
	await _wheel(MOUSE_BUTTON_WHEEL_UP)
	_check(player.camera.zoom == zoom, "the wheel alone does not zoom")
	await _wheel(MOUSE_BUTTON_WHEEL_UP, true)
	_check(player.camera.zoom.x > zoom.x and inventory.selected_index == 6, "Ctrl + wheel zooms and keeps the selected slot")


func _check_window() -> void:
	_check(not hud.is_open(), "inventory starts closed")
	await _press(KEY_I)
	_check(hud.is_open() and player.controls_locked, "I opens the inventory and holds the player")
	await _press(KEY_I)
	_check(not hud.is_open() and not player.controls_locked, "I closes it and releases the player")
	await _press(KEY_TAB)
	await _press(KEY_ESCAPE)
	_check(not hud.is_open() and not player.controls_locked, "Tab opens and Esc closes")
	player.set_lock(&"map_change", true)
	await _press(KEY_I)
	_check(not hud.is_open(), "inventory stays closed while another system holds the controls")
	hud.set_open(true)
	hud.set_open(false)
	_check(player.controls_locked, "closing it does not release another system's lock")
	player.set_lock(&"map_change", false)


func _check_sync() -> void:
	inventory.bag.add(WOOD, 40)
	var shared := true
	for index in 8:
		shared = shared and hud.hotbar_slots[index].stack() == hud.inventory_slots[index].stack()
	_check(shared and hud.hotbar_slots[5].stack().quantity == 40, "hotbar and inventory read the same stacks")
	inventory.bag.move(5, 20)
	_check(hud.hotbar_slots[5].stack() == null and hud.inventory_slots[20].stack().quantity == 40, "moving an item out of the first row empties the hotbar slot")
	inventory.select(0)
	inventory.bag.move(0, 7)
	_check(inventory.selected_item() == null, "moving the active item away leaves no item in hand")
	inventory.bag.move(7, 0)
	_check(inventory.selected_item().id == &"hoe", "and it returns with the item")


func _check_drag() -> void:
	var from := hud.inventory_slots[20]
	var data := {"inventory": inventory.bag, "index": 20, "quantity": 15}
	_check(hud.hotbar_slots[6]._can_drop_data(Vector2.ZERO, data) and not from._can_drop_data(Vector2.ZERO, "text"), "slots accept only inventory items")
	hud.hotbar_slots[6]._drop_data(Vector2.ZERO, data)
	_check(inventory.bag.stack_at(6).quantity == 15 and inventory.bag.stack_at(20).quantity == 25, "dropping on the hotbar moves the dragged amount")
	_check(inventory.selected_index == 6 and hud.inventory_slots[6].highlighted, "the destination slot is highlighted")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_RIGHT
	click.pressed = true
	from._gui_input(click)
	_check(inventory.bag.count_of(&"wood") == 40 and inventory.bag.stack_at(20).quantity == 13, "right click splits the stack")
	click.button_index = MOUSE_BUTTON_LEFT
	from._gui_input(click)
	_check(from.highlighted and inventory.selected_index == 6, "clicking outside the first row highlights without changing the tool")
	var tooltip := from._make_custom_tooltip("") as Control
	var texts := tooltip.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	_check(texts.has("Madeira") and texts.any(func(text: String) -> bool: return text.contains("13 de 99")), "tooltip shows name and quantity")
	tooltip.free()
	_check(hud.inventory_slots[23]._get_tooltip(Vector2.ZERO).is_empty(), "empty slots have no tooltip")


func _check_layout() -> void:
	hud.set_open(true)
	for resolution: Vector2i in [Vector2i(1152, 648), Vector2i(1920, 1080), Vector2i(2560, 1080), Vector2i(800, 600)]:
		root.size = resolution
		await _wait(3)
		var view := root.get_visible_rect()
		var bar := (hud.get_node("Root/Hotbar") as Control).get_global_rect()
		var window := (hud.get_node("Root/InventoryWindow") as Control).get_global_rect()
		_check(view.encloses(bar) and view.encloses(window) and absf(bar.get_center().x - view.get_center().x) <= 1.0 and bar.position.y > view.size.y * 0.7 and not bar.intersects(window), "hotbar is centred at the bottom and nothing overlaps at %s" % resolution)
	hud.set_open(false)


func _ids() -> Array:
	return range(inventory.bag.capacity).map(func(index: int) -> StringName:
		var stack := inventory.bag.stack_at(index)
		return stack.item.id if stack != null else &"")


func _active() -> Array:
	return range(8).filter(func(index: int) -> bool: return hud.hotbar_slots[index].highlighted)


func _wheel(button: MouseButton, ctrl := false) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.pressed = true
	event.ctrl_pressed = ctrl
	event.position = Vector2(20, 20)
	Input.parse_input_event(event)
	await process_frame


func _press(code: int) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.keycode = code
		event.pressed = pressed
		Input.parse_input_event(event)
		await process_frame


func _wait(frames: int) -> void:
	for _i in frames:
		await physics_frame


func _finish(suite: String) -> void:
	if failures.is_empty():
		print("PASS: " + suite + " tests (" + str(checks) + " checks)")
	for failure in failures:
		printerr("FAIL: " + failure)
	quit(0 if failures.is_empty() else 1)


func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)
