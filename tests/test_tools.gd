extends SceneTree

const DOWN := 0
const LEFT := 1
const RIGHT := 2
const UP := 3
const GRASS_CELL := Vector2i(18, 17)

var checks := 0
var failures: Array[String] = []
var farm: WorldMap
var player: PlayerController
var inventory: PlayerInventory
var tools: ToolUser
var energy: PlayerEnergy
var results: Array[bool] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	farm = (load("res://scenes/levels/farm.tscn") as PackedScene).instantiate() as WorldMap
	root.add_child(farm)
	current_scene = farm
	player = farm.find_player()
	inventory = player.get_node("Inventory")
	tools = player.get_node("ToolUser")
	energy = player.get_node("Energy")
	tools.use_finished.connect(func(_tool: ToolData, applied: bool) -> void: results.append(applied))
	await _wait(3)
	_check_definitions()
	await _check_targeting()
	await _check_soil()
	await _check_use_rules()
	await _check_harvest()
	await _check_energy()
	await _check_other_maps()
	_finish("tool")


func _check_definitions() -> void:
	for index in 5:
		var tool := inventory.bag.stack_at(index).item as ToolData
		_check(tool != null and tool.category == ItemData.Category.TOOL and tool.max_stack == 1 and tool.action != null, "%s is a complete tool item" % inventory.bag.stack_at(index).item.id)
		_check(range(4).all(func(facing: int) -> bool: return tool.sheet_for(facing) != null) and tool.impact_sound != null, "%s has art for every direction and a sound" % tool.id)


func _check_targeting() -> void:
	await _equip(&"hoe")
	var center := Vector2(18 * 16 + 8, 18 * 16 + 10)
	for spec in [[DOWN, Vector2i(18, 19)], [LEFT, Vector2i(17, 18)], [RIGHT, Vector2i(19, 18)], [UP, Vector2i(18, 17)]]:
		await _stand(center, spec[0])
		_check(tools.current_aim.cell == spec[1], "facing %d aims at the neighbouring cell" % spec[0])
	var indicator := tools.get_node("Indicator") as TargetIndicator
	_check(indicator.visible, "indicator is visible with a tool in hand")
	await _press(KEY_8)
	await _wait(2)
	_check(not indicator.visible and tools.current_aim == null and not tools.try_use(), "an empty slot shows no indicator and does nothing")


func _check_soil() -> void:
	var field := farm.find_field()
	await _equip(&"watering_can")
	_check(not await _use_on(GRASS_CELL), "unprepared ground cannot be watered")
	await _equip(&"hoe")
	_check(await _use_on(GRASS_CELL) and field.is_tilled(GRASS_CELL), "hoe prepares grass inside the crop area")
	_check(await _use_on(Vector2i(15, 18)) and field.is_tilled(Vector2i(15, 18)), "hoe prepares the dark soil")
	_check(not await _use_on(GRASS_CELL), "prepared ground is not prepared again")
	_check(farm.surface_at(Vector2(GRASS_CELL * 16) + Vector2(8, 8)) == &"dirt", "prepared ground sounds like dirt")
	await _equip(&"watering_can")
	_check(await _use_on(GRASS_CELL) and field.is_watered(GRASS_CELL), "watering can waters prepared ground")
	_check(not await _use_on(GRASS_CELL), "watered ground is not watered again")
	await _equip(&"hoe")
	var before := field.save_state()
	for spec in [[Vector2i(28, 14), "path"], [Vector2i(27, 9), "grass outside the crop area"], [Vector2i(5, 20), "water"], [Vector2i(13, 18), "fence"], [Vector2i(18, 7), "house"], [Vector2i(-1, 5), "outside the map"]]:
		_check(not field.can_till(spec[0]), "%s cannot be prepared" % spec[1])
	_check(not await _use_on(Vector2i(28, 14)) and field.save_state() == before, "using the hoe on the path changes nothing")
	# The rule follows the terrain, not coordinates.
	var grass := farm.get_node("Ground/Grass") as TileMapLayer
	var soil := farm.get_node("Ground/Soil") as TileMapLayer
	var cell := Vector2i(20, 18)
	_check(field.can_till(cell), "a free cell can be prepared")
	var grass_tile := grass.get_cell_atlas_coords(cell)
	var soil_tile := soil.get_cell_atlas_coords(cell)
	grass.erase_cell(cell)
	soil.set_cell(cell, 0, Vector2i(4, 7))
	_check(not field.can_till(cell), "the same cell painted as a path cannot")
	grass.set_cell(cell, 0, grass_tile)
	soil.set_cell(cell, 0, soil_tile)
	var rock := (load("res://scenes/objects/nature/rock_small_a.tscn") as PackedScene).instantiate() as Node2D
	rock.position = Vector2(cell * 16) + Vector2(8, 12)
	farm.get_node("Rocks").add_child(rock)
	await _wait(2)
	_check(not field.can_till(cell), "a cell with an object on it cannot be prepared")
	rock.free()


