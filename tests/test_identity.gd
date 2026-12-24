extends "res://tests/support.gd"
## Every object has one identity for life. The same round for each category: collect,
## change slot, turn, cancel, place, travel, sleep and load, with the original never
## coming back beside the copy the player has.

const HOUSE := "res://scenes/levels/farmhouse_interior.tscn"
const FARM := "res://scenes/levels/farm.tscn"
# Category -> [map, object of the scene, where to stand, where to put it].
const CASES := {
	"rug": [HOUSE, "Rugs/RugGreen", Vector2(192, 160), Vector2(200, 142)],
	"painting": [HOUSE, "WallDecor/PaintingEgg", Vector2(192, 120), Vector2(263, 57)],
	"clock": [HOUSE, "WallDecor/Clock", Vector2(192, 120), Vector2(219, 57)],
	"furniture": [HOUSE, "Furniture/ChairLeft", Vector2(192, 160), Vector2(164, 150)],
	"bed": [HOUSE, "Furniture/Bed", Vector2(192, 160), Vector2(160, 130)],
	"chest": [HOUSE, "Furniture/StorageChest", Vector2(192, 160), Vector2(167, 128)],
	"on the floor": [HOUSE, "Furniture/Barrel", Vector2(192, 160), Vector2(216, 116)],
	"on a surface": [HOUSE, "TableTop/Lamp", Vector2(192, 160), Vector2(216, 116)],
	"fence": [FARM, "Fences/Fence14x23", Vector2(0, -20), Vector2(16, -48)],
	"damaged fence": [FARM, "Fences/Fence19x23", Vector2(0, -20), Vector2(0, -48)],
}

var placer: DecorationPlacer


func _play() -> void:
	_check_stacks()
	_check_cleaning()
	for category: String in CASES:
		await _check_category(category, CASES[category])


func _check_stacks() -> void:
	var bag := Inventory.new(4)
	bag.add(_item(&"lamp"), 3)
	var ids: Array = bag.stack_at(0).ids
	_check(ids.size() == 3 and ids[0] != ids[1] and ids[1] != ids[2], "each unit of a stack is a different object")
	_check(bag.move(0, 1, 2) and bag.stack_at(0).ids + bag.stack_at(1).ids == ids, "splitting a stack splits them")
	var other := Inventory.new(2)
	bag.move(1, 0, -1, other)
	bag.move(0, 0, -1, other)
	_check(other.stack_at(0).ids.size() == 3 and other.slot_of(ids[2]) == 0, "joining joins them")
	other.move(0, 1, 1)
	var copy := Inventory.new(2)
	copy.load_data(JSON.parse_string(JSON.stringify(other.to_data())), load(CATALOG))
	_check(copy.stack_at(0).ids == other.stack_at(0).ids and copy.stack_at(1).ids == other.stack_at(1).ids, "a save keeps them")
	_check(copy.take_object(ids[0]) and copy.count_of(&"lamp") == 2 and copy.slot_of(ids[0]) == -1 and not copy.take_object(ids[0]), "an object is taken once")
	bag.add(_item(&"wood"), 5)
	_check(bag.stack_at(0).ids.is_empty(), "wood has none")


# The last barrier: whatever a save says, an identity ends in a single place.
func _check_cleaning() -> void:
	var bag := [{"id": "lamp", "quantity": 2, "ids": ["farmhouse:TableTop/Lamp", "x"]}, {"id": "storage_chest", "quantity": 1, "ids": ["c"], "data": {"contents": [{"id": "lamp", "quantity": 1, "ids": ["y"]}]}}]
	var maps := {"farmhouse": {
		"furniture": {"added": [{"id": "x", "item": "lamp"}, {"id": "z", "item": "lamp"}, {"id": "z", "item": "lamp"}], "taken": []},
		"chests": {"house_chest": [{"id": "lamp", "quantity": 3, "ids": ["y", "z", "w"]}, {"id": "wood", "quantity": 5}]}}}
	_check(ObjectIds.clean(maps, bag) == 4, "every repetition is found")
	_check(maps.farmhouse.furniture.added.size() == 1 and maps.farmhouse.furniture.taken == ["TableTop/Lamp"], "one is left on the map, and what is in the bag does not return to the scene")
	_check(maps.farmhouse.chests.house_chest[0].ids == ["w"] and maps.farmhouse.chests.house_chest[0].quantity == 1 and maps.farmhouse.chests.house_chest[1].quantity == 5, "chests too, and nothing else is touched")
	_check(ObjectIds.clean(maps, bag) == 0, "a clean state stays as it is")


