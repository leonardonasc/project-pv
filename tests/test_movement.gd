extends SceneTree

const LEVEL_SCENE: PackedScene = preload("res://scenes/levels/test_level.tscn")

var failures: Array[String] = []
var checks: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var level := LEVEL_SCENE.instantiate()
	root.add_child(level)
	await process_frame
	var player: PlayerController = level.get_node("Player")
	_check(player.camera.get_parent() == player and player.camera.position.is_zero_approx(), "camera is centered on the player")
	_check(is_equal_approx(player.camera.zoom.x, player.default_camera_zoom), "camera starts at its configured zoom")
	_check(player.sprite.region_rect.size == Vector2(32.0, 32.0), "sprite frame is 32 by 32 pixels")
	_check(player.sprite.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "sprite texture uses nearest filtering")

	_check(InputMap.has_action("move_left") and InputMap.has_action("move_right") and InputMap.has_action("move_up") and InputMap.has_action("move_down"), "movement actions exist in the Input Map")
	_check(InputMap.has_action("run"), "run action exists in the Input Map")
	_check(_action_has_key("move_left", 65) and _action_has_key("move_left", 4194319), "left action maps A and Left Arrow")
	_check(_action_has_key("move_right", 68) and _action_has_key("move_right", 4194321), "right action maps D and Right Arrow")
	_check(_action_has_key("move_up", 87) and _action_has_key("move_up", 4194320), "up action maps W and Up Arrow")
	_check(_action_has_key("move_down", 83) and _action_has_key("move_down", 4194322), "down action maps S and Down Arrow")
	_check(_action_has_key("run", 4194325), "run action maps Shift")

	var cardinal := player.calculate_velocity(Vector2.RIGHT, false)
	var diagonal := player.calculate_velocity(Vector2(1.0, 1.0), false)
	_check(is_equal_approx(player.walk_speed, 48.0) and is_equal_approx(player.run_speed, 72.0) and is_equal_approx(player.run_speed / player.walk_speed, 1.5) and _is_exported_property(player, "walk_speed") and _is_exported_property(player, "run_speed"), "Inspector speeds are 48 and 72 px/s with a configurable 1.5x run multiplier")
	_check(is_equal_approx(cardinal.length(), diagonal.length()), "diagonal walking speed equals cardinal walking speed")
	_check(is_equal_approx(cardinal.length(), player.walk_speed), "cardinal speed uses walk speed")
	for direction in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT, Vector2(1, 1), Vector2(1, -1), Vector2(-1, 1), Vector2(-1, -1)]:
		_check(is_equal_approx(player.calculate_velocity(direction, false).length(), player.walk_speed), "each of eight directions uses the same walking speed")
	var running := player.calculate_velocity(Vector2.RIGHT, true)
	var walking := player.calculate_velocity(Vector2.RIGHT, false)
	_check(running.length() > walking.length() and is_equal_approx(running.length(), player.run_speed), "run speed is greater than walking speed")
	_check(is_equal_approx(player.calculate_velocity(Vector2(2.0, 0.0), false).length(), player.walk_speed), "input magnitude is capped at one")
	Input.action_press("run")
	_check(Input.is_action_pressed("run") and is_equal_approx(player.calculate_velocity(Vector2.RIGHT, Input.is_action_pressed("run")).length(), player.run_speed), "holding Shift selects run speed")
	Input.action_release("run")
	_check(not Input.is_action_pressed("run") and is_equal_approx(player.calculate_velocity(Vector2.RIGHT, Input.is_action_pressed("run")).length(), player.walk_speed), "releasing Shift restores walking speed")

	player.set_facing_from_direction(Vector2.DOWN)
	_check(player.facing_index == 0, "down direction selects down sprite")
	player.set_facing_from_direction(Vector2.LEFT)
	_check(player.facing_index == 1, "left direction selects left sprite")
	player.set_facing_from_direction(Vector2.RIGHT)
	_check(player.facing_index == 2, "right direction selects right sprite")
	player.set_facing_from_direction(Vector2.UP)
	_check(player.facing_index == 3, "up direction selects up sprite")
	player.set_facing_from_direction(Vector2.ZERO)
	_check(player.facing_index == 3, "facing is retained when there is no input")

	for _i in range(20):
		player.adjust_camera_zoom(1)
	_check(is_equal_approx(player.camera.zoom.x, player.maximum_camera_zoom), "camera zoom is clamped at its maximum")
	for _i in range(40):
		player.adjust_camera_zoom(-1)
	_check(is_equal_approx(player.camera.zoom.x, player.minimum_camera_zoom), "camera zoom is clamped at its minimum")
	var wheel_event := InputEventMouseButton.new()
	wheel_event.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel_event.pressed = true
	player._unhandled_input(wheel_event)
	_check(is_equal_approx(player.camera.zoom.x, player.minimum_camera_zoom + player.camera_zoom_step), "mouse wheel changes camera zoom")
	wheel_event.button_index = MOUSE_BUTTON_WHEEL_DOWN
	player._unhandled_input(wheel_event)
	_check(is_equal_approx(player.camera.zoom.x, player.minimum_camera_zoom), "mouse wheel down zooms back out")

	player.global_position = Vector2(280.0, 192.0)
	Input.action_press("move_right")
	for _i in range(90):
		await physics_frame
	Input.action_release("move_right")
	_check(player.global_position.x < 320.0, "player collides with the central obstacle")

	player.global_position = Vector2(48.0, 192.0)
	Input.action_press("move_left")
	for _i in range(90):
		await physics_frame
	Input.action_release("move_left")
	_check(player.global_position.x >= 22.0, "player collides with the left level boundary")

	if failures.is_empty():
		print("PASS: movement tests (" + str(checks) + " checks)")
		quit(0)
	else:
		for failure in failures:
			printerr("FAIL: " + failure)
		quit(1)


func _check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures.append(description)


func _action_has_key(action_name: String, physical_keycode: int) -> bool:
	for event in InputMap.action_get_events(action_name):
		if event is InputEventKey and event.physical_keycode == physical_keycode:
			return true
	return false


func _is_exported_property(object: Object, property_name: StringName) -> bool:
	for property_info in object.get_property_list():
		if property_info.name == property_name and (int(property_info.usage) & PROPERTY_USAGE_EDITOR) != 0:
			return true
	return false
