extends "res://tests/support.gd"
## Farm fences: joining, moving, turning, repairing with wood, collisions and saving.

const FARM := "res://scenes/levels/farm.tscn"
const HOUSE := "res://scenes/levels/farmhouse_interior.tscn"

var mover: FurnitureMover
var placer: DecorationPlacer
var refusals: Array[String] = []


func _play() -> void:
	await _enter()
	_check_layout()
	await _check_repair()
	await _check_moving()
	await _check_bag()
	await _check_turning()
	await _check_ground()
	await _check_ways()
	await _check_saving()


func _check_layout() -> void:
	var fences := current_scene.get_node("Fences").get_children()
	_check(fences.size() == 29, "the farm keeps its fences: %d" % fences.size())
	_check(fences.filter(func(fence: Fence) -> bool: return fence.is_damaged()).size() == 3, "three of them damaged")
	for spec in [["13x15", Vector2i(0, 0)], ["14x15", Vector2i(1, 2)], ["16x15", Vector2i(2, 3)], ["18x15", Vector2i(1, 3)], ["17x15", Vector2i(1, 0)], ["13x17", Vector2i(0, 1)], ["13x23", Vector2i(0, 2)], ["22x23", Vector2i(2, 2)], ["22x15", Vector2i(2, 0)]]:
		_check(_tile(_fence(spec[0])) == spec[1], "fence %s joins its neighbours: %s" % [spec[0], _tile(_fence(spec[0]))])


func _check_repair() -> void:
	var fence := _fence("17x15")
	inventory.bag.remove(&"wood", inventory.bag.count_of(&"wood"))
	inventory.bag.add(_item(&"wood"), 1)
	await _stand(fence.position + Vector2(0, 16), UP)
	await _point_at(_middle(fence))
	_check(hud.feed.hint_for(&"interact") == "Reparar (2 Madeira)", "a damaged fence shows what the repair costs: %s" % hud.feed.hint_for(&"interact"))
	await _interact_at(_middle(fence))
	_check(fence.is_damaged() and inventory.bag.count_of(&"wood") == 1 and _notice() == "O reparo custa 2 Madeira, e você tem 1", "without the wood nothing is spent: %s" % _notice())
	inventory.bag.add(_item(&"wood"), 2)
	await _interact_at(_middle(fence))
	_check(not fence.is_damaged() and inventory.bag.count_of(&"wood") == 1 and _notice() == "Cerca reparada: -2 Madeira", "with it the fence is repaired: %s" % _notice())
	_check(_tile(fence) == Vector2i(1, 2) and _tile(_fence("16x15")) == Vector2i(1, 2) and _tile(_fence("18x15")) == Vector2i(1, 2), "and joins both sides")
	await _wait(2)
	_check(_solid(fence.position + Vector2(-6, -1)), "with the collision of the rails")
	await _interact_at(_middle(fence))
	_check(inventory.bag.count_of(&"wood") == 1, "a whole fence cannot be repaired")


func _check_moving() -> void:
	var from := _fence("14x23").position
	await _stand(from + Vector2(0, -20), DOWN)
	await _pick(_middle(_fence("14x23")))
	_check(_carrying() and _tile(_fence("13x23")) == Vector2i(1, 4) and _tile(_fence("15x23")) == Vector2i(1, 3), "picking one up opens a gap")
	await _wait(4)
	_check(not _solid(from + Vector2(0, -1)), "that can be walked through")
	await _click(from + Vector2(16, -53), MOUSE_BUTTON_LEFT)
	_check(not _carrying() and _fence("14x23").position == from + Vector2(16, -48), "it is placed on the tile under the mouse")
	_check(_tile(_fence("14x23")) == Vector2i(1, 4), "alone, it is only a post")
	await _pick(_middle(_fence("14x23")))
	await _click(from + Vector2(1, -4), MOUSE_BUTTON_LEFT)
	_check(_fence("14x23").position == from and _tile(_fence("15x23")) == Vector2i(1, 2), "back in the row it joins again")
	refusals.clear()
	await _stand(Vector2(312, 200), DOWN)
	await _wait(3)
	await _click(_middle(_fence("14x23")), MOUSE_BUTTON_LEFT)
	_check(not _carrying(), "a fence far away cannot be picked up")


