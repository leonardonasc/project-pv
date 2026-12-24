extends SceneTree

const FARM := preload("res://scenes/levels/farm.tscn")
const HOUSE := preload("res://scenes/levels/farmhouse_interior.tscn")
const RESOLUTIONS := [Vector2i(1152, 648), Vector2i(640, 480), Vector2i(2560, 1080), Vector2i(720, 1280)]

var checks := 0
var failures: Array[String] = []
var manager: Node


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	root.get_node("GameSession/Ambience").process_mode = Node.PROCESS_MODE_DISABLED
	manager = root.get_node("WorldManager")
	await _check_square_covers_screen()
	await _check_interior()
	await _check_round_trip()
	if failures.is_empty():
		print("PASS: house tests (" + str(checks) + " checks)")
	for failure in failures:
		printerr("FAIL: " + failure)
	quit(0 if failures.is_empty() else 1)


func _check_square_covers_screen() -> void:
	var transition: ScreenTransition = manager.screen_transition
	var square := transition.get_node("Square") as Polygon2D
	var original_turns := transition.turns
	for resolution: Vector2i in RESOLUTIONS:
		root.size = resolution
		await process_frame
		var covered := true
		for turns in [0.0, 0.25, 0.5, 0.4, 1.0]:
			transition.turns = turns
			transition.progress = 1.0
			var view := Rect2(Vector2.ZERO, root.get_visible_rect().size)
			for corner: Vector2 in [view.position, Vector2(view.end.x, 0), view.end, Vector2(0, view.end.y)]:
				covered = covered and Geometry2D.is_point_in_polygon(square.transform.affine_inverse() * corner, square.polygon)
		_check(covered, "square covers every corner at %s for any rotation" % resolution)
	transition.turns = original_turns
	transition.progress = 0.0
	_check(not transition.visible, "transition is hidden when idle")
	root.size = RESOLUTIONS[0]
	await process_frame


func _check_interior() -> void:
	var house := HOUSE.instantiate() as WorldMap
	root.add_child(house)
	current_scene = house
	await physics_frame
	await physics_frame
	var player := house.find_player()
	_check(house.map_id == &"farmhouse" and player != null, "interior is a WorldMap with a player")
	for id in {"Bed": &"bed", "StorageChest": &"storage_chest"}.keys():
		var point := house.get_node("Furniture/%s/InteractionPoint" % id) as InteractionPoint
		var calls := []
		point.interacted.connect(func(source: InteractionPoint, _who: PlayerController) -> void: calls.append(source.interaction_id))
		point.interact(player)
		_check(calls == [{"Bed": &"bed", "StorageChest": &"storage_chest"}[id]], id + " exposes its interaction point")
	var pieces := house.get_node("Furniture").get_children() + house.get_node("WallDecor").get_children() + house.get_node("Rugs").get_children()
	_check(pieces.size() > 15 and pieces.all(func(node: Node) -> bool: return not node.scene_file_path.is_empty()), "every piece of furniture is a reusable instance")

	var visited := _reachable(house, player)
	for marker: Marker2D in house.get_node("EntryPoints").get_children():
		_check(visited.has(Vector2i(marker.position) / 4), marker.name + " is reachable")
	_check(visited.keys().all(func(cell: Vector2i) -> bool: return Rect2(104, 78, 176, 124).has_point(cell * 4)), "player cannot leave the room")
	for spec in [["bed", "Furniture/Bed"], ["storage chest", "Furniture/StorageChest"]]:
		var area := house.get_node(spec[1] + "/InteractionPoint/CollisionShape2D") as CollisionShape2D
		var rect := Rect2(area.global_position - area.shape.size * 0.5, area.shape.size).grow(12)
		_check(visited.keys().any(func(cell: Vector2i) -> bool: return rect.has_point(cell * 4)), "player can get within reach of the %s" % spec[0])
	_check(house.surface_at(Vector2(192, 160)) == &"wood" and house.surface_at(Vector2(192, 120)) == &"carpet", "floor is wood and the rug is carpet")
	current_scene = null
	house.free()


