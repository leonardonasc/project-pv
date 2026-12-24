extends "res://tests/support.gd"
## Input Map, right-click interactions and doors.


func _play() -> void:
	_check_map()
	var house := await _open("res://scenes/levels/farmhouse_interior.tscn")
	await _check_keys(house)
	await _check_doors()


func _check_map() -> void:
	_check(_uses("interact", MOUSE_BUTTON_RIGHT) and InputMap.action_get_events("interact").size() == 1, "only the right button interacts")
	_check(_uses("use_item", MOUSE_BUTTON_LEFT), "the left button uses the item in hand")
	var with_e := InputMap.get_actions().filter(func(action: StringName) -> bool:
		return not action.begins_with("ui_") and InputMap.action_get_events(action).any(func(event: InputEvent) -> bool: return event is InputEventKey and event.physical_keycode == KEY_E))
	_check(with_e == [&"inventory_toggle"], "E belongs to the inventory alone")
	for action in ["zoom_in", "zoom_out", "hotbar_next", "hotbar_previous"]:
		_check(InputMap.has_action(action), "%s is in the Input Map" % action)


func _check_keys(house: WorldMap) -> void:
	var bed := (house.get_node("Furniture/Bed") as Node2D).position + Vector2(0, -14)
	await _stand(Vector2(142, 100), DOWN)
	await _point_at(bed)
	_check(hud.feed.hint_for(&"interact") == "Dormir", "pointing at the bed shows its action")
	await _press(KEY_E)
	_check(hud.is_open() and not hud.dialog.visible, "beside the bed, E opens the inventory and nothing else")
	await _interact_at(bed)
	_check(not hud.dialog.visible, "right click does not reach the world behind the inventory")
	await _press(KEY_E)
	_check(not hud.is_open(), "E closes it")
	await _interact_at(bed)
	_check(hud.dialog.visible and player.facing_index == LEFT, "right click uses the bed, turning to it")
	await _press(KEY_E)
	_check(hud.dialog.visible and not hud.is_open(), "E does nothing to a question")
	var slot := inventory.selected_index
	await _press(KEY_4)
	_check(inventory.selected_index == slot, "nor do the hotbar keys")
	await _press(KEY_ESCAPE)
	_check(not hud.dialog.visible, "Esc closes it")
	await _point_at(player.position + Vector2(60, 0))
	await _click(player.position + Vector2(60, 0), MOUSE_BUTTON_RIGHT)
	_check(not hud.dialog.visible, "standing near is not enough: the mouse must point at the object")
	await _stand(Vector2(230, 160), DOWN)
	await _interact_at(bed)
	_check(not hud.dialog.visible and (hud.feed.get_node("%Notice") as Label).text == PlayerTargeting.TOO_FAR, "nor is pointing from afar")


# No click: reaching the doorway is enough, and arriving never sends the player back.
func _check_doors() -> void:
	var changes := [0]
	worlds.map_change_started.connect(func() -> void: changes[0] += 1)
	await _stand(Vector2(160, 175.9), RIGHT)
	await _walk(KEY_D, 90)
	_check(player.position.x > 215.0 and changes[0] == 0, "walking past the exit does not leave the house: %s" % player.position)
	await _stand(Vector2(192, 172), DOWN)
	await _walk(KEY_S, 40)
	_check((current_scene as WorldMap).map_id == &"farm" and changes[0] == 1, "reaching the doorway leaves the house")
	_hold(KEY_S, true)
	await _wait(30)
	_hold(KEY_S, false)
	_check(changes[0] == 1, "holding the key does not go back in")
	await _stand(Vector2(296, 134.2), RIGHT)
	await _walk(KEY_D, 60)
	_check(changes[0] == 1 and player.position.x > 325.0, "walking along the wall past the door does not enter: %s" % player.position)
	for x: float in [307.0, 317.0]:
		changes[0] = 0
		await _stand(Vector2(x, 146), DOWN)
		await _walk(KEY_W, 60)
		_check((current_scene as WorldMap).map_id == &"farmhouse" and changes[0] == 1, "walking into the door enters, from x=%d" % x)
		await _go_out()
	# Someone placed inside the area has to leave it before it works.
	var passage := current_scene.get_node("Passages/HousePassage") as MapTransition
	worlds._changing = true
	await _stand(Vector2(312, 130), UP)
	await _wait(3)
	worlds._changing = false
	changes[0] = 0
	await _wait(20)
	_check(passage.overlaps_body(player) and changes[0] == 0, "arriving inside a passage does not trigger it")
	await _stand(Vector2(312, 150), UP)
	await _stand(Vector2(312, 130), UP)
	await _arrive()
	_check((current_scene as WorldMap).map_id == &"farmhouse", "stepping out and in again does")


func _go_out() -> void:
	worlds.request_map_change("res://scenes/levels/farm.tscn", &"from_house", player)
	await worlds.map_change_finished
	await _wait(3)


func _walk(key: int, frames: int) -> void:
	_hold(key, true)
	for _i in frames:
		await physics_frame
		if worlds.is_changing_map():
			break
	_hold(key, false)
	await _arrive()


func _hold(key: int, pressed: bool) -> void:
	_key(key, pressed)


func _arrive() -> void:
	for _i in 60:
		await physics_frame
		if not worlds.is_changing_map():
			break
	await _wait(3)


func _uses(action: StringName, button: MouseButton) -> bool:
	return InputMap.action_get_events(action).any(func(event: InputEvent) -> bool: return event is InputEventMouseButton and event.button_index == button)
