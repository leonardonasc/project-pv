extends "res://tests/support.gd"
## The test dungeon: structure, walls, things to break, the lever and its gate, the
## creatures and the way back to the farm.

const DUNGEON := "res://scenes/levels/dungeon_test.tscn"
const ENTRANCE := "res://scenes/objects/buildings/mine_entrance.tscn"
const FARM := "res://scenes/levels/farm.tscn"
const RULE: DailySpawn = preload("res://resources/loot/dungeon_daily_barrels.tres")
const LEVER := "Structures/Lever"
const GATE := "Structures/Gate"
## One place in each room; the last is behind the gate.
const ROOMS := { "hall": Vector2(144, 472), "storeroom": Vector2(136, 296), "station": Vector2(440, 440), "slime cave": Vector2(392, 224), "bat cave": Vector2(616, 168), "chamber": Vector2(608, 376) }
const FINAL_ROOM := Vector2(136, 168)

var map: DungeonMap


func _play() -> void:
	await _check_structure()
	await _check_walls()
	await _check_breaking()
	await _check_lever()
	await _check_creatures()
	await _check_visit()
	_check_entrance()


func _enter() -> void:
	worlds.map_states = {}
	clock.load_state({})
	map = await _open(DUNGEON) as DungeonMap


func _check_structure() -> void:
	await _enter()
	_check(map != null and map.map_id == &"dungeon_test", "the dungeon opens with its own id")
	var broken := 0
	for layer: TileMapLayer in map.find_children("*", "TileMapLayer", true, false):
		for cell in layer.get_used_cells():
			broken += int(layer.get_cell_tile_data(cell) == null)
	_check(broken == 0, "no broken tile")
	var floor_layer := map.get_node("Ground/Floor") as TileMapLayer
	var wall_layer := map.get_node("Ground/Walls") as TileMapLayer
	var wrong := 0
	for y in map.map_size_tiles.y:
		for x in map.map_size_tiles.x:
			var cell := Vector2i(x, y)
			wrong += int((floor_layer.get_cell_source_id(cell) == -1) == (wall_layer.get_cell_source_id(cell) == -1))
	_check(wrong == 0, "every tile is either floor or wall: %d" % wrong)
	_check(map.daylight_strength < 1.0 and map.find_field() == null and not session.get_node("WeatherView").is_outside(), "no weather nor farming down here")
	_check(map.surface_at(ROOMS["hall"]) == &"dirt", "steps have a sound")
	for group: String in ["Rocks", "Props", "Pots", "Structures", "Creatures", "Barrels", "Placed"]:
		_check((map.get_node(group) as Node2D).y_sort_enabled, group + " is sorted by depth")
	var reach := DailySpawner.new(map)._reach
	for room: String in ROOMS:
		_check(reach.has(Vector2i((ROOMS[room] / 8.0).round())), "%s can be reached" % room)
	_check(not reach.has(Vector2i((FINAL_ROOM / 8.0).round())), "the last room is closed at first")
	_check_objects(reach, false)
	map.get_node(LEVER).restore_pulled()
	reach = DailySpawner.new(map)._reach
	_check(reach.has(Vector2i((FINAL_ROOM / 8.0).round())), "and open after the lever")
	_check_objects(reach, true)
	for at in DailySpawner.new(map).places(RULE):
		if map.surface_of_tile(at) != &"dirt":
			_check(false, "a daily barrel could appear off the floor")
	_check(DailySpawner.new(map).places(RULE).size() > 20, "there is room for the daily barrels")


# Nothing stands on a wall, and all that can be used is within reach.
func _check_objects(reach: Dictionary, everything: bool) -> void:
	var walls := PlacementArea.tile_bodies(map)
	var on_wall := []
	for body: StaticBody2D in map.find_children("*", "StaticBody2D", true, false):
		if body.get_parent() == map or body.get_parent().name == "Structures" and body.name != "Lever":
			continue
		var base := Selection.shape_rect(body).grow(-0.5)
		if walls.any(func(wall: Rect2) -> bool: return wall.intersects(base)):
			on_wall.append(body.name)
	_check(on_wall.is_empty(), "nothing stands inside a wall: %s" % [on_wall])
	if not everything:
		return
	var far := []
	for found: Area2D in map.find_children("*", "Harvestable", true, false) + map.find_children("*", "InteractionPoint", true, false):
		var near := Selection.shape_rect(found).grow(14)
		if not reach.keys().any(func(cell: Vector2i) -> bool: return near.has_point(Vector2(cell) * 8.0)):
			far.append(found.get_parent().name)
	_check(far.is_empty(), "everything usable can be reached: %s" % [far])


