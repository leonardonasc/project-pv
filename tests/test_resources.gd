extends "res://tests/support.gd"
## Rocks, trees, stumps, logs and branches: what breaks, with what and for how much.

const WOOD := {"Trees/MapleLarge03": [6, 5], "Trees/MapleSmall04": [4, 3], "Props/StumpA": [3, 2], "Props/StumpB": [3, 2], "Props/MapleStump01": [2, 1], "Props/MapleStump02": [2, 1], "Props/LogA01": [2, 2], "Props/LogA02": [2, 2], "Props/LogB": [1, 1], "Props/LogC": [1, 1]}

## Across the river or behind the forest edge.
const FAR_TREES := [&"MapleLarge06", &"MapleLarge07", &"MapleSmall06", &"MapleSmall07"]

var refusals: Array[String] = []


func _play() -> void:
	await _check_rules()
	var farm := await _open("res://scenes/levels/farm.tscn")
	tools.use_refused.connect(func(reason: String) -> void: refusals.append(reason))
	_check_farm(farm)
	await _check_rocks(farm)
	await _check_wood(farm)
	await _check_house()
	await _check_leftover_stump()
	await _check_test_pickaxe()


func _check_rules() -> void:
	var target := (load("res://scenes/objects/harvestable/rock_large.tscn") as PackedScene).instantiate() as Harvestable
	var basic := _item(&"pickaxe") as ToolData
	var iron := _item(&"pickaxe_iron") as ToolData
	var bag := Inventory.new(4)
	_check(iron.tier > basic.tier and iron.power > basic.power and iron.max_stack == 1, "the iron pickaxe is a higher tier")
	_check(not target.refusal(basic, bag).is_empty() and target.refusal(iron, bag).is_empty(), "the minimum tier decides who can break it")
	_check(target.blows_needed(iron) == 3 and target.blows_needed(basic) == 6, "blows follow resistance and power")
	target.fixed_blows = 4
	_check(target.blows_needed(iron) == 4, "or a fixed number")
	target.free()
	_check(ToolData.Tier.values().all(func(tier: int) -> bool: return ToolData.TIER_NAMES.has(tier)), "every tier has a name")
	await process_frame


func _check_farm(farm: WorldMap) -> void:
	for rock in farm.get_node("Rocks").get_children():
		var harvestable := rock.get_node_or_null("Harvestable") as Harvestable
		var large := rock.name.begins_with("RockLarge")
		_check(harvestable != null and harvestable.kind == &"rock" and harvestable.minimum_tier == (ToolData.Tier.IRON if large else ToolData.Tier.BASIC), "%s breaks with the right pickaxe" % rock.name)
	var trees := []
	var others := []
	for path: String in WOOD:
		var harvestable := farm.get_node(path + "/Harvestable") as Harvestable
		_check(harvestable.kind == &"tree" and [harvestable.durability, harvestable.drop_quantity] == WOOD[path] and harvestable.regrow_days == 7, "%s gives wood in proportion to its size" % path)
		(trees if path.begins_with("Trees") else others).append(harvestable.drop_quantity)
	_check(trees.min() > others.max(), "trees give more than stumps, logs and branches")
	for prop in ["BarrelGroup", "BarrelOpen", "CrateBroken"]:
		_check(not farm.has_node("Props/%s/Harvestable" % prop), "%s is only decoration" % prop)
	var zone := farm.get_node("Field/Zones/CropArea") as CollisionShape2D
	var crops := zone.global_transform * zone.shape.get_rect()
	var reach := _reachable(farm)
	for found: Harvestable in farm.find_children("*", "Harvestable", true, false):
		_check(not crops.intersects(found.base()), "%s does not grow back over farmland" % found.get_parent().name)
		_check(found.get_parent().name in FAR_TREES or _can_be_used_from(found, reach), "%s can be reached" % found.get_parent().name)
	_check_trees(farm, reach)


# One rule per kind of tree, so equal trees never behave differently: maples and the
# blossom are wood; the big round ones are the forest edge.
func _check_trees(farm: WorldMap, reach: Dictionary) -> void:
	for tree: Node2D in farm.get_node("Trees").get_children():
		var edge := tree.name.begins_with("TreeDark") or tree.name.begins_with("TreeLight")
		_check(tree.has_node("Harvestable") != edge, "%s follows the rule of its kind" % tree.name)
	var sapling := farm.get_node("Trees/MapleSapling01/Harvestable") as Harvestable
	_check(sapling.durability == 1 and sapling.drop_quantity == 1, "a sapling gives the least wood")
	_check(not reach.is_empty(), "the farm is walkable")


