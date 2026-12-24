extends SceneTree

const FIRST := preload("res://scenes/levels/test_level.tscn")
const SECOND := preload("res://scenes/levels/test_level_second.tscn")

var checks := 0
var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	root.get_node("GameSession/Ambience").process_mode = Node.PROCESS_MODE_DISABLED
	var level := FIRST.instantiate() as DemoMap
	root.add_child(level)
	current_scene = level
	await process_frame
	var player := level.find_child("Player", true, false) as PlayerController
	var manager := root.get_node("WorldManager")
	# This suite checks the swap itself; test_house.gd checks the animation.
	manager.screen_transition.cover_duration = 0.0
	manager.screen_transition.reveal_duration = 0.0
	var transition := level.get_node("ExitToSecond") as MapTransition
	await physics_frame
	if transition.has_overlapping_bodies():
		print("[TestDiagnostic] initial overlapping bodies=%s" % [transition.get_overlapping_bodies().map(func(body: Node): return body.name)])
	_check(player != null, "first map has a player")
	_check(level.layers.size() == 5, "map has separate terrain, paths, decoration, vegetation and solids layers")
	_check(level.layers.Terrain is TileMapLayer and level.layers.Paths is TileMapLayer, "terrain and paths use native TileMapLayer")
	_check(level.layers.Terrain.tile_set.tile_size == Vector2i(16, 16), "map tiles use the approved 16x16 scale")
	var nearest_layers := true
	for layer_name in ["Terrain", "Paths", "Decoration", "Vegetation", "Solids"]:
		nearest_layers = nearest_layers and (level.layers[layer_name] as TileMapLayer).texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST
	_check(nearest_layers, "all native map layers preserve nearest filtering")
	_check(level.layers.Vegetation.y_sort_enabled and level.y_sort_enabled and player.sprite.position.y == -10 and player.camera.offset.y == -10, "profile offsets keep the player's foot as Y-sort origin")
	_check(not transition.has_overlapping_bodies() and int(manager.get("transition_count")) == 0, "arrival spawn does not trigger an involuntary transition")
	var grass_source := level.layers.Terrain.tile_set.get_source(0) as TileSetAtlasSource
	_check(grass_source.texture == level.art_profile.grass_tileset and grass_source.texture_region_size == Vector2i(16, 16), "grass atlas uses inspected Tiny Farm 16px cells")
	_check(grass_source.has_tile(level.art_profile.grass_tile) and _region_is_fully_opaque(grass_source.texture, Rect2(Vector2(level.art_profile.grass_tile * 16), Vector2(16, 16))), "selected grass tile is a complete opaque green texture region")
	_check(grass_source.texture.get_size() == Vector2(192, 64) and _region_has_green_pixels(grass_source.texture, Rect2(Vector2(144, 32), Vector2(16, 16))), "grass uses the exact ground tile from the 192x64 spring sheet")
	var path_source := level.layers.Paths.tile_set.get_source(1) as TileSetAtlasSource
	_check(path_source.texture == level.art_profile.road_tileset and path_source.texture_region_size == Vector2i(16, 16), "path layer uses the separate 16px road atlas")
	var road_regions_valid := true
	for road_cell in DemoMap.ROAD_CELLS:
		road_regions_valid = road_regions_valid and path_source.has_tile(road_cell) and _region_has_opaque_pixels(path_source.texture, Rect2(Vector2(road_cell * 16), Vector2(16, 16)))
	_check(road_regions_valid and path_source.texture.get_size() == Vector2(80, 64), "selected road cells are within the inspected 80x64 sprite sheet")
	var used_paths_valid := true
	for path_cell in level.layers.Paths.get_used_cells():
		used_paths_valid = used_paths_valid and level.layers.Paths.get_cell_source_id(path_cell) == 1 and level.layers.Paths.get_cell_atlas_coords(path_cell) in DemoMap.ROAD_CELLS
	_check(used_paths_valid, "every placed path cell references a measured road atlas region")
	_check(level.layers.Paths.get_used_cells().size() >= 50, "the road atlas fills a continuous visible path")
	var missing_ground := 0
	for y in level.map_size_tiles.y:
		for x in level.map_size_tiles.x:
			var cell := Vector2i(x, y)
			var atlas_cell: Vector2i = level.layers.Terrain.get_cell_atlas_coords(cell)
			if level.layers.Terrain.get_cell_source_id(cell) != 0 or atlas_cell != level.art_profile.grass_tile:
				missing_ground += 1
	_check(missing_ground == 0 and level.layers.Terrain.get_used_cells().size() >= level.map_size_tiles.x * level.map_size_tiles.y, "every playable map cell has a valid grass tile")
	_check(level.layers.Terrain.get_cell_source_id(Vector2i(-1, 0)) == 0, "grass padding covers the camera view beyond map limits")
	var tree := level.get_node("Tree_8_7") as Sprite2D
	var sapling := level.get_node("Tree_12_14") as Sprite2D
	_check(tree != null and tree.texture == level.art_profile.maple_tree_sheet and tree.region_rect == Rect2(96, 0, 32, 48), "mature tree uses its complete measured region from Maple Tree.png")
	_check(sapling != null and sapling.region_rect == Rect2(64, 0, 32, 48), "small tree uses a separate complete region from the same object sheet")
	_check(tree.region_rect.end.x <= tree.texture.get_width() and tree.region_rect.end.y <= tree.texture.get_height() and sapling.region_rect.end.x <= sapling.texture.get_width() and sapling.region_rect.end.y <= sapling.texture.get_height(), "complete tree regions stay within the original texture bounds")
	_check(_region_has_opaque_pixels(tree.texture, tree.region_rect) and _region_has_opaque_pixels(sapling.texture, sapling.region_rect), "selected tree regions contain visible pixels")
	_check(tree.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST and sapling.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "large object sprites retain nearest filtering")
	var road_variations: Dictionary = {}
	for path_cell in level.layers.Paths.get_used_cells():
		road_variations[level.layers.Paths.get_cell_atlas_coords(path_cell)] = true
	_check(road_variations.size() > 1 and level.layers.Paths.get_cell_source_id(Vector2i(34, 12)) == 1, "curving stone path varies its tiles and reaches the exit passage")
	_check(_path_connected(level.layers.Paths, Vector2i(4, 5), Vector2i(34, 12)), "clearing trail remains continuous from the spawn to its exit")
	var solid_obstacle := level.get_node("SolidObstacle") as StaticBody2D
	_check(solid_obstacle.get_node("ObstacleTree") is Sprite2D and (solid_obstacle.get_node("ObstacleTree") as Sprite2D).texture == level.art_profile.maple_tree_sheet and solid_obstacle.get_children().filter(func(child: Node): return child is Polygon2D).is_empty() and _obstacle_tree_collision_valid(solid_obstacle), "small tree obstacle uses its visual and a single measured base collision")
	var trunk := level.get_node("TreeTrunk_8_7") as StaticBody2D
	var trunk_shape := trunk.get_node("TrunkCollision").shape as RectangleShape2D
	var tree_collisions_valid := _tree_collision_layout_valid(level)
	_check(trunk_shape.size == Vector2(11, 3) and trunk.position.y == 160 and tree_collisions_valid, "all solid tree hitboxes are 11x3 px with the left edge trimmed by one pixel")
	_check(level.get_node_or_null("TreeTrunk_12_14") is StaticBody2D, "small tree instance also has a base collision")
	_check(level.find_children("*", "StaticBody2D", true, false).filter(func(node: Node): return node.is_in_group("map_bounds")).size() >= 4, "solid map boundaries surround the scene with a passage gap")
	_check(level.get_children().filter(func(child: Node): return child is StaticBody2D and child.name == "SolidObstacle").size() > 0, "test map contains solid obstacles")
	var grove_preview := SECOND.instantiate() as DemoMap
	root.add_child(grove_preview)
	await process_frame
	var grove_tree_count := grove_preview.find_children("Tree_*", "Sprite2D", true, false).size()
	var clearing_tree_count := level.find_children("Tree_*", "Sprite2D", true, false).size()
	var grove_collisions_valid := _tree_collision_layout_valid(grove_preview)
	_check(grove_preview.map_id != level.map_id and grove_tree_count > clearing_tree_count and grove_preview.layers.Paths.get_used_cells().size() != level.layers.Paths.get_used_cells().size() and grove_collisions_valid, "the wooded demo is distinct and all its tree trunks use the refined base hitbox")
	var grove_player := grove_preview.find_child("Player", true, false) as PlayerController
	_check(grove_player.camera.limit_right == 512 and grove_player.camera.limit_bottom == 320, "second demo applies its own camera bounds")
	_check(grove_preview.get_node("DemoMapIndicators/MapName").text == "MAPA 02 | BOSQUE DE TESTE" and grove_preview.get_node("DemoMapIndicators/PassageHint").text == "< RETORNO: MAPA 01", "the wooded demo labels its map and return passage")
	_check(_path_connected(grove_preview.layers.Paths, Vector2i(4, 6), Vector2i(1, 7)), "woodland trail remains continuous from its entry to the return gate")
	_check(level.get_node("DemoMapIndicators/MapName").text == "MAPA 01 | CLAREIRA" and level.get_node("DemoMapIndicators/PassageHint").text == "SAIDA > MAPA 02", "the clearing demo labels its map and next passage")
	grove_preview.free()
	player.global_position = Vector2(540, 96)
	_send_direction(player, 68, true)
	for _frame in 45:
		await physics_frame
	_send_direction(player, 68, false)
	_check(int(manager.get("transition_count")) == 0 and player.global_position.x < 560, "approaching the closed part of the east boundary cannot trigger a map change")
	player.global_position = Vector2(160, 124)
	_send_direction(player, 83, true)
	for _frame in 30:
		await physics_frame
	_send_direction(player, 83, false)
	_check(player.global_position.y < 176, "player is blocked by the tree trunk while its canopy remains walkable")
	_check(player.camera.limit_right == 576 and player.camera.limit_bottom == 384, "first map applies its own camera limits")
	_check(level.world_spawn(&"from_second") == Vector2(504, 312), "named return entry resolves to the tree/player foot-grid position")
	_check(transition.target_scene_path.ends_with("test_level_second.tscn") and transition.target_entry == &"from_first", "exit specifies target map and arrival point")
	player.set_facing_from_direction(Vector2.UP)
	player.adjust_camera_zoom(1)
	var retained_zoom := player.camera.zoom
	var retained_camera := player.camera
	player.global_position = Vector2(540, 208)
	_send_direction(player, 68, true)
	for _frame in 60:
		await physics_frame
		var active_map := current_scene as WorldMap
		if active_map != null and active_map.map_id == &"test_grove":
			break
	_send_direction(player, 68, false)
	await process_frame
	var second := current_scene as WorldMap
	_check(second != null and second.map_id == &"test_grove", "Area2D activates as the player crosses the right-side passage")
	_check(second.find_child("Player", true, false) == player, "same player instance persists through the transition")
	_check(player.position == second.world_spawn(&"from_first"), "player arrives at the configured destination")
	_check(player.facing_index == 2 and player.camera.zoom == retained_zoom, "transition preserves player facing and zoom")
	_check(player.camera == retained_camera and player.camera.limit_right == 512 and player.camera.limit_bottom == 320, "same camera instance receives destination-specific bounds")
	_check(int(manager.get("transition_count")) == 1, "one passage crossing produces exactly one map transition")
	var arrival_position := player.global_position
	var arrival_camera := player.camera.get_screen_center_position()
	var return_transition := second.get_node("ExitToFirst") as MapTransition
	await physics_frame
	_check(player.global_position == arrival_position and player.camera.get_screen_center_position().distance_to(arrival_camera) < 1.0, "arrival position and camera remain stable after transition")
	_check(not return_transition.has_overlapping_bodies() and int(manager.get("transition_count")) == 1, "destination spawn is clear of the return Area2D")
	_send_direction(player, 65, true)
	for _frame in 60:
		await physics_frame
		var active_map := current_scene as WorldMap
		if active_map != null and active_map.map_id == &"test_meadow":
			break
	_send_direction(player, 65, false)
	await process_frame
	var returned := current_scene as WorldMap
	_check(returned != null and returned.map_id == &"test_meadow", "left-side return passage leads back to the first map")
	_check(player.position == returned.world_spawn(&"from_second"), "return transition uses its configured arrival point")
	_check(player.camera == retained_camera and player.camera.zoom == retained_zoom and player.facing_index == 1, "return transition preserves camera, zoom and facing")
	_check(int(manager.get("transition_count")) == 2 and not bool(manager.get("_changing")), "two legitimate crossings complete without a transition loop")
	await physics_frame
	var first_exit := returned.get_node("ExitToSecond") as MapTransition
	_check(not first_exit.has_overlapping_bodies() and int(manager.get("transition_count")) == 2, "return arrival does not immediately reactivate the first exit")
	_finish()


