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
var settings: Node
var targeting: PlayerTargeting
## One entry per finished tool use: whether it had an effect.
var results: Array[bool] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	session = root.get_node("GameSession")
	worlds = root.get_node("WorldManager")
	clock = session.clock
	# Never the player's own save.
	session.save_path = "user://test_%s.json" % get_script().resource_path.get_file().get_basename()
	settings = root.get_node("GameSettings")
	settings.path = session.save_path + ".cfg"
	settings.audio.restore_defaults()
	settings.interface.restore_defaults()
	# Background sounds would still be playing when a short suite quits.
	session.get_node("Ambience").process_mode = Node.PROCESS_MODE_DISABLED
	_delete_saves()
	# Without a screen the window starts tiny, unlike any the game is played in.
	root.size = Vector2i(1152, 648)
	worlds.screen_transition.cover_duration = 0.0
	worlds.screen_transition.reveal_duration = 0.0
	worlds.screen_transition.announcement_duration = 0.0
	await _play()
	await _silence()
	settings.save()
	_delete_saves()
	if failures.is_empty():
		print("PASS: %s (%d checks)" % [get_script().resource_path.get_file(), checks])
	for failure in failures:
		printerr("FAIL: " + failure)
	quit(0 if failures.is_empty() else 1)


func _play() -> void:
	pass


# Quitting while a sound plays makes the engine report its samples as leaked, so the
# mixer needs a moment to let go of them.
func _silence() -> void:
	session.get_node("Ambience").process_mode = Node.PROCESS_MODE_DISABLED
	for sound: AudioStreamPlayer in root.find_children("*", "AudioStreamPlayer", true, false):
		sound.stop()
	await create_timer(0.2).timeout


func _delete_saves() -> void:
	for file in _save_files():
		DirAccess.remove_absolute("user://" + file)


func _save_files() -> Array:
	var prefix: String = session.save_path.get_file().get_basename() + "."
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
	session.begin()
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
	targeting = player.get_node("Targeting")
	if not tools.use_finished.is_connected(_on_use_finished):
		tools.use_finished.connect(_on_use_finished)


func _on_use_finished(_tool: ToolData, applied: bool) -> void:
	results.append(applied)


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
	await process_frame


func _center(cell: Vector2i) -> Vector2:
	return Vector2(cell * 16) + Vector2(8, 8)


# Stands below the cell, points at it and clicks. Returns whether it had an effect.
func _use_on(cell: Vector2i) -> bool:
	await _stand(_center(cell) + Vector2(0, 18), UP)
	return await _use_at(_center(cell))


func _use_at(point: Vector2) -> bool:
	results.clear()
	await _click(point, MOUSE_BUTTON_LEFT)
	while tools.is_using():
		await physics_frame
	return results == [true]


func _interact_at(point: Vector2) -> void:
	await _click(point, MOUSE_BUTTON_RIGHT)


# Moves the mouse over a point of the world.
func _point_at(point: Vector2) -> void:
	await _move_mouse(root.get_canvas_transform() * point)
	await _wait(2)


func _move_mouse(at: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = root.get_final_transform() * at
	event.global_position = event.position
	Input.parse_input_event(event)
	await process_frame


func _click(point: Vector2, button: MouseButton) -> void:
	await _point_at(point)
	await _click_screen(root.get_canvas_transform() * point, button)


func _click_screen(at: Vector2, button: MouseButton) -> void:
	await _move_mouse(at)
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = button
		event.pressed = pressed
		event.position = root.get_final_transform() * at
		event.global_position = event.position
		Input.parse_input_event(event)
		await process_frame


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


# An object that came with the scene, wherever it was put since. Null while not on the map.
func _object(path: String) -> Node2D:
	var map := current_scene as WorldMap
	var piece := FurnitureState.find(map, ObjectIds.of_scene(map.map_id, path))
	return piece.object() if piece != null else null


# True while what was just picked up is in the hand.
func _carrying() -> bool:
	return player.get_node("DecorationPlacer")._group != null


# Where to click for an object to stand on a place.
func _aim_for(piece: Movable, place: Vector2) -> Vector2:
	return place + piece.footprint_at(Vector2.ZERO).get_center()


# Every identity in the bag, on the map and in the chests, one entry for each time it
# appears.
func _identities() -> Array:
	var found := []
	for piece in FurnitureState.pieces_of(current_scene):
		found.append(piece.uid)
	var bags := [inventory.bag.to_data()]
	for chest: StorageChest in current_scene.find_children("*", "StorageChest", true, false):
		bags.append(chest.contents.to_data())
	while not bags.is_empty():
		for entry: Variant in bags.pop_back():
			if entry is Dictionary:
				found.append_array(entry.get("ids", []))
				if entry.get("data", {}).get("contents") is Array:
					bags.append(entry.data.contents)
	return found


func _repeated() -> Array:
	var all := _identities()
	return all.filter(func(id: String) -> bool: return all.count(id) > 1)


func _wait(frames: int) -> void:
	for _i in frames:
		await physics_frame


func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)
