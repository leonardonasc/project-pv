extends SceneTree

const LEVEL_SCENE: PackedScene = preload("res://scenes/levels/test_level.tscn")

var failures: Array[String] = []
var checks: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	root.get_node("GameSession/Ambience").process_mode = Node.PROCESS_MODE_DISABLED
	var level := LEVEL_SCENE.instantiate()
	root.add_child(level)
	await process_frame
	var player: PlayerController = level.get_node("Player")
	var foot_collision := player.get_node("CollisionShape2D") as CollisionShape2D
	var foot_rectangle := foot_collision.shape as RectangleShape2D
	_check(player.camera.get_parent() == player and player.camera.position.is_zero_approx() and player.camera.offset == player.sprite.position and foot_rectangle.size * foot_collision.global_scale.abs() == Vector2(12, 4) and foot_collision.global_position == player.global_position + Vector2(0, -2) and foot_collision.global_scale == Vector2.ONE, "camera remains centered and the player collision stays at the feet with effective size 12x4")
	_check(is_equal_approx(player.camera.zoom.x, player.default_camera_zoom), "camera starts at its configured zoom")
	_check(player.sprite.sprite_frames.get_frame_texture("idle_down", 0).get_size() == Vector2(32.0, 32.0), "sprite frame is 32 by 32 pixels")
	_check(player.sprite.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "sprite texture uses nearest filtering")
	_check(player.sprite.animation == "idle_down" and player.animation_state == "idle", "player starts in directional idle")
	_check(player.sprite.sprite_frames.get_animation_names().size() == 24, "SpriteFrames defines idle, walk, and run in four directions, with and without raised arms")
	for direction in ["down", "left", "right", "up"]:
		_check(player.sprite.sprite_frames.has_animation("idle_" + direction) and player.sprite.sprite_frames.has_animation("walk_" + direction) and player.sprite.sprite_frames.has_animation("run_" + direction), "idle, walk, and run are configured for " + direction)
	_check(player.sprite.sprite_frames.get_frame_count("idle_down") == 4 and player.sprite.sprite_frames.get_frame_count("walk_down") == 6, "idle and walk use the visually identified Tiny Farm frame sequences")
	_check(player.visual_profile.idle_sheet.get_size() == Vector2(128, 96) and player.visual_profile.walk_sheet.get_size() == Vector2(192, 96), "visual profile matches the original Tiny Farm character sheets")
	_check(player.sprite.sprite_frames.get_frame_texture("idle_up", 0).atlas == player.visual_profile.idle_sheet and player.sprite.sprite_frames.get_frame_texture("walk_right", 0).atlas == player.visual_profile.walk_sheet, "directional animation frames reference the configured idle and walk sheets")

	_check(InputMap.has_action("move_left") and InputMap.has_action("move_right") and InputMap.has_action("move_up") and InputMap.has_action("move_down"), "movement actions exist in the Input Map")
	_check(InputMap.has_action("run"), "run action exists in the Input Map")
	_check(_action_has_key("move_left", 65) and _action_has_key("move_left", 4194319), "left action maps A and Left Arrow")
	_check(_action_has_key("move_right", 68) and _action_has_key("move_right", 4194321), "right action maps D and Right Arrow")
	_check(_action_has_key("move_up", 87) and _action_has_key("move_up", 4194320), "up action maps W and Up Arrow")
	_check(_action_has_key("move_down", 83) and _action_has_key("move_down", 4194322), "down action maps S and Down Arrow")
	_check(_action_has_key("run", 4194325), "run action maps Shift")

	var cardinal := player.calculate_velocity(Vector2.RIGHT, false)
	_check(is_equal_approx(player.walk_speed, 48.0) and is_equal_approx(player.run_speed, 72.0) and is_equal_approx(player.run_speed / player.walk_speed, 1.5) and _is_exported_property(player, "walk_speed") and _is_exported_property(player, "run_speed"), "Inspector speeds are 48 and 72 px/s with a configurable 1.5x run multiplier")
	_check(is_equal_approx(cardinal.length(), player.walk_speed), "cardinal speed uses walk speed")
	for direction in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		_check(is_equal_approx(player.calculate_velocity(direction, false).length(), player.walk_speed), "each cardinal direction uses the walking speed")

	_send_key(player, 65, true)
	_send_key(player, 87, true)
	_check(player._get_input_direction() == Vector2.UP, "most recently pressed direction takes priority")
	_send_key(player, 68, true)
	_check(player._get_input_direction() == Vector2.RIGHT, "a later horizontal key takes priority over a held vertical key")
	_send_key(player, 68, false)
	_check(player._get_input_direction() == Vector2.UP, "releasing the latest key resumes the previous held direction")
	_send_key(player, 87, false)
	_check(player._get_input_direction() == Vector2.LEFT, "releasing one axis resumes the remaining held direction")
	_send_key(player, 65, false)
	_check(player._get_input_direction().is_zero_approx(), "releasing the final direction stops movement")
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
	player._update_animation(Vector2.LEFT, false)
	_check(player.facing_index == 1, "left direction selects left sprite")
	_check(player.sprite.flip_h, "left-facing side animation mirrors the source frames")
	player.set_facing_from_direction(Vector2.RIGHT)
	_check(player.facing_index == 2, "right direction selects right sprite")
	player.set_facing_from_direction(Vector2.UP)
	_check(player.facing_index == 3, "up direction selects up sprite")
	player.set_facing_from_direction(Vector2.ZERO)
	_check(player.facing_index == 3, "facing is retained when there is no input")
	player._update_animation(Vector2.ZERO, false)
	_check(player.sprite.animation == "idle_up", "stopping transitions to idle without changing facing")
	player.set_facing_from_direction(Vector2.RIGHT)
	player._update_animation(Vector2.RIGHT, false)
	_check(player.sprite.animation == "walk_right" and player.animation_state == "walk", "movement transitions to directional walk")
	player.sprite.frame = 3
	player._update_animation(Vector2.RIGHT, false)
	_check(player.sprite.frame == 3, "continuous movement does not restart the current animation")
	player._update_animation(Vector2.RIGHT, true)
	_check(player.sprite.animation == "run_right" and is_equal_approx(player.sprite.speed_scale, 1.5), "run reuses walk frames at 1.5x playback speed")
	player._update_animation(Vector2.ZERO, false)
	_check(player.sprite.animation == "idle_right" and is_equal_approx(player.sprite.speed_scale, 1.0), "releasing movement returns to idle at normal playback speed")
	player.set_facing_from_direction(Vector2.LEFT)
	player._update_animation(Vector2.LEFT, false)
	_check(player._facing_name() == "left", "pure horizontal movement uses its side-facing animation")

	player.global_position = Vector2(280.0, 192.0)
	player.sprite.frame = 0
	_send_key(player, 83, true)
	await create_timer(0.5).timeout
	_check(player.sprite.animation == "walk_down" and player.sprite.frame > 0, "walking advances sprite frames during actual physics input")
	Input.action_press("run")
	player.sprite.frame = 0
	await create_timer(0.3).timeout
	_check(player.sprite.animation == "run_down" and player.sprite.speed_scale == 1.5 and player.sprite.frame > 0, "running advances reused walk frames at 1.5x")
	Input.action_release("run")
	_send_key(player, 83, false)
	for _i in range(2):
		await physics_frame
	_check(player.sprite.animation == "idle_down", "releasing movement transitions back to idle")

	for _i in range(20):
		player.adjust_camera_zoom(1)
	_check(is_equal_approx(player.camera.zoom.x, player.maximum_camera_zoom), "camera zoom is clamped at its maximum")
	for _i in range(40):
		player.adjust_camera_zoom(-1)
	_check(is_equal_approx(player.camera.zoom.x, player.minimum_camera_zoom), "camera zoom is clamped at its minimum")
	var wheel_event := InputEventMouseButton.new()
	wheel_event.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel_event.pressed = true
	wheel_event.ctrl_pressed = true
	player._unhandled_input(wheel_event)
	_check(is_equal_approx(player.camera.zoom.x, player.minimum_camera_zoom + player.camera_zoom_step), "mouse wheel changes camera zoom")
	_check(player.sprite.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "nearest filtering remains enabled during zoom changes")
	wheel_event.button_index = MOUSE_BUTTON_WHEEL_DOWN
	player._unhandled_input(wheel_event)
	_check(is_equal_approx(player.camera.zoom.x, player.minimum_camera_zoom), "mouse wheel down zooms back out")

	player.global_position = Vector2(144.0, 200.0)
	_send_key(player, 87, true)
	for _i in range(90):
		await physics_frame
	_send_key(player, 87, false)
	var stopped_at_trunk := player.global_position.y >= 160.0 and player.global_position.y <= 164.0
	_send_key(player, 68, true)
	for _i in range(24):
		await physics_frame
	_send_key(player, 68, false)
	_send_key(player, 87, true)
	for _i in range(40):
		await physics_frame
	_send_key(player, 87, false)
	var moved_around_trunk := player.global_position.x > 155.0 and player.global_position.y < 150.0
	player.global_position = Vector2(280.0, 192.0)
	_send_key(player, 68, true)
	for _i in range(90):
		await physics_frame
	_send_key(player, 68, false)
	_check(stopped_at_trunk and moved_around_trunk and player.global_position.x < 320.0, "player stops at and circles a tree trunk while the central obstacle remains solid")

	player.global_position = Vector2(48.0, 192.0)
	_send_key(player, 65, true)
	for _i in range(90):
		await physics_frame
	_send_key(player, 65, false)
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


func _send_key(player: PlayerController, physical_keycode: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = physical_keycode
	event.pressed = pressed
	player._input(event)
