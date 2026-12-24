extends SceneTree

const LIBRARY := preload("res://resources/audio/footstep_library.tres")

var checks := 0
var failures: Array[String] = []
var heard: Array[StringName] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	root.get_node("GameSession/Ambience").process_mode = Node.PROCESS_MODE_DISABLED
	_check_library()
	var farm := await _open("res://scenes/levels/farm.tscn")
	var player := farm.find_player()
	var steps := player.get_node("Footsteps") as Footsteps
	_check(steps.bus == &"Footsteps" and AudioServer.get_bus_index("Footsteps") > 0, "footsteps play on their own bus")
	steps.stepped.connect(func(surface: StringName) -> void: heard.append(surface))

	for spec in [[Vector2(480, 224), &"dirt"], [Vector2(400, 176), &"dirt"], [Vector2(450, 150), &"grass"]]:
		_check(farm.surface_at(spec[0]) == spec[1], "farm surface at %s is %s" % spec)

	await _walk(player, Vector2(460, 224), KEY_D, 90)
	_check(heard.size() >= 3 and heard.size() <= 5 and heard.all(func(id: StringName) -> bool: return id == &"dirt"), "path sounds like dirt, two steps per cycle: " + str(heard))
	var walked := heard.size()
	await _wait(12)
	_check(not steps.playing and heard.size() == walked, "sound stops when the player stops")
	Input.action_press("run")
	await _walk(player, Vector2(460, 224), KEY_D, 90)
	Input.action_release("run")
	_check(heard.size() > walked, "running steps follow the faster cycle")
	await _walk(player, Vector2(430, 150), KEY_D, 60)
	_check(heard.size() > 0 and heard.all(func(id: StringName) -> bool: return id == &"grass"), "lawn sounds like grass: " + str(heard))

	# Beside the door steps, already touching the wall.
	player.position = Vector2(327, 136)
	_key(player, KEY_W, true)
	await _wait(20)
	heard.clear()
	await _wait(90)
	_check(heard.is_empty() and player.sprite.animation == &"walk_up", "pushing against a wall is silent")
	_key(player, KEY_W, false)

	await _open("res://scenes/levels/farmhouse_interior.tscn")
	player = (current_scene as WorldMap).find_player()
	player.get_node("Footsteps").stepped.connect(func(surface: StringName) -> void: heard.append(surface))
	await _walk(player, Vector2(150, 160), KEY_D, 60)
	_check(heard.size() > 0 and heard.all(func(id: StringName) -> bool: return id == &"wood"), "house floor sounds like wood: " + str(heard))
	await _walk(player, Vector2(175, 120), KEY_D, 40)
	_check(heard.size() > 0 and heard.all(func(id: StringName) -> bool: return id == &"carpet"), "rug overrides the floor: " + str(heard))

	var demo := await _open("res://scenes/levels/test_level.tscn")
	_check(demo.surface_at(Vector2(250, 144)) == &"stone" and demo.surface_at(Vector2(60, 300)) == &"grass", "stone road and grass are told apart on the demo map")
	if failures.is_empty():
		print("PASS: footstep tests (" + str(checks) + " checks)")
	for failure in failures:
		printerr("FAIL: " + failure)
	quit(0 if failures.is_empty() else 1)


func _check_library() -> void:
	for id: StringName in [&"grass", &"dirt", &"wood", &"stone"]:
		var surface := LIBRARY.surface_for(id)
		var randomizer := surface.walk as AudioStreamRandomizer
		_check(surface.id == id and randomizer != null and randomizer.streams_count > 0 and randomizer.get_stream(0) != null, "%s has its own samples" % id)
		_check(randomizer.random_pitch > 1.0 and randomizer.random_volume_offset_db > 0.0, "%s varies pitch and volume" % id)
		_check(surface.stream_for(true) != null, "%s can be heard while running" % id)
	_check(LIBRARY.surface_for(&"unknown") == LIBRARY.fallback and LIBRARY.surface_for(&"") == LIBRARY.fallback and LIBRARY.fallback.walk != null, "unknown surfaces use the fallback")


func _open(path: String) -> WorldMap:
	if current_scene != null:
		current_scene.free()
	var map := (load(path) as PackedScene).instantiate() as WorldMap
	root.add_child(map)
	current_scene = map
	await _wait(3)
	return map


func _walk(player: PlayerController, from: Vector2, code: int, frames: int) -> void:
	player.position = from
	await _wait(3)
	heard.clear()
	_key(player, code, true)
	await _wait(frames)
	_key(player, code, false)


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
