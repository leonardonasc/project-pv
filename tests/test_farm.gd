extends SceneTree

const FARM := preload("res://scenes/levels/farm.tscn")
const MAIN := preload("res://scenes/main.tscn")
const GRID_STEP := 8

var checks := 0
var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	root.get_node("GameSession/Ambience").process_mode = Node.PROCESS_MODE_DISABLED
	var pristine := FARM.instantiate()
	var authored := _describe(pristine)
	pristine.free()

	var farm := FARM.instantiate() as WorldMap
	root.add_child(farm)
	current_scene = farm
	await process_frame
	await physics_frame
	await physics_frame
	var player := farm.find_player()
	_check(player != null, "farm has a Player directly under its root")
	if player == null:
		_finish(farm)
		return

	_check_player(farm, player)
	_check_editable_structure(farm)
	_check_layers(farm)
	_check_terrain_painting(farm)
	_check_reachability(farm, player)
	_check(_describe(farm) == authored, "startup does not add, remove or move any authored node")
	await _check_map_edges(player)
	await _check_house_sorting(farm, player)
	_check_input_regressions(player)

	var main := MAIN.instantiate()
	_check(main.has_method("_ready") and not main is WorldMap, "main scene hands over to the game session (covered by the cycle tests)")
	main.free()
	_finish(farm)


func _check_player(farm: WorldMap, player: PlayerController) -> void:
	var hitbox := player.get_node("CollisionShape2D") as CollisionShape2D
	_check((hitbox.shape as RectangleShape2D).size == Vector2(12, 4) and hitbox.position == Vector2(0, -2), "approved player hitbox is unchanged")
	_check(is_equal_approx(player.walk_speed, 48.0) and is_equal_approx(player.run_speed, 72.0), "approved speeds are unchanged")
	var camera := player.camera
	_check(camera.limit_left == 0 and camera.limit_top == 0 and camera.limit_right == 960 and camera.limit_bottom == 480, "camera limits match the 60x30 farm")
	_check(player.position == (farm.get_node("EntryPoints/Start") as Marker2D).position, "player starts at the Start marker")
	for entry: String in ["from_village", "from_wilderness", "from_house", "from_seed_shop", "from_general_store", "from_dungeon"]:
		_check(farm.world_spawn(entry) == (farm.get_node("EntryPoints/" + entry.to_pascal_case()) as Marker2D).position, entry + " resolves to its marker by name")
	for _i in 40:
		player.adjust_camera_zoom(-1)
	var view := farm.get_viewport_rect().size / camera.zoom
	_check(view.x <= 960.01 and view.y <= 480.01, "minimum zoom never shows the area outside the farm")
	for _i in 60:
		player.adjust_camera_zoom(1)
	_check(is_equal_approx(camera.zoom.x, player.maximum_camera_zoom), "maximum zoom still works on the farm")


func _check_editable_structure(farm: WorldMap) -> void:
	_check(farm.scene_file_path == "res://scenes/levels/farm.tscn" and farm.get_script().resource_path.ends_with("world_map.gd"), "farm is a plain authored scene without its own script")
	for container in ["Buildings", "Trees", "Bushes", "Rocks", "Props"]:
		var group := farm.get_node_or_null(container)
		_check(group != null and group.get_child_count() > 0 and group.y_sort_enabled and group.get_children().all(func(node: Node) -> bool: return not node.scene_file_path.is_empty()), container + " holds only reusable scene instances and is Y-sorted")
	var clean_names := true
	# The interface has nodes of its own, created by the engine's containers.
	for node in farm.find_children("*", "", true, false):
		clean_names = clean_names and (not String(node.name).contains("@") or farm.get_node("Player").is_ancestor_of(node))
	_check(clean_names, "no node has an auto-generated name")
	var house := farm.get_node("Buildings/Farmhouse")
	var body := house.get_node_or_null("Body") as Sprite2D
	_check(body != null and body.region_enabled and body.region_rect.has_area() and Rect2(Vector2.ZERO, body.texture.get_size()).encloses(body.region_rect), "the house is a single sprite cut from its sheet")
	_check(body != null and house.find_children("*", "Sprite2D", true, false) == [body] and is_equal_approx(body.position.y + body.region_rect.size.y, 3.0), "the drawing, with its own door and windows, stands on the house base, with only its shadow in front")
	_check(farm.is_editable_instance(house), "house parts are editable inside the farm scene")
	_check(not house.y_sort_enabled, "house parts sort together from the house base")
	for passage in farm.get_node("Passages").get_children():
		_check(passage is MapTransition and passage.collision_mask == 2 and ResourceLoader.exists(passage.target_scene_path), passage.name + " leads to an existing map")


