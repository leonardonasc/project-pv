extends SceneTree
## Shared helpers for the suites that play the game. Subclasses implement _play().

const DOWN := 0
const LEFT := 1
const RIGHT := 2
const UP := 3
const CATALOG := "res://resources/items/item_catalog.tres"

var checks := 0
var failures: Array[String] = []
var session: Node
var worlds: Node
var clock: GameClock
var player: PlayerController
var inventory: PlayerInventory
var tools: ToolUser
var energy: PlayerEnergy
var hud: PlayerHud


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	session = root.get_node("GameSession")
	worlds = root.get_node("WorldManager")
	clock = session.clock
	# Never the player's own save.
	session.save_path = "user://test_%s.json" % get_script().resource_path.get_file().get_basename()
	_delete_saves()
	worlds.screen_transition.cover_duration = 0.0
	worlds.screen_transition.reveal_duration = 0.0
	await _play()
	_delete_saves()
	if failures.is_empty():
		print("PASS: %s (%d checks)" % [get_script().resource_path.get_file(), checks])
	for failure in failures:
		printerr("FAIL: " + failure)
	await create_timer(0.2).timeout
	quit(0 if failures.is_empty() else 1)


func _play() -> void:
	pass


func _delete_saves() -> void:
	for file in _save_files():
		DirAccess.remove_absolute("user://" + file)


func _save_files() -> Array:
	var prefix: String = session.save_path.get_file()
	return Array(DirAccess.get_files_at("user://")).filter(func(file: String) -> bool: return file.begins_with(prefix))


func _open(scene: String) -> WorldMap:
	if current_scene != null:
		current_scene.free()
	var map := (load(scene) as PackedScene).instantiate() as WorldMap
	root.add_child(map)
	current_scene = map
	_use_player(map.find_player())
	await _wait(3)
	return map


# Launches the game the way the executable does.
func _launch() -> void:
	if current_scene != null:
		current_scene.free()
	worlds.map_states = {}
	session.saving_enabled = false
	clock.load_state({})
	change_scene_to_file("res://scenes/main.tscn")
	for _i in 5:
		await process_frame
	_use_player((current_scene as WorldMap).find_player())
	await _wait(3)


func _use_player(found: PlayerController) -> void:
	player = found
	inventory = player.get_node("Inventory")
	tools = player.get_node("ToolUser")
	energy = player.get_node("Energy")
	hud = player.get_node("Hud")


func _item(id: StringName) -> ItemData:
	return (load(CATALOG) as ItemCatalog).find(id)


func _equip(id: StringName) -> bool:
	for index in inventory.hotbar_size:
		var stack := inventory.bag.stack_at(index)
		if stack != null and stack.item.id == id:
			await _press(KEY_1 + index)
			await _wait(2)
			return true
	return false


func _stand(position: Vector2, facing: int) -> void:
	player.position = position
	player.face(facing)
	await _wait(2)


# Stands below the cell, faces it and presses the use key.
func _use_on(cell: Vector2i) -> void:
	await _stand(Vector2(cell * 16) + Vector2(8, 26), UP)
	await _press(KEY_SPACE)
	while tools.is_using():
		await physics_frame


func _press(code: int) -> void:
	for pressed in [true, false]:
		_key(code, pressed)
		await process_frame


func _key(code: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)


func _wait(frames: int) -> void:
	for _i in frames:
		await physics_frame


func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)