func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)
		push_error("FAIL: " + message)


func _finish() -> void:
	# Lets the audio server release the last footstep before quitting.
	await create_timer(0.2).timeout
	if failures.is_empty():
		print("PASS: world tests (" + str(checks) + " checks)")
		quit(0)
	else:
		push_error(str(failures.size()) + " world test(s) failed")
		quit(1)


func _send_direction(player: PlayerController, keycode: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.pressed = pressed
	player._input(event)


func _region_has_opaque_pixels(texture: Texture2D, region: Rect2) -> bool:
	var image := texture.get_image()
	var rect := Rect2i(region)
	if rect.position.x < 0 or rect.position.y < 0 or rect.end.x > image.get_width() or rect.end.y > image.get_height():
		return false
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			if image.get_pixel(x, y).a > 0.0:
				return true
	return false


func _region_has_green_pixels(texture: Texture2D, region: Rect2) -> bool:
	var image := texture.get_image()
	var rect := Rect2i(region)
	if rect.position.x < 0 or rect.position.y < 0 or rect.end.x > image.get_width() or rect.end.y > image.get_height():
		return false
	var green_pixels := 0
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var color := image.get_pixel(x, y)
			if color.a < 1.0:
				return false
			if color.g > color.r * 1.15:
				green_pixels += 1
	return green_pixels > 0


func _region_is_fully_opaque(texture: Texture2D, region: Rect2) -> bool:
	var image := texture.get_image()
	var rect := Rect2i(region)
	if rect.position.x < 0 or rect.position.y < 0 or rect.end.x > image.get_width() or rect.end.y > image.get_height():
		return false
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			if image.get_pixel(x, y).a < 1.0:
				return false
	return true


func _tree_collision_layout_valid(map: WorldMap) -> bool:
	var tree_sprites := map.find_children("Tree_*", "Sprite2D", true, false)
	var tree_bodies := map.find_children("TreeTrunk_*", "StaticBody2D", true, false)
	if tree_sprites.is_empty() or tree_sprites.size() != tree_bodies.size():
		return false
	var collision_bounds: Array[Rect2] = []
	for tree_sprite in tree_sprites:
		var suffix: String = (tree_sprite as Sprite2D).name.trim_prefix("Tree_")
		var tree_body := map.get_node_or_null("TreeTrunk_" + suffix) as StaticBody2D
		if tree_body == null or tree_body.global_position != (tree_sprite as Sprite2D).global_position:
			return false
		var shapes := tree_body.get_children().filter(func(child: Node): return child is CollisionShape2D)
		if shapes.size() != 1:
			return false
		var collision := shapes[0] as CollisionShape2D
		var rectangle := collision.shape as RectangleShape2D
		if rectangle == null or tree_body.collision_layer != 1 or tree_body.collision_mask != 1:
			return false
		var effective_size := rectangle.size * collision.global_scale.abs()
		if effective_size != Vector2(11, 3) or collision.global_position != tree_body.global_position + Vector2(0.5, -4.5):
			return false
		if tree_body.global_scale != Vector2.ONE or collision.global_scale != Vector2.ONE or not is_zero_approx(collision.global_rotation):
			return false
		collision_bounds.append(Rect2(collision.global_position - effective_size * 0.5, effective_size))
	for obstacle in map.get_children().filter(func(child: Node): return child is StaticBody2D and (child as StaticBody2D).name == "SolidObstacle"):
		var solid_tree := obstacle as StaticBody2D
		if not _obstacle_tree_collision_valid(solid_tree):
			return false
		var obstacle_shape := solid_tree.get_children().filter(func(child: Node): return child is CollisionShape2D)[0] as CollisionShape2D
		var obstacle_size := (obstacle_shape.shape as RectangleShape2D).size * obstacle_shape.global_scale.abs()
		collision_bounds.append(Rect2(obstacle_shape.global_position - obstacle_size * 0.5, obstacle_size))
	for first in collision_bounds.size():
		for second in range(first + 1, collision_bounds.size()):
			if collision_bounds[first].intersects(collision_bounds[second]):
				return false
	return true


func _obstacle_tree_collision_valid(body: StaticBody2D) -> bool:
	var shapes := body.get_children().filter(func(child: Node): return child is CollisionShape2D)
	if shapes.size() != 1:
		return false
	var collision := shapes[0] as CollisionShape2D
	var rectangle := collision.shape as RectangleShape2D
	return rectangle != null and rectangle.size * collision.global_scale.abs() == Vector2(11, 3) and collision.global_position == body.global_position + Vector2(0.5, -4.5) and body.global_scale == Vector2.ONE and collision.global_scale == Vector2.ONE


func _path_connected(layer: TileMapLayer, start: Vector2i, target: Vector2i) -> bool:
	var path_cells: Dictionary = {}
	for cell in layer.get_used_cells():
		path_cells[cell] = true
	if not path_cells.has(start) or not path_cells.has(target):
		return false
	var queue: Array[Vector2i] = [start]
	var visited: Dictionary = {start: true}
	var head := 0
	while head < queue.size():
		var current := queue[head]
		head += 1
		if current == target:
			return true
		for direction in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = current + direction
			if path_cells.has(next) and not visited.has(next):
				visited[next] = true
				queue.append(next)
	return false
