extends "res://tests/support.gd"


func _play() -> void:
	var house := await _open("res://scenes/levels/farmhouse_interior.tscn")
	var chest := house.get_node("Furniture/StorageChest") as StorageChest
	var bag := inventory.bag
	_check(chest.contents.capacity == 24 and chest.contents.count_of(&"onion_seeds") == 5 and chest.contents.count_of(&"strawberry_seeds") == 5, "the chest starts with seeds")
	await _stand(Vector2(138, 122), LEFT)
	var lid := chest.position + Vector2(0, -6)
	await _point_at(lid)
	_check(hud.feed.get_node("%Prompt").visible and hud.feed.hint_for(&"interact") == "Abrir baú", "the chest shows its prompt")
	await _interact_at(lid)
	_check(hud.is_open() and hud.storage_slots.size() == 24 and hud.get_node("%Storage").is_visible_in_tree() and not hud.get_node("%Hotbar").visible, "right click opens the chest next to the bag")
	_check(player.controls_locked and clock.is_paused(), "player and clock stop meanwhile")
	await process_frame
	await process_frame
	var window := (hud.get_node("%InventoryWindow") as Control).get_global_rect()
	_check(root.get_visible_rect().encloses(window), "the window fits the screen")

	var total := func(id: StringName) -> int: return bag.count_of(id) + chest.contents.count_of(id)
	hud.inventory_slots[10]._drop_data(Vector2.ZERO, {"inventory": chest.contents, "index": 1, "quantity": 2})
	_check(bag.count_of(&"onion_seeds") == 2 and chest.contents.count_of(&"onion_seeds") == 3, "part of a stack can be dragged to the bag")
	hud.storage_slots[1]._drop_data(Vector2.ZERO, {"inventory": bag, "index": 10, "quantity": 2})
	_check(chest.contents.stack_at(1).quantity == 5 and bag.stack_at(10) == null, "dragging back joins the stack")
	bag.add(_item(&"wood"), 30)
	var wood := bag.capacity - 1
	bag.move(6, wood)
	hud.storage_slots[0]._drop_data(Vector2.ZERO, {"inventory": bag, "index": wood, "quantity": 30})
	_check(chest.contents.stack_at(0).item.id == &"wood" and bag.stack_at(wood).item.id == &"potato_seeds" and total.call(&"potato_seeds") == 10, "different items change places")
	hud.storage_slots[0]._gui_input(_slot_click(MOUSE_BUTTON_RIGHT))
	_check(chest.contents.stack_at(0).quantity == 15 and chest.contents.count_of(&"wood") == 30, "stacks can be split inside the chest")
	hud.storage_slots[1]._gui_input(_slot_click(MOUSE_BUTTON_LEFT, true))
	_check(bag.count_of(&"onion_seeds") == 5 and chest.contents.count_of(&"onion_seeds") == 0, "a double click sends the whole stack over")
	hud.inventory_slots[wood]._gui_input(_slot_click(MOUSE_BUTTON_LEFT, true))
	_check(chest.contents.count_of(&"potato_seeds") == 5 and bag.count_of(&"potato_seeds") == 5, "in both directions")

	var saved := chest.contents.to_data()
	chest.contents.add(_item(&"stone"), 99 * 24)
	var stones := chest.contents.count_of(&"stone")
	bag.add(_item(&"hoe"), 1)
	hud.transfer(bag, 0, chest.contents)
	_check(bag.count_of(&"hoe") == 2 and chest.contents.count_of(&"stone") == stones and hud.feed.get_node("%Notice").text == "Não há espaço", "a full chest refuses without losing items")
	chest.contents.load_data(saved, load(CATALOG))

	for code in [KEY_ESCAPE, KEY_E, KEY_I]:
		if not hud.is_open():
			await _interact_at(lid)
		_check(hud.is_open(), "chest opens again")
		await _press(code)
		await _wait(2)
		_check(not hud.is_open() and not player.controls_locked and not clock.is_paused() and hud.get_node("%Hotbar").visible, "%s closes the chest" % OS.get_keycode_string(code))
	await _press(KEY_I)
	_check(hud.is_open() and not hud.get_node("%Storage").visible, "the inventory alone does not show the chest")
	await _press(KEY_I)

	worlds.request_map_change("res://scenes/levels/farm.tscn", &"from_house", player)
	await worlds.map_change_finished
	worlds.request_map_change("res://scenes/levels/farmhouse_interior.tscn", &"from_farm", player)
	await worlds.map_change_finished
	var again := current_scene.get_node("Furniture/StorageChest") as StorageChest
	_check(again != chest and again.contents.to_data() == saved, "contents are kept after leaving the house")


func _slot_click(button: MouseButton, double := false) -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.pressed = true
	event.double_click = double
	return event