func _check_bag() -> void:
	var damaged := _fence("19x23")
	await _stand(damaged.position + Vector2(0, -20), DOWN)
	await _store(_middle(damaged))
	await _store(_middle(_fence("20x23")))
	_check(inventory.bag.count_of(&"fence_damaged") == 1 and inventory.bag.count_of(&"fence") == 1, "damaged and whole fences are different items")
	await _hold(&"fence_damaged")
	var at := damaged_place(18, 21)
	await _click(at + Vector2(0, -5), MOUSE_BUTTON_LEFT)
	var placed := _placed()
	_check(placed.size() == 1 and placed[0].is_damaged() and placed[0].position == at, "it is still damaged when placed")
	inventory.bag.add(_item(&"wood"), 5)
	_check(placed[0].repair(inventory.bag) and placed[0].movable().item == _item(&"fence"), "and becomes a whole one when repaired")


func damaged_place(x: int, y: int) -> Vector2:
	return Vector2(x * 16 + 8, y * 16 + 13)


func _check_turning() -> void:
	await _hold(&"fence")
	var at := damaged_place(19, 21)
	await _point_at(at + Vector2(0, -5))
	_check(placer.can_place() and _placed()[0].region_at(current_scene, at + Vector2(0, 16)).has_area(), "a fence can go beside another")
	await _press(KEY_R)
	await _press(KEY_R)
	await _click(at + Vector2(0, -5), MOUSE_BUTTON_LEFT)
	var pair := _placed()
	_check(pair.size() == 2 and pair[1].movable().facing == Fence.Links.DOWN and _tile(pair[0]) == Vector2i(1, 4) and _tile(pair[1]) == Vector2i(1, 4), "turned to join only up and down, it leaves its side neighbour alone")
	await _pick(_middle(pair[1]))
	await _press(KEY_R)
	await _click(at + Vector2(0, -5), MOUSE_BUTTON_LEFT)
	pair = _placed()
	_check(_tile(pair[0]) == Vector2i(1, 3) and _tile(pair[1]) == Vector2i(2, 3), "turned again, they join")


func _check_ground() -> void:
	inventory.bag.add(_item(&"fence"), 5)
	await _hold(&"fence")
	var farm := current_scene as WorldMap
	await _stand(Vector2(232, 170), DOWN)
	for spec in [["water", Vector2(140, 170)], ["a tree", (farm.get_node("Trees").get_child(0) as Node2D).position], ["another fence", _fence("13x15").position]]:
		await _stand(farm.world_spawn(&"start") if spec[0] != "water" else Vector2(176, 180), DOWN)
		var layout := FurnitureLayout.new(farm, placer._piece, player)
		layout._map.furniture_reach = 0
		_check(not layout.spot_at(spec[1], Vector2(0, 5)).valid, "a fence cannot stand on %s" % spec[0])
	farm.furniture_reach = 3
	var field := farm.find_field()
	field.till(Vector2i(17, 18))
	await _stand(Vector2(280, 320), DOWN)
	await _point_at(Vector2(280, 296))
	_check(not placer.can_place() and placer.spot.reason == FurnitureLayout.NO_ROOM, "nor on tilled soil")
	await _point_at(player.position + Vector2(0, -2))
	_check(not placer.can_place(), "nor on the player")
	await _point_at(player.position + Vector2(80, 0))
	_check(placer.spot.reason == PlayerTargeting.TOO_FAR, "nor out of reach: %s" % placer.spot.reason)