func _check_layers(farm: WorldMap) -> void:
	var soil := farm.get_node("Ground/Soil") as TileMapLayer
	var grass := farm.get_node("Ground/Grass") as TileMapLayer
	var water := farm.get_node("Ground/Water") as TileMapLayer
	var gaps := 0
	var invalid := 0
	for y in farm.map_size_tiles.y:
		for x in farm.map_size_tiles.x:
			gaps += int(soil.get_cell_source_id(Vector2i(x, y)) == -1)
	for layer in farm.find_children("*", "TileMapLayer", true, false):
		for cell in layer.get_used_cells():
			invalid += int(layer.get_cell_tile_data(cell) == null)
	_check(gaps == 0, "soil covers the whole map")
	_check(invalid == 0, "every painted cell references an existing tile")
	var blocked := 0
	for cell in water.get_used_cells():
		blocked += int(water.get_cell_tile_data(cell).get_collision_polygons_count(0) > 0 and grass.get_cell_tile_data(cell).terrain == 1)
	_check(blocked == water.get_used_cells().size() and blocked > 0, "every water cell has collision from its tile and an opening in the grass")
	var on_water := []
	for container in ["Trees", "Bushes", "Rocks", "Props", "Buildings"]:
		for object: Node2D in farm.get_node(container).get_children():
			if water.get_cell_source_id(water.local_to_map(object.position)) != -1:
				on_water.append(object.name)
	_check(on_water.is_empty(), "no land object stands on water: " + str(on_water))


# Simulates painting with the editor's Terrains tab on copies of the layers.
func _check_terrain_painting(farm: WorldMap) -> void:
	var block: Array[Vector2i] = []
	for y in range(5, 9):
		for x in range(27, 31):
			block.append(Vector2i(x, y))
	for spec in [["Ground/Grass", 0, 1], ["Ground/Water", 0, 0], ["Ground/ForestFloor", 1, 0]]:
		var layer := farm.get_node(spec[0]).duplicate() as TileMapLayer
		layer.set_cells_terrain_connect(block, spec[1], spec[2])
		var painted := block.all(func(cell: Vector2i) -> bool: return layer.get_cell_tile_data(cell) != null and layer.get_cell_tile_data(cell).terrain == spec[2])
		var corner := layer.get_cell_tile_data(block[0])
		var center := layer.get_cell_tile_data(Vector2i(28, 6))
		_check(painted and (spec[0] == "Ground/ForestFloor" or corner.get_terrain_peering_bit(TileSet.CELL_NEIGHBOR_TOP_SIDE) != center.get_terrain_peering_bit(TileSet.CELL_NEIGHBOR_TOP_SIDE)), spec[0] + " can be painted with terrains and draws its own edges")
		layer.free()


