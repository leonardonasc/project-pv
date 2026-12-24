extends "res://tests/support.gd"
## The regions beyond the farm: structure, connections, reachable places and what each
## map keeps while the player is elsewhere.

const LEVELS := "res://scenes/levels/%s.tscn"
const OUTDOORS := ["rural_path", "village", "wild_fields"]
const ALL := ["farm", "dungeon_test", "rural_path", "village", "wild_fields", "seed_shop_interior", "general_store_interior", "farmhouse_interior", "village_house_a_interior", "village_house_b_interior", "village_house_c_interior", "village_house_d_interior", "village_house_e_interior"]


func _play() -> void:
	worlds.closed_maps.clear()
	_check_connections()
	for level: String in OUTDOORS:
		await _check_map(level)
	await _check_tall_grass()
	await _check_persistence()


func _check_connections() -> void:
	var maps := {}
	for level: String in ALL:
		maps[LEVELS % level] = (load(LEVELS % level) as PackedScene).instantiate()
	var ids := maps.values().map(func(map: WorldMap) -> StringName: return map.map_id)
	_check(ids.all(func(id: StringName) -> bool: return ids.count(id) == 1), "every map has its own id")
	var links := {}
	for path: String in maps:
		for door: MapTransition in maps[path].get_node("Passages").get_children():
			var target: WorldMap = maps.get(door.target_scene_path)
			_check(target != null and target.map_id == door.target_map_id and target.has_node("EntryPoints/" + String(door.target_entry).to_pascal_case()), "%s/%s leads to an existing place" % [maps[path].map_id, door.name])
			if target != null:
				links.get_or_add(maps[path].map_id, []).append(target.map_id)
	for from: StringName in links:
		for to: StringName in links[from]:
			_check(from in links[to], "%s and %s are connected both ways" % [from, to])
	_check(&"wild_fields" not in links[&"village"], "the village has no direct way to the fields")
	for map: WorldMap in maps.values():
		map.free()


func _check_map(level: String) -> void:
	var map := await _open(LEVELS % level)
	var gaps := 0
	for layer: TileMapLayer in map.find_children("*", "TileMapLayer", true, false):
		for cell in layer.get_used_cells():
			gaps += int(layer.get_cell_tile_data(cell) == null)
	for y in map.map_size_tiles.y:
		for x in map.map_size_tiles.x:
			gaps += int(map.get_node("Ground/Soil").get_cell_source_id(Vector2i(x, y)) == -1)
	_check(gaps == 0, level + " has ground everywhere and no broken tile")
	for container: String in ["Trees", "Bushes", "Rocks", "Props"]:
		var group := map.get_node(container)
		_check(group.y_sort_enabled and group.get_children().all(func(node: Node) -> bool: return not node.scene_file_path.is_empty()), "%s: %s holds only reusable scenes" % [level, container])
	_check(map.find_children("*", "", true, true).all(func(node: Node) -> bool: return node.owner == null or not String(node.name).contains("@")), level + " has no auto-generated name")
	var reach := DailySpawner.new(map)._reach
	for point: EntryPoint in map.get_node("EntryPoints").get_children():
		_check(reach.has(Vector2i((point.position / 8.0).round())), "%s: %s can be reached" % [level, point.name])
		var inside: Array = map.get_node("Passages").get_children().filter(func(door: MapTransition) -> bool: return Selection.shape_rect(door).grow(8).has_point(point.position))
		_check(inside.is_empty(), "%s: %s is clear of every passage" % [level, point.name])
	for door: MapTransition in map.get_node("Passages").get_children():
		var area := Selection.shape_rect(door).grow_individual(6, 0, 6, 4)
		_check(reach.keys().any(func(cell: Vector2i) -> bool: return area.has_point(Vector2(cell) * 8.0)), "%s: %s can be walked into" % [level, door.name])
	var unreachable := []
	for found: Harvestable in map.find_children("*", "Harvestable", true, false):
		var near := Selection.shape_rect(found).grow(14)
		if not reach.keys().any(func(cell: Vector2i) -> bool: return near.has_point(Vector2(cell) * 8.0)):
			unreachable.append(found.get_parent().name)
	_check(unreachable.is_empty(), "%s: everything collectable can be reached %s" % [level, unreachable])
	# Leaning on each border for a while never leaves the map.
	var limits := Rect2(Vector2.ZERO, map.map_size_tiles * 16)
	for step: Array in [[KEY_W, Vector2(limits.size.x * 0.25, 60)], [KEY_S, Vector2(limits.size.x * 0.25, limits.size.y - 40)], [KEY_D, Vector2(limits.size.x - 40, limits.size.y * 0.8)]]:
		await _stand(step[1], DOWN)
		_key(step[0], true)
		await _wait(40)
		_key(step[0], false)
		_check(limits.has_point(player.position), level + " is closed")


