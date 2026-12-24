extends SceneTree
## Real key presses in the four directions, walking and stopping. The source side
## art looks right, so only the left direction is mirrored.

const CASES := [
	[KEY_D, "right", Vector2.RIGHT, false],
	[KEY_A, "left", Vector2.LEFT, true],
	[KEY_W, "up", Vector2.UP, false],
	[KEY_S, "down", Vector2.DOWN, false],
]

var checks := 0
var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	root.get_node("GameSession/Ambience").process_mode = Node.PROCESS_MODE_DISABLED
	var farm := (load("res://scenes/levels/farm.tscn") as PackedScene).instantiate() as WorldMap
	root.add_child(farm)
	current_scene = farm
	var player := farm.find_player()
	var side_row := player.visual_profile.side_row * player.visual_profile.frame_size.y
	for spec in CASES:
		player.position = Vector2(480, 226)
		await _wait(2)
		var from := player.position
		_key(player, spec[0], true)
		await _wait(20)
		_check((player.position - from).normalized().is_equal_approx(spec[2]), "%s: moves %s" % [spec[1], spec[1]])
		_check(player.sprite.animation == "walk_" + spec[1] and player.sprite.flip_h == spec[3], "%s: walk uses the right sprite and mirroring" % spec[1])
		_key(player, spec[0], false)
		await _wait(20)
		_check(player.sprite.animation == "idle_" + spec[1] and player.sprite.flip_h == spec[3], "%s: stopping keeps the last direction" % spec[1])
		_check(player.sprite.is_playing(), "%s: idle is animated" % spec[1])
	for state in ["idle_", "walk_", "run_"]:
		for side in ["left", "right"]:
			var texture := player.sprite.sprite_frames.get_frame_texture(state + side, 0) as AtlasTexture
			_check(int(texture.region.position.y) == side_row, state + side + " reads the side row")
	if failures.is_empty():
		print("PASS: orientation tests (" + str(checks) + " checks)")
	for failure in failures:
		printerr("FAIL: " + failure)
	quit(0 if failures.is_empty() else 1)


func _wait(frames: int) -> void:
	for _i in frames:
		await physics_frame


func _key(player: PlayerController, code: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	player._input(event)


func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)
