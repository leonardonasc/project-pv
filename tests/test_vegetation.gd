extends "res://tests/support.gd"
## The plants of the Pocket Creature Tamer pack on the outdoor maps: where they stand,
## what blocks the way and how they follow the seasons.

const LEVELS := "res://scenes/levels/%s.tscn"
const SIZES := {"farm": Vector2i(60, 30), "village": Vector2i(60, 42), "rural_path": Vector2i(58, 34), "wild_fields": Vector2i(68, 48)}
const FLAT: Array[String] = ["Flowers", "GrassTufts"]
const BUSH := "res://scenes/objects/nature/bush_tamer.tscn"


func _play() -> void:
	worlds.closed_maps.clear()
	for level: String in SIZES:
		await _check_map(level)
	await _check_collision()
	await _check_seasons()


func _check_map(level: String) -> void:
	var map := await _open(LEVELS % level)
	_check(map.map_size_tiles == SIZES[level], level + " keeps its size")
	var bushes := _bushes(map)
	var flat := _flat(map)
	_check(bushes.size() >= 8 and flat.size() >= 50, "%s has its plants (%d bushes, %d flat)" % [level, bushes.size(), flat.size()])
	for group in FLAT:
		var parent := map.get_node(group) as Node2D
		_check(parent.z_index < 0 and parent.z_index > map.get_node("Ground").z_index and not parent.y_sort_enabled, "%s: %s lie on the ground, under everyone" % [level, group])
	var misplaced := []
	var solids := _solids(map)
	for plant: Node2D in bushes + flat:
		var area := Selection.visual(plant)
		if not _is_plain_grass(map, area) or solids.any(func(solid: Rect2) -> bool: return solid.intersects(area)):
			misplaced.append(plant.name)
	_check(misplaced.is_empty(), "%s: every plant is on free grass, off farmland, paths and water %s" % [level, misplaced])
	var on_exit := []
	for plant: Node2D in bushes + flat:
		var area := Selection.visual(plant)
		for door: Node in map.get_node("Passages").get_children():
			if Selection.shape_rect(door).grow(32).intersects(area):
				on_exit.append(plant.name)
		for entry: Node2D in map.get_node("EntryPoints").get_children():
			if area.grow(32).has_point(entry.position):
				on_exit.append(plant.name)
	_check(on_exit.is_empty(), "%s: doors, exits and arrival points are clear %s" % [level, on_exit])
	var every := map.get_node("Bushes").get_children().filter(_is_bush)
	var hollow := every.filter(func(bush: Node) -> bool: return not (bush is StaticBody2D and bush.has_node("CollisionShape2D")) or Selection.shape_rect(bush).size.x >= Selection.visual(bush).size.x)
	_check(every.size() >= bushes.size() and hollow.is_empty(), "%s: all %d bushes have a base narrower than their drawing %s" % [level, every.size(), hollow])
	_check_ways(map, level, every)


# With and without the bushes, the player can walk to the same places.
func _check_ways(map: WorldMap, level: String, bushes: Array) -> void:
	var reach := DailySpawner.new(map)._reach
	for entry: Node2D in map.get_node("EntryPoints").get_children():
		_check(reach.has(Vector2i((entry.position / 8.0).round())), "%s: %s can be reached" % [level, entry.name])
	for door: Node in map.get_node("Passages").get_children():
		var area := Selection.shape_rect(door).grow_individual(6, 0, 6, 10)
		_check(reach.keys().any(func(cell: Vector2i) -> bool: return area.has_point(Vector2(cell) * 8.0)), "%s: %s can be walked into" % [level, door.name])
	var bases := bushes.map(func(bush: Node) -> Rect2: return Selection.shape_rect(bush).grow_individual(6, 0, 6, 4))
	for bush: Node in bushes:
		bush.get_node("CollisionShape2D").disabled = true
	var open := DailySpawner.new(map)._reach
	var cut_off := open.keys().filter(func(cell: Vector2i) -> bool: return not reach.has(cell) and not bases.any(func(base: Rect2) -> bool: return base.has_point(Vector2(cell) * 8.0)))
	_check(cut_off.is_empty(), "%s: no bush closes a way %s" % [level, cut_off])


func _check_collision() -> void:
	var map := await _open(LEVELS % "farm")
	var bush := _bushes(map)[0] as Node2D
	await _stand(bush.position + Vector2(0, 14), UP)
	await _walk_up(60)
	_check(player.position.y > bush.position.y - 2.0, "a bush blocks the player")
	var blocking := []
	for plant: Node in _flat(map):
		blocking.append_array(plant.find_children("*", "CollisionObject2D", true, false))
	_check(blocking.is_empty(), "flowers and tufts have no body")
	# A flower with open grass around it.
	var reach := DailySpawner.new(map)._reach
	for flower: Node2D in map.get_node("Flowers").get_children():
		var cell := Vector2i((flower.position / 8.0).round())
		if range(-3, 4).all(func(step: int) -> bool: return reach.has(cell + Vector2i(0, step))):
			await _stand(flower.position + Vector2(0, 14), UP)
			await _walk_up(45)
			_check(player.position.y < flower.position.y - 4.0, "the player walks over flowers")
			return
	_check(false, "there is a flower in the open")


func _check_seasons() -> void:
	var map := await _open(LEVELS % "farm")
	var look := session.season_look as SeasonLook
	var plants := [_bushes(map)[0], map.get_node("Flowers").get_child(0), map.get_node("GrassTufts").get_child(0)]
	var first := clock.day
	for index in 4:
		clock.day = 1 + index * clock.settings.days_per_season
		look.apply(map)
		var season := clock.season()
		_check(plants.all(func(plant: Node) -> bool: return (plant.get_node("Sprite2D").material != null) == (season.foliage != null)), "plants wear the colors of %s" % season.id)
	clock.day = first
	look.apply(map)


func _walk_up(frames: int) -> void:
	_key(KEY_W, true)
	await _wait(frames)
	_key(KEY_W, false)
	await _wait(2)


func _is_bush(node: Node) -> bool:
	return node.scene_file_path.begins_with("res://scenes/objects/nature/bush_")


func _bushes(map: WorldMap) -> Array:
	return map.get_node("Bushes").get_children().filter(func(node: Node) -> bool: return node.scene_file_path == BUSH)


func _flat(map: WorldMap) -> Array:
	return map.get_node("Flowers").get_children() + map.get_node("GrassTufts").get_children()


# Everything solid that is not one of these bushes.
func _solids(map: WorldMap) -> Array[Rect2]:
	var found := PlacementArea.tile_bodies(map)
	for shape: CollisionShape2D in map.find_children("*", "CollisionShape2D", true, false):
		var body := shape.get_parent()
		if body is StaticBody2D and not body.is_in_group(&"map_bounds") and not _is_bush(body):
			found.append(shape.global_transform * shape.shape.get_rect())
	return found


func _is_plain_grass(map: WorldMap, area: Rect2) -> bool:
	var field := map.find_field()
	for corner: Vector2 in [Vector2.ZERO, Vector2(1, 0), Vector2(0, 1), Vector2.ONE, Vector2(0.5, 0.5)]:
		var at := area.grow(-0.1).position + area.grow(-0.1).size * corner
		if map.surface_of_tile(at) != &"grass" or map.get_node("Ground/Water").get_cell_source_id(Vector2i((at / 16).floor())) != -1:
			return false
		if field != null and field.is_farmland(at):
			return false
	return true