func _check_tall_grass() -> void:
	var map := await _open(LEVELS % "wild_fields")
	var zones := map.get_node("TallGrass").get_children()
	var ids := zones.map(func(zone: TallGrass) -> StringName: return zone.zone_id)
	_check(zones.size() >= 3 and ids.all(func(id: StringName) -> bool: return not id.is_empty() and ids.count(id) == 1), "each tall grass zone has its own id")
	var events := []
	var zone := zones[0] as TallGrass
	zone.player_entered.connect(func(from: TallGrass) -> void: events.append(["in", from.zone_id]))
	zone.player_left.connect(func(from: TallGrass) -> void: events.append(["out", from.zone_id]))
	await _stand(zone.area().get_center(), DOWN)
	await _wait(4)
	await _stand(zone.area().position - Vector2(40, 0), DOWN)
	await _wait(4)
	_check(events == [["in", zone.zone_id], ["out", zone.zone_id]], "a zone tells when the player walks in and out")
	_check(map.get_node("Placed").get_child_count() == 0 or map.get_node("Placed").get_children().all(func(object: Node) -> bool: return object is LootBarrel), "nothing but the daily barrels appears by itself")


func _go(scene: String, entry: StringName) -> void:
	worlds.request_map_change(LEVELS % scene, entry, player)
	while worlds.is_changing_map():
		await process_frame
	await _wait(2)


func _check_persistence() -> void:
	await _launch()
	await _go("wild_fields", &"from_farm")
	var map := current_scene as WorldMap
	var rock := map.find_children("RockSmall*", "", true, false)[0] as Node2D
	var path := String(map.get_path_to(rock.get_node("Harvestable")))
	map.record_harvest(rock.get_node("Harvestable"))
	(rock.get_node("Harvestable") as Harvestable).remove_from_map()
	inventory.bag.add(_item(&"lamp"), 1)
	var barrel := (load("res://resources/items/decorations/crate_small.tres") as DecorationData).create()
	FurnitureState.put_new(map, barrel, Vector2(200, 400))
	var uid := barrel.uid
	energy.set_current(41.0)
	session.wallet.load_state(77)
	inventory.select(3)
	clock.minutes = 700.0
	var bag := JSON.stringify(inventory.bag.to_data())
	await _go("rural_path", &"from_wild_fields")
	await _go("village", &"from_rural_path")
	_check(energy.current == 41.0 and session.wallet.balance == 77 and inventory.selected_index == 3 and JSON.stringify(inventory.bag.to_data()) == bag and clock.minutes >= 700.0 and clock.minutes < 760.0, "energy, money, bag, selection and time cross the maps")
	_check(not clock.is_paused(), "time runs in the village")
	await _go("wild_fields", &"from_rural_path")
	map = current_scene
	_check(FurnitureState.find(map, uid) != null and map.get_node_or_null(path) == null or map._harvested.has(path), "the fields keep what was taken and placed")
	var active := FurnitureState.pieces_of(map).filter(func(piece: Movable) -> bool: return piece.item.id == &"loot_barrel").size()
	_check(active <= map.daily_spawns[0].max_active, "barrels respect the limit of the region")
	# Days go by at home, with the fields unvisited.
	for _day in 5:
		session.end_day(player)
		while session.is_ending_day() or worlds.is_changing_map():
			await process_frame
	_check((current_scene as WorldMap).map_id == &"farmhouse" and energy.current == 100.0, "sleeping far from home wakes up at home")
	await _go("wild_fields", &"from_farm")
	map = current_scene
	_check(map.get_node_or_null(path) != null and not map._harvested.has(path), "a rock grows back while nobody is there")
	_check(FurnitureState.find(map, uid) != null and _repeated().is_empty(), "the placed object is still there, once")
	active = FurnitureState.pieces_of(map).filter(func(piece: Movable) -> bool: return piece.item.id == &"loot_barrel").size()
	_check(active >= 1 and active <= map.daily_spawns[0].max_active, "new barrels came with the days, within the limit")
	await _launch()
	await _go("wild_fields", &"from_farm")
	_check(FurnitureState.find(current_scene, uid) != null and session.wallet.balance == 77, "everything is still there after closing the game")