func _check_use_rules() -> void:
	await _equip(&"hoe")
	await _stand(Vector2(296, 330), DOWN)
	results.clear()
	_check(tools.try_use() and not tools.try_use(), "a second use cannot start during the first")
	var position := player.position
	_key(KEY_D, true)
	await _wait(8)
	_check(player.controls_locked and player.position == position, "player stands still while using a tool")
	_check((tools.get_node("ToolSprite") as Sprite2D).visible, "tool is drawn during the use")
	await _press(KEY_2)
	await _finish_use()
	_check(results == [true] and farm.find_field().is_tilled(Vector2i(18, 21)), "changing slots during the use keeps the tool that started it")
	_key(KEY_D, false)
	_check(not player.controls_locked, "controls return after the use")
	(player.get_node("Hud") as PlayerHud).set_open(true)
	await _equip(&"hoe")
	_check(not tools.try_use(), "tools do not work with the inventory open")
	(player.get_node("Hud") as PlayerHud).set_open(false)
	await _wait(2)
	results.clear()
	await _press(KEY_SPACE)
	_check(tools.is_using(), "space uses the tool")
	await _finish_use()


func _check_harvest() -> void:
	var bag := inventory.bag
	var tree := farm.get_node("Trees/MapleSmall03") as Node2D
	var tree_position := tree.position
	var stumps := farm.get_node("Trees").get_child_count()
	await _stand(tree_position + Vector2(0, 5), UP)
	await _equip(&"pickaxe")
	_check(not await _use(), "pickaxe does nothing to a tree")
	await _equip(&"axe")
	_check(tools.current_aim.valid and tools.current_aim.target.get_parent() == tree, "axe targets the collectable tree ahead")
	for _i in 3:
		await _use()
	_check(is_instance_valid(tree) and bag.count_of(&"wood") == 0, "tree resists the first blows")
	await _use()
	await _wait(2)
	_check(not is_instance_valid(tree) and bag.count_of(&"wood") == 3, "last blow fells the tree and gives wood")
	_check(farm.get_node("Trees").get_child_count() == stumps, "a stump stays in its place")

	var common := farm.get_node("Trees/TreeBlossom") as Node2D
	await _stand(common.position + Vector2(0, 5), UP)
	_check(not await _use() and is_instance_valid(common), "decorative trees are not affected")

	await _equip(&"pickaxe")
	var rock := farm.get_node("Rocks/RockSmallA02") as Node2D
	await _stand(rock.position + Vector2(0, 6), UP)
	var full: Array = bag.to_data()
	bag.add(load("res://resources/items/materials/wood.tres"), 99 * 24)
	_check(not tools.current_aim == null and not await _use(), "a full inventory protects the rock instead of losing the item")
	bag.load_data(full, load("res://resources/items/item_catalog.tres"))
	for _i in 3:
		await _use()
	await _wait(2)
	_check(not is_instance_valid(rock) and bag.count_of(&"stone") == 2, "pickaxe breaks the rock and gives stone")
	var decorative := farm.get_node("Rocks/RockLargeB") as Node2D
	await _stand(decorative.position + Vector2(0, 6), UP)
	_check(not await _use() and is_instance_valid(decorative), "decorative rocks are not affected")

	await _equip(&"sickle")
	var bush := farm.get_node("Bushes/BushLightLow02") as Node2D
	await _stand(bush.position + Vector2(0, 8), UP)
	_check(await _use(), "sickle cuts removable vegetation")
	await _wait(2)
	_check(not is_instance_valid(bush), "cut vegetation leaves the map")