func _check_walls() -> void:
	await _enter()
	var floor_layer := map.get_node("Ground/Floor") as TileMapLayer
	for start: Vector2 in ROOMS.values():
		for key: int in [KEY_W, KEY_A, KEY_S, KEY_D]:
			# South of the hall is the way out.
			if key == KEY_S and start == ROOMS["hall"]:
				continue
			await _stand(start, DOWN)
			_key(key, true)
			# Accelerated: the player runs against whatever is there.
			Engine.time_scale = 4.0
			await _wait(80)
			Engine.time_scale = 1.0
			_key(key, false)
			var cell := floor_layer.local_to_map(player.position + Vector2(0, -2))
			_check(floor_layer.get_cell_source_id(cell) != -1, "walls hold from %s going %s" % [start, OS.get_keycode_string(key)])
	await _stand(Vector2(136, 280), UP)
	_key(KEY_W, true)
	await _wait(90)
	_key(KEY_W, false)
	_check(player.position.y > 254.0, "the closed gate holds: %s" % player.position)


func _check_breaking() -> void:
	await _enter()
	for rock: Node2D in map.get_node("Rocks").get_children():
		var harvest := rock.get_node("Harvestable") as Harvestable
		_check(harvest.kind == &"rock" and harvest.drop.id == &"stone", "%s gives stone" % rock.name)
	var covered := []
	for found: Harvestable in map.find_children("*", "Harvestable", true, false):
		var object := found.get_parent() as Node2D
		await _stand(object.position + Vector2(0, 16), UP)
		await _point_at(Selection.visual(object).get_center())
		if targeting.is_over_interface():
			covered.append(object.name)
	_check(covered.is_empty(), "nothing to break is hidden behind the interface: %s" % [covered])
	var rock := map.get_node("Rocks/RockGray03") as Node2D
	var stones := inventory.bag.count_of(&"stone")
	await _stand(rock.position + Vector2(0, 14), UP)
	_check(await _equip(&"pickaxe"), "the player has a pickaxe")
	for _blow in 5:
		if is_instance_valid(rock):
			await _use_at(Selection.visual(rock).get_center())
	await _wait(2)
	_check(not is_instance_valid(rock) and inventory.bag.count_of(&"stone") == stones + 2, "a rock breaks into stone")
	_check(map._harvested.has("Rocks/RockGray03/Harvestable"), "and the map remembers it")
	for path: String in ["Pots/PotLarge03", "Barrels/LootBarrel01"]:
		var object := map.get_node(path) as LootBarrel
		var before := _amount()
		var gives := 0
		for stack in object.loot_items():
			gives += stack.quantity
		await _stand(object.position + Vector2(0, 14), UP)
		await _equip(&"axe")
		for _blow in 2:
			if is_instance_valid(object):
				await _use_at(Selection.visual(object).get_center())
		await _wait(2)
		_check(not is_instance_valid(object) and gives > 0 and _amount() == before + gives, path + " breaks and gives what it held")
	var pot := map.get_node("Pots/PotLarge01") as DungeonPot
	var seed_before := pot.loot_seed
	await _enter()
	_check((map.get_node("Pots/PotLarge01") as DungeonPot).loot_seed == seed_before, "reloading does not change a pot")