func _check_round_trip() -> void:
	var farm := FARM.instantiate() as WorldMap
	root.add_child(farm)
	current_scene = farm
	await physics_frame
	var player := farm.find_player()
	var profile := player.visual_profile
	var zoom := player.camera.zoom

	# Walking past the door must not open it.
	player.position = Vector2(336, 138)
	_key(player, KEY_A, true)
	for _i in 40:
		await physics_frame
	_key(player, KEY_A, false)
	_check(player.position.x < 312.0 and not manager.is_changing_map(), "walking past the door does not open it")

	player.position = Vector2(312, 150)
	var started := [0]
	manager.map_change_started.connect(func() -> void: started[0] += 1)
	var swap_progress := [-1.0]
	root.child_entered_tree.connect(func(node: Node) -> void:
		if node is WorldMap:
			swap_progress[0] = manager.screen_transition.progress)
	_key(player, KEY_W, true)
	for _i in 60:
		await physics_frame
		if manager.is_changing_map():
			break
	_check(manager.is_changing_map() and player.controls_locked, "walking up to the door starts the transition and locks the controls")
	var frozen_at := player.position
	for _i in 5:
		await physics_frame
		manager.request_map_change("res://scenes/levels/farm.tscn", &"start", player)
	player.adjust_camera_zoom(0)
	_check(player.position == frozen_at and player.animation_state == "idle", "held keys do not move the player during the transition")
	_key(player, KEY_W, false)
	await manager.map_change_finished
	var house := current_scene as WorldMap
	_check(house != null and house.map_id == &"farmhouse" and house.find_player() == player, "the same player arrives in the house")
	_check(is_equal_approx(swap_progress[0], 1.0), "scenes are swapped only while the screen is fully covered")
	_check(started[0] == 1, "repeated requests during a transition are ignored")
	_check(player.position == (house.get_node("EntryPoints/FromFarm") as Marker2D).position and player.facing_index == 3, "player arrives at the entry point, facing the room")
	_check(player.visual_profile == profile, "character appearance is kept")
	_check(not player.controls_locked and is_zero_approx(manager.screen_transition.progress), "controls return after the reveal")
	var view := root.get_visible_rect().size / player.camera.zoom
	_check(view.x <= 384.01 and view.y <= 224.01, "room fills the camera limits")

	_key(player, KEY_S, true)
	for _i in 90:
		await physics_frame
		if manager.is_changing_map():
			break
	_key(player, KEY_S, false)
	_check(manager.is_changing_map(), "leaving through the doorway starts the transition")
	await manager.map_change_finished
	var returned := current_scene as WorldMap
	_check(returned != null and returned.map_id == &"farm" and returned.find_player() == player, "the same player returns to the farm")
	_check(player.position == (returned.get_node("EntryPoints/FromHouse") as Marker2D).position and player.facing_index == 0, "player returns in front of the door, facing away from it")
	_check(player.camera.zoom == zoom, "the zoom chosen on the farm is restored")
	for _i in 10:
		await physics_frame
	_check(not manager.is_changing_map() and started[0] == 2, "arriving does not trigger the door again")
	_check(root.get_children().filter(func(node: Node) -> bool: return node is WorldMap).size() == 1, "the previous map is released")


func _reachable(map: WorldMap, player: PlayerController) -> Dictionary:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = (player.get_node("CollisionShape2D") as CollisionShape2D).shape
	query.collision_mask = 1
	var space := map.get_world_2d().direct_space_state
	var start := Vector2i(player.position) / 4
	var visited := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty() and visited.size() < 20000:
		var cell: Vector2i = queue.pop_back()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := cell + step
			query.transform = Transform2D(0.0, Vector2(next * 4) + Vector2(0, -2))
			if not visited.has(next) and space.intersect_shape(query, 1).is_empty():
				visited[next] = true
				queue.append(next)
	return visited


func _key(player: PlayerController, code: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	player._input(event)


func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)
