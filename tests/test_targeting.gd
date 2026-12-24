extends "res://tests/support.gd"
## The mouse chooses the target; one component answers for reach and obstacles.

const CENTER := Vector2i(18, 18)

var refusals: Array[String] = []


func _play() -> void:
	var farm := await _open("res://scenes/levels/farm.tscn")
	tools.use_refused.connect(func(reason: String) -> void: refusals.append(reason))
	(player.get_node("Interactor") as Interactor).refused.connect(func(reason: String) -> void: refusals.append(reason))
	await _check_cells(farm)
	await _check_turning(farm)
	await _check_reach(farm)
	await _check_obstacles(farm)
	await _check_overlap(farm)
	await _check_selection(farm)
	await _check_harvest(farm)
	await _check_interface(farm)


func _check_cells(farm: WorldMap) -> void:
	await _equip(&"hoe")
	var ok := true
	for facing in 4:
		await _stand(_center(CENTER) + Vector2(0, 2), facing)
		for x in range(-1, 2):
			for y in range(-1, 2):
				var cell := CENTER + Vector2i(x, y)
				await _point_at(_center(cell))
				ok = ok and tools.current_aim.cell == cell and tools.current_aim.is_reachable()
		ok = ok and player.facing_index == facing
	_check(ok, "all nine cells around are targets whatever the facing, and moving the mouse never turns the player")
	_check(farm.find_field().save_state().tilled.is_empty(), "pointing changes nothing")


func _check_turning(farm: WorldMap) -> void:
	var field := farm.find_field()
	for spec in [[Vector2i.DOWN, DOWN], [Vector2i.LEFT, LEFT], [Vector2i.RIGHT, RIGHT], [Vector2i.UP, UP]]:
		await _equip(&"hoe")
		await _stand(_center(CENTER) + Vector2(0, 2), (spec[1] + 1) % 4)
		var position := player.position
		var used := await _use_at(_center(CENTER + spec[0]))
		_check(used and field.is_tilled(CENTER + spec[0]) and player.facing_index == spec[1] and player.position == position, "hoe turns to %s and acts without walking" % spec[0])
		await _equip(&"watering_can")
		player.face((spec[1] + 1) % 4)
		_check(await _use_at(_center(CENTER + spec[0])) and field.is_watered(CENTER + spec[0]) and player.facing_index == spec[1], "so does the watering can")
		await _equip(&"potato_seeds")
		player.face((spec[1] + 1) % 4)
		_check(await _use_at(_center(CENTER + spec[0])) and field.plant_at(CENTER + spec[0]) != null and player.facing_index == spec[1], "and planting")


func _check_reach(farm: WorldMap) -> void:
	await _equip(&"hoe")
	await _stand(_center(CENTER) + Vector2(0, 2), UP)
	var far := Vector2i(20, 18)
	var indicator := tools.get_node("Indicator") as TargetIndicator
	await _point_at(_center(far))
	_check(indicator.visible and indicator.is_crossed() and tools.current_aim.access == TargetAim.Access.TOO_FAR, "a target out of reach has its own indicator")
	_check(indicator._rect == Rect2(far * 16, Vector2(16, 16)), "on the ground it marks exactly one 16x16 tile: %s" % indicator._rect)
	refusals.clear()
	var before := energy.current
	await _click(_center(far), MOUSE_BUTTON_LEFT)
	_check(not tools.is_using() and player.facing_index == UP and energy.current == before and refusals == [PlayerTargeting.TOO_FAR], "clicking it does not swing, turn or cost energy")
	var hoe := inventory.selected_item() as ToolData
	hoe.reach = 2
	_check(await _use_at(_center(far)) and farm.find_field().is_tilled(far), "each tool has its own reach")
	hoe.reach = 1
	before = energy.current
	_check(not await _use_at(_center(far - Vector2i(1, 0))) or energy.current < before, "back to one tile")


func _check_obstacles(farm: WorldMap) -> void:
	await _equip(&"hoe")
	var hoe := inventory.selected_item() as ToolData
	hoe.reach = 2
	var wall := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Vector2(4, 16)
	wall.add_child(shape)
	wall.position = _center(Vector2i(20, 20))
	farm.add_child(wall)
	await _stand(_center(Vector2i(19, 20)) + Vector2(0, 2), DOWN)
	refusals.clear()
	_check(not await _use_at(_center(Vector2i(21, 20))) and refusals == [PlayerTargeting.BLOCKED] and tools.get_node("Indicator").is_crossed(), "nothing is used through an obstacle")
	wall.free()
	await _wait(2)
	_check(await _use_at(_center(Vector2i(21, 20))), "without it the same target works")
	hoe.reach = 1


func _check_overlap(farm: WorldMap) -> void:
	# The crown is a target too, but reach is measured from the trunk.
	var tree := farm.get_node("Trees/MapleSmall03") as Node2D
	await _equip(&"axe")
	await _stand(tree.position + Vector2(0, 5), UP)
	await _point_at(tree.position + Vector2(0, -24))
	_check(tools.current_aim.valid and tools.current_aim.harvestable.get_parent() == tree, "pointing at the crown selects the tree")
	await _stand(tree.position + Vector2(-14, 0), DOWN)
	_check(await _use_at(tree.position + Vector2(0, -4)) and player.facing_index == RIGHT, "a tree can be cut from the side")