func _visible_point(found: Harvestable) -> Vector2:
	var area := Selection.visual(found.get_parent())
	for y in range(int(area.end.y) - 2, int(area.position.y), -1):
		var point := Vector2(area.get_center().x, y + 0.5)
		if found.is_pointed_at(point):
			return point
	return area.get_center()


func _check_rocks(farm: WorldMap) -> void:
	inventory.bag.add(_item(&"pickaxe_iron"), 1)
	var large := farm.get_node("Rocks/RockLargeC") as Node2D
	var at := large.position + Vector2(0, -6)
	await _stand(large.position + Vector2(0, 6), UP)
	await _equip(&"pickaxe")
	var before := energy.current
	_check(not await _use_at(at) and is_instance_valid(large) and energy.current == before, "the basic pickaxe cannot break a large rock and costs nothing")
	_check(refusals.size() == 1 and refusals[0].contains("de ferro") and (hud.feed.get_node("%Notice") as Label).text == refusals[0], "the player is told which tier is needed")
	await _equip(&"pickaxe_iron")
	for _i in 2:
		await _use_at(at)
	_check(is_instance_valid(large), "it resists two blows of iron")
	await _use_at(at)
	await _wait(2)
	_check(not is_instance_valid(large) and inventory.bag.count_of(&"stone") == 5 and energy.current == before - 3.0, "and gives way at the third")


func _check_wood(farm: WorldMap) -> void:
	await _equip(&"axe")
	for path in ["Props/StumpA", "Props/MapleStump01", "Props/LogA01", "Props/LogB", "Trees/MapleLarge03"]:
		var object := farm.get_node(path) as Node2D
		var at := object.position + Vector2(0, -5)
		var wood := inventory.bag.count_of(&"wood")
		await _stand(object.position + Vector2(0, 6), UP)
		var blows := 0
		while is_instance_valid(object) and blows < 10:
			if not await _use_at(at):
				break
			blows += 1
			await _wait(2)
		_check([blows, inventory.bag.count_of(&"wood") - wood] == WOOD[path], "%s: %d blows, %d wood" % [path, blows, inventory.bag.count_of(&"wood") - wood])


func _check_house() -> void:
	var house := await _open("res://scenes/levels/farmhouse_interior.tscn")
	_check(house.find_children("*", "Harvestable", true, false).is_empty(), "firewood and furniture in the house are decoration")


# What a felled tree leaves is collectable, is remembered, and goes when the tree returns.
func _check_leftover_stump() -> void:
	await _launch()
	await _go("farm", &"from_house")
	await _equip(&"axe")
	var at := (current_scene.get_node("Trees/MapleSmall03") as Node2D).position
	await _stand(at + Vector2(0, 5), UP)
	for _i in 4:
		await _use_at(at + Vector2(0, -4))
	await _wait(2)
	var stump := "Trees/MapleSmall03Rest"
	_check(current_scene.has_node(stump) and not current_scene.has_node("Trees/MapleSmall03"), "the tree leaves a stump")
	for _i in 2:
		await _use_at(at + Vector2(0, -4))
	await _wait(2)
	_check(not current_scene.has_node(stump) and inventory.bag.count_of(&"wood") == 4, "which the axe removes")
	for day in range(1, 8):
		await session.end_day(player)
		if day == 2:
			await _launch()
		await _go("farm", &"from_house")
		if day in [1, 2, 6]:
			_check(not current_scene.has_node(stump) and not current_scene.has_node("Trees/MapleSmall03"), "neither is back on day %d" % day)
	_check(current_scene.has_node("Trees/MapleSmall03") and not current_scene.has_node(stump), "the tree returns whole, without a second stump")


func _check_test_pickaxe() -> void:
	_check(inventory.bag.count_of(&"pickaxe_iron") == 1, "debug builds hand out one iron pickaxe, and only one")
	inventory.bag.remove(&"pickaxe_iron", 1)
	worlds.map_states["farmhouse"].chests["house_chest"] = [{"id": "pickaxe_iron", "quantity": 1}]
	session._give_test_items(player)
	_check(inventory.bag.count_of(&"pickaxe_iron") == 0, "not when it is stored in a chest")


func _go(map: String, entry: StringName) -> void:
	worlds.request_map_change("res://scenes/levels/%s.tscn" % map, entry, player)
	await worlds.map_change_finished
	await _wait(2)


func _can_be_used_from(found: Harvestable, reach: Dictionary) -> bool:
	var home := player.position
	var result := false
	for cell: Vector2i in reach:
		var at := Vector2(cell * 4)
		if at.distance_to(found.global_position) < 40.0:
			player.position = at
			if targeting.aim_at_harvestable(_visible_point(found), 1, found.kind).is_reachable():
				result = true
				break
	player.position = home
	return result


func _reachable(map: WorldMap) -> Dictionary:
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