func _check_lever() -> void:
	await _enter()
	var lever := map.get_node(LEVER) as DungeonLever
	var gate := map.get_node(GATE) as DungeonGate
	_check(not lever.is_pulled and not gate.is_open, "the gate starts closed")
	await _stand(lever.position + Vector2(0, 14), UP)
	await _interact_at(Selection.visual(lever).get_center())
	await _wait(20)
	_check(lever.is_pulled and gate.is_open, "the lever opens the gate")
	_check((hud.feed.get_node("%Notice") as Label).text == lever.notice, "and the player is told")
	_check((lever.get_node("Sprite2D") as Sprite2D).region_rect.position.x == 32.0, "it stays pulled")
	await _stand(Vector2(136, 280), UP)
	_key(KEY_W, true)
	await _wait(150)
	_key(KEY_W, false)
	_check(player.position.y < 214.0, "the player walks through: %s" % player.position)
	# The save goes through JSON.
	var state: Dictionary = JSON.parse_string(JSON.stringify(map.capture_state()))
	WorldMap.pass_day(state, &"spring")
	map = await _open(DUNGEON) as DungeonMap
	_check(not (map.get_node(GATE) as DungeonGate).is_open, "another game starts closed")
	map.restore_state(state)
	_check((map.get_node(GATE) as DungeonGate).is_open and (map.get_node(LEVER) as DungeonLever).is_pulled, "the open gate is saved")
	var chest := map.get_node("Props/GoldenChest") as StorageChest
	_check(chest.contents.count_of(&"stone") == 10, "the chest of the last room holds existing items")
	await _stand(chest.position + Vector2(0, 16), UP)
	await _point_at(Selection.visual(chest).get_center())
	_check(not targeting.is_over_interface() and player.get_node("Interactor").prompt == "Abrir baú", "and can be opened, clear of the interface")
	map.restore_state({"levers": 3})
	_check(true, "a damaged state does not break the map")


func _check_creatures() -> void:
	await _enter()
	var creatures := map.get_node("Creatures").get_children()
	_check(creatures.size() >= 6 and creatures.all(func(one: Node) -> bool: return one is CaveCreature and (one as CaveCreature).collision_layer == 0), "creatures live here and never block the way")
	var moved := {}
	var outside := {}
	var homes := creatures.map(func(one: Node2D) -> Vector2: return one.position)
	Engine.time_scale = 5.0
	for _step in 100:
		await _wait(6)
		for index in creatures.size():
			var one := creatures[index] as CaveCreature
			if one.position.distance_to(homes[index]) > 6.0:
				moved[one.name] = true
			if map.surface_of_tile(one.position).is_empty() or one.position.distance_to(homes[index]) > one.roam_radius + 8.0:
				outside[one.name] = true
	Engine.time_scale = 1.0
	_check(moved.size() == creatures.size(), "all of them wander: %s" % [moved.keys()])
	_check(outside.is_empty(), "none leaves the floor: %s" % [outside.keys()])
	_check(energy.current == energy.maximum or energy.current > 0.0, "and they do nothing to the player")


func _check_visit() -> void:
	var exit := map.get_node("Passages/FarmPassage") as MapTransition
	_check(exit.target_scene_path == FARM and exit.target_map_id == &"farm" and exit.target_entry == &"from_dungeon", "the way out leads to the farm")
	for entry: String in ["Start", "FromFarm"]:
		var at := (map.get_node("EntryPoints/" + entry) as EntryPoint).position
		_check(not map.surface_of_tile(at).is_empty() and not Selection.shape_rect(exit).grow(8).has_point(at), entry + " is on the floor and clear of the exit")
	await _launch()
	await worlds.request_map_change(DUNGEON, &"from_farm", player)
	map = current_scene as DungeonMap
	_check(map != null and player.position == Vector2(152, 544), "the player arrives by the entrance")
	(map.get_node(LEVER) as DungeonLever).restore_pulled()
	_key(KEY_S, true)
	for _i in 300:
		await physics_frame
		if (current_scene as WorldMap).map_id == &"farm" and not worlds.is_changing_map():
			break
	_key(KEY_S, false)
	_check((current_scene as WorldMap).map_id == &"farm", "walking out leads to the farm")
	await worlds.request_map_change(DUNGEON, &"from_farm", player)
	_check((current_scene.get_node(GATE) as DungeonGate).is_open, "the gate is still open on the way back")


func _check_entrance() -> void:
	var entrance := (load(ENTRANCE) as PackedScene).instantiate() as StaticBody2D
	_check((entrance.get_node("DoorMarker") as Marker2D).position == Vector2(0, 12), "the entrance has its door marker")
	var left := entrance.get_node("DoorwayLeft") as CollisionShape2D
	var right := entrance.get_node("DoorwayRight") as CollisionShape2D
	var gap := (right.transform * right.shape.get_rect()).position.x - (left.transform * left.shape.get_rect()).end.x
	_check(is_equal_approx(gap, 24.0), "with a doorway of 24 pixels")
	entrance.free()


func _amount() -> int:
	var total := 0
	for index in inventory.bag.capacity:
		var stack := inventory.bag.stack_at(index)
		if stack != null:
			total += stack.quantity
	return total