# What can be selected is what is drawn, whatever the collision or the reach.
func _check_selection(farm: WorldMap) -> void:
	var loose := []
	for group: StringName in [Harvestable.GROUP, InteractionPoint.GROUP]:
		for found: Node2D in get_nodes_in_group(group):
			var area := Selection.visual(found.get_parent())
			for side: Vector2 in [Vector2(-3, 0.5), Vector2(1, 0.5)]:
				var x := area.position.x - 3.0 if side.x < 0.0 else area.end.x + 3.0
				if found.is_pointed_at(Vector2(x, area.get_center().y)):
					loose.append(found.get_parent().name)
			if found.is_pointed_at(area.position - Vector2.ONE * 2.0):
				loose.append(found.get_parent().name)
	_check(loose.is_empty(), "nothing is selected from outside its drawing: %s" % [loose])
	var tree := farm.get_node("Trees/TreeBlossom") as Node2D
	var harvestable := tree.get_node("Harvestable") as Harvestable
	var drawn := Selection.visual(tree)
	_check(harvestable.is_pointed_at(drawn.get_center()) and not harvestable.is_pointed_at(drawn.position + Vector2.ONE * 2.0) and not harvestable.is_pointed_at(Vector2(drawn.position.x + 4, drawn.end.y - 2)), "the empty corners of a tree are not the tree")
	await _equip(&"axe")
	await _stand(tree.position + Vector2(0, 6), UP)
	await _point_at(tree.position + Vector2(0, -20))
	_check(tools.current_aim.harvestable == harvestable and tools.current_aim.rect == drawn and tools.current_aim.base != drawn, "the indicator frames the drawing; reach is measured from the trunk")
	# Two overlapping trees: the one in reach wins, then the one in front.
	var near := farm.get_node("Trees/MapleSmall04") as Node2D
	var other := near.duplicate() as Node2D
	other.name = "Behind"
	other.position = near.position + Vector2(4, -14)
	near.add_sibling(other)
	await _stand(near.position + Vector2(0, 6), UP)
	await _point_at(near.position + Vector2(1, -16))
	_check(tools.current_aim.harvestable.get_parent() == near, "of two overlapping trees in reach, the one in front")
	other.position = near.position + Vector2(0, 40)
	other.scale = Vector2(1, 2)
	await _point_at(near.position + Vector2(1, -14))
	_check(other.get_node("Harvestable").is_pointed_at(near.position + Vector2(1, -14)) and tools.current_aim.harvestable.get_parent() == near, "one out of reach never hides one in reach")
	other.free()
	var overlay := player.get_node("SelectionOverlay") as SelectionOverlay
	_check(not overlay.visible, "the debug view starts off")
	await _press(KEY_F3)
	_check(overlay.visible, "F3 shows it")
	await _press(KEY_F3)
	_check(not overlay.visible, "and hides it")


func _check_harvest(farm: WorldMap) -> void:
	var field := farm.find_field()
	var cell := CENTER + Vector2i.LEFT
	var plant := field.plant_at(cell)
	plant.growth = plant.crop.days_to_mature
	await _stand(_center(cell) + Vector2(48, 2), DOWN)
	refusals.clear()
	await _interact_at(_center(cell))
	_check(field.plant_at(cell) == plant and refusals == [PlayerTargeting.TOO_FAR], "a ripe plant out of reach is not harvested")
	await _stand(_center(cell) + Vector2(16, 2), DOWN)
	await _interact_at(_center(cell))
	_check(field.plant_at(cell) == null and player.facing_index == LEFT and inventory.bag.count_of(&"potato") == 1, "in reach it is, and the player turns to it")


func _check_interface(farm: WorldMap) -> void:
	await _equip(&"hoe")
	await _stand(_center(CENTER) + Vector2(0, 2), DOWN)
	var before := farm.find_field().save_state()
	var facing := player.facing_index
	results.clear()
	for control: Control in [hud.hotbar_slots[0], hud.status]:
		for button: MouseButton in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			await _click_screen(control.get_global_rect().get_center(), button)
			await _wait(2)
	_check(targeting.is_over_interface() and not (tools.get_node("Indicator") as TargetIndicator).visible, "over the interface nothing in the world is a target")
	_check(results.is_empty() and not tools.is_using() and player.facing_index == facing and farm.find_field().save_state() == before, "clicks on the interface do nothing in the world")
	# At the bottom of the map the hotbar would cover the player's surroundings.
	await _stand(Vector2(320, 440), DOWN)
	await _wait(3)
	var bar := (hud.get_node("%Hotbar") as Control).get_global_rect()
	var around: Vector2 = root.get_canvas_transform() * (player.position + Vector2(0, 16))
	_check(bar.position.y < 40.0 and not bar.has_point(around), "the hotbar moves to the top when it would cover the player")
	await _stand(Vector2(320, 240), DOWN)
	await _wait(3)
	_check((hud.get_node("%Hotbar") as Control).get_global_rect().position.y > root.get_visible_rect().size.y * 0.7, "and comes back")