# Flood fill with the real player hitbox against the real physics world.
func _check_reachability(farm: WorldMap, player: PlayerController) -> void:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = (player.get_node("CollisionShape2D") as CollisionShape2D).shape
	query.collision_mask = 1
	query.exclude = [player.get_rid()]
	var space := farm.get_world_2d().direct_space_state
	var start := Vector2i(player.position) / GRID_STEP
	var visited := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := cell + step
			if visited.has(next):
				continue
			query.transform = Transform2D(0.0, Vector2(next * GRID_STEP) + Vector2(0, -2))
			if space.intersect_shape(query, 1).is_empty():
				visited[next] = true
				queue.append(next)
	var bounds := Rect2(0, 0, 968, 488)
	_check(visited.keys().all(func(cell: Vector2i) -> bool: return bounds.has_point(cell * GRID_STEP)), "player cannot leave the map anywhere")
	for marker: Marker2D in farm.get_node("EntryPoints").get_children():
		_check(visited.has(Vector2i(marker.position) / GRID_STEP), marker.name + " is reachable from the start")
	for area: Control in farm.get_node("ReservedAreas").get_children():
		var free := 0
		var total := 0
		for y in range(ceili(area.position.y / GRID_STEP), int(area.get_rect().end.y / GRID_STEP)):
			for x in range(ceili(area.position.x / GRID_STEP), int(area.get_rect().end.x / GRID_STEP)):
				total += 1
				free += int(visited.has(Vector2i(x, y)))
		_check(free > total * 0.75, "%s is reachable and mostly free (%d of %d)" % [area.name, free, total])


func _check_map_edges(player: PlayerController) -> void:
	# Where the exits lead is covered by the region and journey tests.
	for exit: String in ["VillagePassage", "WildernessPassage"]:
		current_scene.get_node("Passages/" + exit).target_scene_path = ""
	for y in [226.0, 386.0]:
		player.position = Vector2(920, y)
		_send_key(player, KEY_D, true)
		for _i in 90:
			await physics_frame
		_send_key(player, KEY_D, false)
		_check(player.position.x > 940.0 and player.position.x <= 960.0, "an inactive exit stops the player at the map edge")
	player.position = Vector2(200, 180)
	_send_key(player, KEY_A, true)
	for _i in 90:
		await physics_frame
	_send_key(player, KEY_A, false)
	_check(player.position.x > 160.0, "river blocks the player at the landing")


func _check_house_sorting(farm: WorldMap, player: PlayerController) -> void:
	var house := farm.get_node("Buildings/Farmhouse") as Node2D
	# Beside the steps, so the door does not open.
	player.position = house.position + Vector2(27, 40)
	_send_key(player, KEY_W, true)
	for _i in 90:
		await physics_frame
	_send_key(player, KEY_W, false)
	_check(player.position.y >= house.position.y and player.position.y < house.position.y + 8.0, "player stops at the house wall, in front of it")


func _check_input_regressions(player: PlayerController) -> void:
	_send_key(player, KEY_D, true)
	player.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_check(player._get_input_direction().is_zero_approx(), "losing window focus stops a held direction")
	var original := InputMap.action_get_events("move_left")
	var remapped := InputEventKey.new()
	remapped.physical_keycode = KEY_J
	InputMap.action_erase_events("move_left")
	InputMap.action_add_event("move_left", remapped)
	_send_key(player, KEY_J, true)
	_check(player._get_input_direction() == Vector2.LEFT, "movement follows keys remapped in the Input Map")
	_send_key(player, KEY_J, false)
	InputMap.action_erase_events("move_left")
	for event in original:
		InputMap.action_add_event("move_left", event)


func _describe(node: Node) -> Array:
	var result := []
	for child in node.find_children("*", "Node2D", true, false):
		var player := node.get_node("Player")
		var details := node.get_node_or_null(SeasonLook.DETAILS)
		if details != null and (child == details or details.is_ancestor_of(child)):
			continue
		if child != player and not player.is_ancestor_of(child):
			result.append([node.get_path_to(child), child.transform])
	return result


func _send_key(player: PlayerController, physical_keycode: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = physical_keycode
	event.pressed = pressed
	player._input(event)


func _finish(farm: Node) -> void:
	current_scene = null
	farm.free()
	if failures.is_empty():
		print("PASS: farm tests (" + str(checks) + " checks)")
		quit(0)
	else:
		for failure in failures:
			printerr("FAIL: " + failure)
		quit(1)


func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)