func _check_category(category: String, case: Array) -> void:
	_delete_saves()
	await _launch()
	if case[0] == FARM:
		await worlds.request_map_change(FARM, &"from_house", player)
	_connect()
	var first := _first(case)
	var uid := first.uid
	var item := first.item
	var outdoors: bool = case[0] == FARM
	var origin := first.place
	var spot: Vector2 = case[3] + (origin if outdoors else Vector2.ZERO)
	var stand: Vector2 = case[2] + (origin if outdoors else Vector2.ZERO)
	var total := _count(item)
	var alone := func(step: String) -> void:
		_check(_identities().count(uid) == 1 and _count(item) == total and _repeated().is_empty(), "%s, %s: one and the same (%d, %d of %d)" % [category, step, _identities().count(uid), _count(item), total])
	await _stand(stand, DOWN)
	await _pick(uid)
	_check(_carrying() and FurnitureState.find(current_scene, uid) == null and uid in inventory.bag.stack_at(inventory.selected_index).ids, "%s goes to the hand" % category)
	alone.call("in the hand")
	await _press(KEY_R)
	await _press(KEY_R)
	alone.call("turned")
	await _press(KEY_ESCAPE)
	await _wait(3)
	_check(FurnitureState.find(current_scene, uid) != null and FurnitureState.find(current_scene, uid).place == origin, "%s is put back" % category)
	alone.call("cancelled")
	await _pick(uid)
	for slot in [KEY_1, KEY_4, KEY_2]:
		await _press(slot)
	await _wait(3)
	alone.call("after changing slots")
	await _trip(outdoors)
	alone.call("in the bag through a trip")
	await _place(uid, stand, spot, origin)
	_check(FurnitureState.find(current_scene, uid) != null and FurnitureState.find(current_scene, uid).place != origin, "%s is placed elsewhere" % category)
	alone.call("placed")
	for _again in 2:
		await _trip(outdoors)
		alone.call("placed, through a trip")
	# Again, now that it is no longer the object of the scene.
	await _stand(stand, DOWN)
	await _pick(uid)
	await _trip(outdoors)
	alone.call("collected again")
	await _night(outdoors)
	alone.call("in the bag after a night and a load")
	await _place(uid, stand, spot, origin)
	await _night(outdoors)
	_check(FurnitureState.find(current_scene, uid) != null, "%s is where it was left" % category)
	alone.call("placed after a night and a load")
	if item.id != &"storage_chest":
		await worlds.request_map_change(HOUSE, &"from_farm", player) if outdoors else await _wait(1)
		var chest := current_scene.find_children("*", "StorageChest", true, false)[0] as StorageChest
		if not outdoors:
			_connect()
			await _stand(stand, DOWN)
			await _pick(uid)
		else:
			await worlds.request_map_change(FARM, &"from_house", player)
			_connect()
			await _stand(stand, DOWN)
			await _pick(uid)
			await worlds.request_map_change(HOUSE, &"from_farm", player)
			chest = current_scene.find_children("*", "StorageChest", true, false)[0]
		var slot := inventory.bag.slot_of(uid)
		_check(inventory.bag.move(slot, chest.contents.first_empty(), -1, chest.contents), "%s goes into a chest" % category)
		await session.end_day(player)
		await _launch()
		_check(_identities().count(uid) == 1 and _repeated().is_empty() and inventory.bag.slot_of(uid) == -1, "%s, in a chest after a load: one and the same" % category)


func _first(case: Array) -> Movable:
	if case[1] != "":
		return _object(case[1]).get_node("Movable")
	for piece in FurnitureState.pieces_of(current_scene):
		if piece.item != null and piece.item.id == &"loot_barrel":
			return piece
	return null


func _pick(uid: String) -> void:
	inventory.select(1)
	for index in inventory.hotbar_size:
		if inventory.bag.stack_at(index) != null and inventory.bag.stack_at(index).item.id == &"hoe":
			inventory.select(index)
	await _wait(4)
	await _click(Selection.visual(FurnitureState.find(current_scene, uid).object()).get_center() + Vector2(0, 1), MOUSE_BUTTON_LEFT)
	await _wait(5)


func _place(uid: String, stand: Vector2, spot: Vector2, origin: Vector2) -> void:
	await _stand(stand, DOWN)
	inventory.bring_to_hand(uid)
	await _wait(6)
	var asides := [Vector2.ZERO, Vector2(-64, 0), Vector2(-32, 24), Vector2(0, -48)] + range(-96, 60, 4).map(func(x: int) -> Vector2: return Vector2(x, 0))
	for aside: Vector2 in asides:
		await _point_at(_aim_for(placer._piece, spot + aside))
		if placer.can_place() and placer.spot.place.distance_to(origin) > 2.0:
			await _click(_aim_for(placer._piece, spot + aside), MOUSE_BUTTON_LEFT)
			break
	await _wait(3)


func _trip(outdoors: bool) -> void:
	for map: String in ([HOUSE, FARM] if outdoors else [FARM, HOUSE]):
		await worlds.request_map_change(map, &"from_farm" if map == HOUSE else &"from_house", player)
	_connect()


func _night(outdoors: bool) -> void:
	await session.end_day(player)
	await _launch()
	if outdoors:
		await worlds.request_map_change(FARM, &"from_house", player)
	_connect()


func _connect() -> void:
	placer = player.get_node("DecorationPlacer")


# The barrels that each new day brings are not counted.
func _count(item: DecorationData) -> int:
	if item.id == &"loot_barrel":
		return 0
	var found := inventory.bag.count_of(item.id)
	for piece in FurnitureState.pieces_of(current_scene):
		found += 1 if piece.item == item else 0
	return found