func _check_energy() -> void:
	await _equip(&"hoe")
	_check(energy.enabled and is_equal_approx(energy.maximum, 100.0) and energy.current < 100.0, "energy starts at 100 and was spent by the tools")
	energy.maximum = 10.0
	energy.current = 2.0
	var tool := inventory.selected_item() as ToolData
	var cost := tool.energy_cost
	tool.energy_cost = 1.5
	_check(not await _use_on(GRASS_CELL) and is_equal_approx(energy.current, 2.0), "an invalid action costs nothing")
	_check(await _use_on(Vector2i(20, 17)) and is_equal_approx(energy.current, 0.5), "a valid action costs the configured amount")
	await _stand(Vector2(20 * 16 + 8, 19 * 16 + 10), UP)
	_check(not tools.try_use() and is_equal_approx(energy.current, 0.5), "without enough energy the tool is not used")
	tool.energy_cost = cost
	energy.restore()
	_check(is_equal_approx(energy.current, energy.maximum), "energy can be restored")


func _check_other_maps() -> void:
	var manager := root.get_node("WorldManager")
	manager.screen_transition.cover_duration = 0.0
	manager.screen_transition.reveal_duration = 0.0
	var tilled := farm.find_field().save_state()
	inventory.select(2)
	manager.request_map_change("res://scenes/levels/farmhouse_interior.tscn", &"from_farm", player)
	await manager.map_change_finished
	await _equip(&"hoe")
	_check(not await _use(), "tools find no target inside the house")
	_check(inventory.bag.count_of(&"wood") == 3, "inventory follows the player")
	manager.request_map_change("res://scenes/levels/farm.tscn", &"from_house", player)
	await manager.map_change_finished
	await _wait(2)
	var back := current_scene as WorldMap
	_check(back != farm and back.find_field().save_state() == tilled, "prepared and watered ground is still there after visiting the house")
	_check(back.get_node_or_null("Trees/MapleSmall03") == null and back.get_node_or_null("Rocks/RockSmallA02") == null and back.get_node_or_null("Bushes/BushLightLow02") == null, "collected objects do not come back")
	_check(back.get_node_or_null("Trees/MapleSmall04/Harvestable") != null, "the others remain")
	manager.request_map_change("res://scenes/levels/farmhouse_interior.tscn", &"from_farm", player)
	await manager.map_change_finished
	manager.request_map_change("res://scenes/levels/farm.tscn", &"from_house", player)
	await manager.map_change_finished
	await _wait(2)
	_check((current_scene as WorldMap).get_node_or_null("Trees/MapleSmall03") == null, "and stay collected on later visits")


# Stands below the cell, faces up and uses the tool. Returns whether it worked.
func _use_on(cell: Vector2i) -> bool:
	await _stand(Vector2(cell * 16) + Vector2(8, 26), UP)
	return await _use()


func _use() -> bool:
	results.clear()
	if not tools.try_use():
		return false
	await _finish_use()
	return results == [true]


func _finish_use() -> void:
	while tools.is_using():
		await physics_frame


func _stand(position: Vector2, facing: int) -> void:
	player.position = position
	player.face(facing)
	await _wait(2)


func _equip(id: StringName) -> void:
	for index in inventory.hotbar_size:
		if inventory.bag.stack_at(index) != null and inventory.bag.stack_at(index).item.id == id:
			inventory.select(index)
	await _wait(2)


func _key(code: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)


func _press(code: int) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.keycode = code
		event.pressed = pressed
		Input.parse_input_event(event)
		await process_frame


func _wait(frames: int) -> void:
	for _i in frames:
		await physics_frame


func _finish(suite: String) -> void:
	if failures.is_empty():
		print("PASS: " + suite + " tests (" + str(checks) + " checks)")
	for failure in failures:
		printerr("FAIL: " + failure)
	quit(0 if failures.is_empty() else 1)


func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)