# Closing the last way out is refused, wherever it is.
func _check_ways() -> void:
	await _enter()
	var farm := current_scene as WorldMap
	farm.furniture_reach = 0
	var door := farm.world_spawn(&"from_house")
	await _stand(door + Vector2(0, 14), DOWN)
	inventory.bag.add(_item(&"fence"), 60)
	await _hold(&"fence")
	var start := Time.get_ticks_usec()
	var layout := FurnitureLayout.new(farm, placer._piece, player)
	var built := Time.get_ticks_usec() - start
	start = Time.get_ticks_usec()
	for index in 20:
		layout.spot_at(Vector2(260 + index * 4, 190), Vector2(0, 5))
	var asked := (Time.get_ticks_usec() - start) / 20
	print("layout %d us, spot %d us" % [built, asked])
	_check(built < 400000 and asked < 40000, "the farm is not too large for the preview")
	# A row across the farm, from the river to the forest: some piece must be refused.
	var refused := ""
	for x in range(1, 59):
		await _wait(1)
		var piece := (_item(&"fence") as DecorationData).create()
		var spot := FurnitureLayout.new(farm, piece, player).spot_at(Vector2(x * 16 + 8, 13 * 16 + 8), Vector2(0, 5))
		if spot.valid:
			FurnitureState.put_new(farm, piece, spot.place)
		else:
			piece.object().free()
			if spot.reason == FurnitureLayout.BLOCKS_WAY:
				refused = spot.reason
	_check(refused == FurnitureLayout.BLOCKS_WAY, "a wall of fences never closes the way to the exits")


func _check_saving() -> void:
	await _launch()
	await worlds.request_map_change(FARM, &"from_house", player)
	_connect()
	inventory.bag.add(_item(&"wood"), 10)
	_fence("13x20").repair(inventory.bag)
	var fence := _fence("14x23")
	await _stand(fence.position + Vector2(0, -20), DOWN)
	var home := fence.position
	await _pick(_middle(fence))
	await _press(KEY_R)
	await _click(home + Vector2(16, -50), MOUSE_BUTTON_LEFT)
	var at := _fence("14x23").position
	await _store(_middle(_fence("15x23")))
	await _hold(&"fence")
	await _click(at + Vector2(16, -5), MOUSE_BUTTON_LEFT)
	_check(_placed().size() == 1, "one is placed from the bag")
	await session.end_day(player)
	await _launch()
	await worlds.request_map_change(FARM, &"from_house", player)
	_connect()
	_check(not _fence("13x20").is_damaged() and _tile(_fence("13x20")) == Vector2i(1, 4) and _tile(_fence("13x19")) == Vector2i(0, 1), "repairs are kept")
	_check(_fence("14x23").position == at and _fence("14x23").movable().facing == Fence.Links.ACROSS, "so are places and sides")
	_check(_placed().size() == 1 and _fence("15x23").position == at + Vector2(16, 0) and _tile(_fence("15x23")) == Vector2i(2, 3), "and those placed from the bag")
	_check(_fence("17x15").is_damaged(), "the others are as damaged as before")


func _enter() -> void:
	worlds.map_states = {}
	clock.load_state({})
	await _open(FARM)
	_connect()


func _connect() -> void:
	mover = player.get_node("FurnitureMover")
	placer = player.get_node("DecorationPlacer")
	if not mover.refused.is_connected(_on_refused):
		mover.refused.connect(_on_refused)
		placer.refused.connect(_on_refused)


func _on_refused(reason: String) -> void:
	refusals.append(reason)


func _pick(point: Vector2) -> void:
	inventory.select(0)
	await _wait(4)
	await _click(point, MOUSE_BUTTON_LEFT)
	_check(_carrying(), "something is picked up at %s" % point)
	await _wait(4)


func _store(point: Vector2) -> void:
	await _pick(point)
	await _press(KEY_2)
	await _wait(4)


func _hold(id: StringName) -> void:
	for index in inventory.bag.capacity:
		var stack := inventory.bag.stack_at(index)
		if stack != null and stack.item.id == id:
			inventory.bag.move(index, 7)
			break
	inventory.select(7)
	await _wait(6)


func _fence(cell: String) -> Fence:
	return _object("Fences/Fence" + cell)


func _placed() -> Array:
	return current_scene.get_node("Placed").get_children().filter(func(object: Node) -> bool: return object is Fence and object != _fence("14x23"))


func _tile(fence: Fence) -> Vector2i:
	return Vector2i((fence.get_node("Sprite2D") as Sprite2D).region_rect.position) / 16


func _notice() -> String:
	return (hud.feed.get_node("%Notice") as Label).text


func _middle(object: Node2D) -> Vector2:
	return Selection.visual(object).get_center() + Vector2(0, 1)


func _solid(point: Vector2) -> bool:
	var query := PhysicsPointQueryParameters2D.new()
	query.position = point
	query.collision_mask = 1
	return not (current_scene as WorldMap).get_world_2d().direct_space_state.intersect_point(query, 1).is_empty()
