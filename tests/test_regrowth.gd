extends "res://tests/support.gd"

const TREE := "Trees/MapleSmall03"
const ROCK := "Rocks/RockSmallA02"
const BUSH := "Bushes/BushLightLow02"


func _play() -> void:
	await _launch()
	await _go("farm", &"from_house")
	for spec in [[TREE, KEY_3, 5], [ROCK, KEY_4, 6], [BUSH, KEY_5, 8]]:
		await _collect(spec[0], spec[1], spec[2])
	_check(_present() == [false, false, false], "all three are collected")
	var wood := inventory.bag.count_of(&"wood")
	var siblings := current_scene.get_node("Trees").get_child_count()
	var expected := {2: [false, false, false], 3: [false, false, true], 4: [false, false, true], 5: [false, true, true], 6: [false, true, true], 7: [true, true, true]}
	for day in range(1, 8):
		await session.end_day(player)
		if day == 4:
			# The countdown survives closing the game.
			await _launch()
		await _go("farm", &"from_house")
		if expected.has(day):
			_check(_present() == expected[day], "after %d days: %s" % [day, _present()])
	_check(current_scene.get_node("Trees").get_child_count() == siblings, "the regrown tree replaces its stump")
	_check(inventory.bag.count_of(&"wood") == wood, "regrowth gives nothing by itself")
	await _collect(TREE, KEY_3, 5)
	_check(inventory.bag.count_of(&"wood") == wood + 3, "a regrown tree can be felled again")
	await session.end_day(player)
	await _go("farm", &"from_house")
	_check(_present() == [false, true, true], "and starts a new countdown")

	# Saves from before regrowth have no ages; 0 days means never.
	var state := {"harvested": [TREE]}
	WorldMap.pass_day(state, &"spring")
	_check(state.harvest_ages[TREE] == 1, "older saves start counting")
	var never := Harvestable.new()
	_check(not never.has_regrown(1000), "without a period it never returns")
	never.free()
	var field := (current_scene as WorldMap).find_field()
	var overlap := current_scene.find_children("*", "Harvestable", true, false).filter(func(node: Node2D) -> bool: return field.can_till(Vector2i(node.global_position / 16)))
	_check(overlap.is_empty(), "nothing regrows on farmland")


func _collect(path: String, key: int, distance: float) -> void:
	await _press(key)
	var at := (current_scene.get_node(path) as Node2D).position
	await _stand(at + Vector2(0, distance), UP)
	for _i in 4:
		if current_scene.has_node(path):
			await _use_at(at + Vector2(0, -4))
			await _wait(2)


func _present() -> Array:
	return [TREE, ROCK, BUSH].map(func(path: String) -> bool: return current_scene.has_node(path))


func _go(map: String, entry: StringName) -> void:
	worlds.request_map_change("res://scenes/levels/%s.tscn" % map, entry, player)
	await worlds.map_change_finished
	await _wait(2)
