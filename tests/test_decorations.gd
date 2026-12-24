extends "res://tests/support.gd"
## Decorations: from the room to the bag, to the hotbar or a chest, and back, without
## ever losing or duplicating one.

const HOUSE := "res://scenes/levels/farmhouse_interior.tscn"
const IDS: Array[StringName] = [&"rug_green", &"lamp", &"flower_pot", &"barrel", &"crate_small", &"log_decor", &"painting_flowers", &"painting_egg", &"wall_clock"]

var mover: FurnitureMover
var placer: DecorationPlacer
var refusals: Array[String] = []


func _play() -> void:
	_check_items()
	await _enter()
	await _check_kinds()
	await _check_collecting()
	await _check_full_bag()
	await _check_placing()
	await _check_surfaces()
	await _check_rug()
	await _check_wall()
	await _check_every_item()
	await _check_other_maps()
	await _check_saving()
	await _check_damaged_state()


func _check_items() -> void:
	for id in IDS:
		var item := _item(id) as DecorationData
		var piece := item.create() if item != null else null
		_check(piece != null and piece.item == item and item.icon != null and item.category_name() == "Decoração", "%s is a complete decoration" % id)
		if piece != null:
			piece.object().free()


func _enter() -> void:
	await _open(HOUSE)
	_connect()
	await _stand(Vector2(192, 160), DOWN)


func _connect() -> void:
	mover = player.get_node("FurnitureMover")
	placer = player.get_node("DecorationPlacer")
	refusals.clear()
	mover.refused.connect(func(reason: String) -> void: refusals.append(reason))
	placer.refused.connect(func(reason: String) -> void: refusals.append(reason))


# What a click does comes from the item set on the Movable, never from names.
func _check_kinds() -> void:
	for piece in FurnitureState.pieces_of(current_scene):
		_check(piece.is_collectible(), "%s can be stored" % piece.object().name)
	_check(current_scene.factory_decorations.size() == 19, "the house comes with its decorations: %d" % current_scene.factory_decorations.size())


func _check_collecting() -> void:
	var total := _total(&"flower_pot")
	var pot := current_scene.get_node("Furniture/FloorFlower") as Node2D
	await _point_at(_middle(pot))
	_check(hud.feed.hint_for(&"use_item") == "Pegar", "pointing at a decoration offers to pick it up")
	await _store(_middle(pot))
	_check(not _carrying() and not current_scene.has_node("Furniture/FloorFlower") and inventory.bag.count_of(&"flower_pot") == 1, "picking it up and changing slot takes it into the bag")
	_check(_total(&"flower_pot") == total, "and there are as many as before")
	var line := hud.feed.get_node("%Pickups").get_children().back() as Control
	_check(line != null and line.get_meta("item") == &"flower_pot" and (line.find_children("*", "TextureRect", true, false)[0] as TextureRect).texture != null and line.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text) == ["+1", "Vaso de flores"], "a notice shows icon, name and amount")
	var lamp := current_scene.get_node("TableTop/Lamp") as Node2D
	await _store(_middle(lamp))
	_check(inventory.bag.count_of(&"lamp") == 1 and _piece("Nightstand").position == Vector2(145, 88), "what is on a piece is collected without moving it")


func _check_full_bag() -> void:
	var filler := _item(&"wood")
	var before: Array = inventory.bag.to_data()
	while inventory.bag.first_empty() != -1:
		inventory.bag.add(filler, filler.max_stack)
	var barrel := _piece("Barrel")
	refusals.clear()
	await _store(_middle(barrel))
	_check(refusals == ["Sem espaço no inventário"] and barrel.visible and is_instance_valid(barrel) and barrel.is_inside_tree() and barrel.position == Vector2(122, 170) and inventory.bag.count_of(&"barrel") == 0, "with a full bag it stays in the room")
	inventory.bag.load_data(before, load(CATALOG))
	await _wait(2)


func _check_placing() -> void:
	await _hold(&"flower_pot")
	await _point_at(Vector2(160, 150))
	_check(placer.can_place() and hud.feed.hint_for(&"use_item") == "Colocar" and not player.controls_locked, "holding it shows where it would go, and the player can still walk")
	var total := _total(&"flower_pot")
	await _click(Vector2(160, 150), MOUSE_BUTTON_LEFT)
	_check(inventory.bag.count_of(&"flower_pot") == 0 and _total(&"flower_pot") == total and placer.spot == null, "one click puts it down and uses it up")
	var pot := _added(&"flower_pot")
	_check(pot != null and pot.object().position.distance_to(Vector2(160, 152)) <= 8.0, "where the preview was")
	await _store(_middle(pot.object()))
	_check(inventory.bag.count_of(&"flower_pot") == 1 and _total(&"flower_pot") == total, "and it can be collected again")
	# Along the walls and in the corners, with the mouse on the wall.
	for spec in [[Vector2(160, 50), Vector2(0, 80)], [Vector2(60, 150), Vector2(112, 0)], [Vector2(330, 150), Vector2(280, 0)]]:
		await _hold(&"flower_pot")
		await _point_at(spec[0])
		var area := placer.spot.place + Vector2(-4, -5)
		_check(placer.spot.valid and (area.y == 80.0 if spec[1].y == 80.0 else (area.x == 112.0 or area.x == 264.0)), "a pot stands against the wall: %s" % area)
	_check(not hud.get_node("%Hotbar").get_global_rect().intersects(hud.feed.get_node("%Prompt").get_global_rect()), "the hint and the hotbar do not overlap")
	refusals.clear()
	await _point_at(Vector2(182, 80))
	_check(not placer.can_place(), "but not inside the fireplace")
	await _click(Vector2(182, 80), MOUSE_BUTTON_LEFT)
	_check(refusals == [FurnitureLayout.NO_ROOM] and inventory.bag.count_of(&"flower_pot") == 1, "a refused click keeps the item and says why")
	# The hand never gets in the way of furniture.
	var chest := _piece("StorageChest")
	await _click(_middle(chest), MOUSE_BUTTON_LEFT)
	_check(_carrying() and inventory.bag.count_of(&"flower_pot") == 1, "with a decoration in hand, furniture can still be picked up")
	await _wait(3)
	await _press(KEY_ESCAPE)


func _check_surfaces() -> void:
	var table := _movable(_piece("Table"))
	await _hold(&"lamp")
	await _click(_middle(_piece("Table")) + Vector2(0, -4), MOUSE_BUTTON_LEFT)
	var lamp := _added(&"lamp")
	_check(lamp != null and lamp.support == table and lamp.object().position.y > table.object().position.y, "small decorations go on tables, drawn in front")
	await _hold(&"flower_pot")
	await _point_at(_middle(_piece("Table")) + Vector2(0, -4))
	_check(not placer.can_place(), "two cannot share a spot")
	await _click(_middle(_piece("Table")) + Vector2(10, -4), MOUSE_BUTTON_LEFT)
	_check(_added(&"flower_pot").support == table and table.riders().size() == 2, "but fit side by side")


func _check_rug() -> void:
	var map := current_scene as WorldMap
	var rug := current_scene.get_node("Rugs/RugGreen") as Node2D
	await _store(Vector2(176, 112))
	await _wait(2)
	_check(not is_instance_valid(rug) and map.surface_at(Vector2(192, 120)) == &"wood", "collecting the rug bares the floor")
	await _hold(&"rug_green")
	await _click(Vector2(400, 140), MOUSE_BUTTON_LEFT)
	var placed := _added(&"rug_green")
	await _wait(2)
	_check(placed != null and placed.base().end.x == 272.0 and placed.object().get_parent() == map.rugs, "it goes against the wall and under the table")
	_check(map.surface_at(placed.base().get_center()) == &"carpet", "and its footsteps go with it")
	await _point_at(_piece("Table").position + Vector2(8, -5))
	_check(mover.current_aim.source.get_parent() == _piece("Table"), "what is on the rug is picked first")
	await _store(Vector2(250, 152))
	await _hold(&"rug_green")
	await _click(Vector2(192, 119), MOUSE_BUTTON_LEFT)
	_check(_added(&"rug_green").place == Vector2(192, 134), "and back to where it was: %s" % _added(&"rug_green").place)


func _check_wall() -> void:
	var map := current_scene as WorldMap
	var painting := map.get_node("WallDecor/PaintingEgg") as Node2D
	await _store(_middle(painting))
	await _hold(&"painting_egg")
	await _point_at(Vector2(256, 150))
	_check(placer.spot.valid and map.wall_area.encloses(_held_area()), "a painting stays on the wall when the mouse is over the floor")
	await _point_at(Vector2(152, 50))
	_check(not placer.can_place(), "it does not cover a window")
	await _point_at(Vector2(256, 51))
	_check(placer.can_place() and placer.spot.place == Vector2(256, 57), "its original spot is free: %s" % placer.spot.place)
	await _click(Vector2(256, 51), MOUSE_BUTTON_LEFT)
	_check(_added(&"painting_egg").object().get_parent() == map.wall_objects, "and takes it")


# Each decoration goes out and comes back; the totals never change.
func _check_every_item() -> void:
	await _enter()
	var before := {}
	for id in IDS:
		before[id] = _total(id)
	for id in IDS:
		for piece in _all(id):
			_check(FurnitureState.collect(current_scene, piece, inventory.bag).is_empty(), "%s can be collected" % id)
		await _wait(3)
		await _hold(id)
		await _point_at(Vector2(216, 116) if (_item(id) as DecorationData).id not in [&"painting_flowers", &"painting_egg", &"wall_clock"] else Vector2(130, 50))
		var could := placer.can_place()
		_check(placer.try_place() and could and _all(id).size() == 1, "%s can be placed: %s" % [id, placer.spot.reason if placer.spot != null else ""])
		var piece := _all(id)[0] if not _all(id).is_empty() else null
		if piece != null:
			FurnitureState.collect(current_scene, piece, inventory.bag)
		await _wait(3)
		_check(_total(id) == before[id], "%s is neither lost nor duplicated" % id)
	# Emptying the slot in the same moment must not place anything.
	await _hold(&"barrel")
	await _point_at(Vector2(216, 116))
	inventory.bag.take(inventory.selected_index, 1)
	placer.try_place()
	_check(_total(&"barrel") == 0, "nothing is placed from an empty slot")


func _check_other_maps() -> void:
	await _open("res://scenes/levels/farm.tscn")
	_connect()
	inventory.bag.add(_item(&"barrel"), 1)
	await _hold(&"barrel")
	await _click(player.position + Vector2(0, 24), MOUSE_BUTTON_LEFT)
	_check(refusals.is_empty() and inventory.bag.count_of(&"barrel") == 0 and _all(&"barrel").size() == 1, "house decorations can go outside: %s" % [refusals])
	inventory.bag.add(_item(&"painting_egg"), 1)
	await _hold(&"painting_egg")
	await _click(player.position + Vector2(24, 24), MOUSE_BUTTON_LEFT)
	_check(refusals == [DecorationPlacer.WRONG_MAP] and inventory.bag.count_of(&"painting_egg") == 1, "but not what hangs on a wall: %s" % [refusals])
	await _check_outside()


# Everything of the house, on the farm, through a trip, a night and a load.
func _check_outside() -> void:
	await _launch()
	await worlds.request_map_change("res://scenes/levels/farm.tscn", &"from_house", player)
	var map := current_scene as WorldMap
	var ids := {}
	var at := Vector2(200, 190)
	for id: StringName in [&"rug_green", &"table", &"chair", &"dresser", &"bed_blue", &"storage_chest", &"nightstand", &"shelf_low", &"flower_pot", &"lamp", &"log_decor", &"crate_small"]:
		var item := _item(id) as DecorationData
		_check(item.fits_map(map), "%s fits outside" % id)
		inventory.bag.add(item, 1)
		var slot := -1
		for index in inventory.bag.capacity:
			if inventory.bag.stack_at(index) != null and inventory.bag.stack_at(index).item == item:
				slot = index
		var uid: String = inventory.bag.stack_at(slot).ids.back()
		_check(FurnitureState.put(map, item.create(), uid, at, null, inventory.bag), "%s is put down" % id)
		ids[uid] = at
		at.x += 16
	var rug := map.rugs.get_child(0)
	_check(map.rugs.get_child_count() == 1 and rug.name.begins_with("Rug") and map.rugs.z_index < 0, "a rug lies under everything")
	var chest := map.find_children("*", "StorageChest", true, false)[0] as StorageChest
	chest.contents.add(_item(&"wood"), 5)
	await worlds.request_map_change("res://scenes/levels/farmhouse_interior.tscn", &"from_farm", player)
	await session.end_day(player)
	await _launch()
	await worlds.request_map_change("res://scenes/levels/farm.tscn", &"from_house", player)
	map = current_scene
	for uid: String in ids:
		_check(FurnitureState.find(map, uid) != null and FurnitureState.find(map, uid).place == ids[uid], "%s stays where it was left" % uid)
	chest = map.find_children("*", "StorageChest", true, false)[0]
	_check(chest.contents.count_of(&"wood") == 5 and _repeated().is_empty(), "with what the chest held")


func _check_saving() -> void:
	await _launch()
	_connect()
	await _stand(Vector2(192, 160), DOWN)
	var before := {}
	for id in IDS:
		before[id] = _total(id)
	for path in ["Furniture/FloorFlower", "Furniture/Barrel", "TableTop/Lamp"]:
		await _store(_middle(current_scene.get_node(path)))
	var chest := _piece("StorageChest") as StorageChest
	hud.open_storage(chest.contents)
	hud.transfer(inventory.bag, _slot_of(&"barrel"), chest.contents)
	hud.set_open(false)
	_check(chest.contents.count_of(&"barrel") == 1 and inventory.bag.count_of(&"barrel") == 0, "a decoration can be kept in a chest")
	await _hold(&"lamp")
	await _click(_middle(_piece("Table")) + Vector2(0, -4), MOUSE_BUTTON_LEFT)
	var at := _added(&"lamp").place
	await session.end_day(player)
	await _launch()
	_connect()
	var lamp := _added(&"lamp")
	_check(lamp != null and lamp.place == at and lamp.support == _movable(_piece("Table")), "placed decorations come back where they were")
	_check(inventory.bag.count_of(&"flower_pot") == 1 and (_piece("StorageChest") as StorageChest).contents.count_of(&"barrel") == 1, "those in the bag and in the chest too")
	_check(not current_scene.has_node("Furniture/Barrel") and not current_scene.has_node("TableTop/Lamp"), "collected ones do not reappear")
	for id in IDS:
		_check(_total(id) == before[id], "%s: %d after loading, as before" % [id, before[id]])
	# Leaving the house and coming back rebuilds the map from the same state.
	await worlds.request_map_change("res://scenes/levels/farm.tscn", &"from_house", player)
	await worlds.request_map_change(HOUSE, &"from_farm", player)
	for id in IDS:
		_check(_total(id) == before[id], "%s is still the same after a walk outside" % id)


func _check_damaged_state() -> void:
	await _enter()
	var map := current_scene as WorldMap
	map.restore_state({"furniture": {"taken": [["Furniture/Bed"], "nowhere", 3], "added": [{"item": "lamp", "at": [9000, 0]}, {"item": "barrel", "at": "x"}]}})
	_check(map.has_node("Furniture/Bed") and map.has_node("Furniture/StorageChest"), "a damaged save never removes furniture")
	var lamp := _added(&"lamp")
	_check(lamp != null and Rect2(112, 80, 160, 112).encloses(lamp.base()) and _added(&"barrel") != null, "a decoration with a bad position is put back on the floor")
	# State saved before decorations could be collected.
	await _enter()
	(current_scene as WorldMap).restore_state({"furniture": {"places": {"Furniture/Bed": [120, 112], "TableTop/Lamp": [168, 84], "Furniture/Nightstand": [168, 96]}, "entries": {"WakeUp": [140, 108]}}})
	_check(_piece("Bed").position == Vector2(120, 112) and _movable(current_scene.get_node("TableTop/Lamp")).support == _movable(_piece("Nightstand")), "older saves keep their layout")


# Picks up what is under a point and changes the slot, as a player would.
func _store(point: Vector2) -> void:
	for index in inventory.hotbar_size:
		if not inventory.bag.stack_at(index) == null and inventory.bag.stack_at(index).item is ToolData:
			inventory.select(index)
			break
	await _wait(4)
	await _click(point, MOUSE_BUTTON_LEFT)
	_check(_carrying() != (inventory.bag.first_empty() == -1), "something is picked up at %s" % point)
	await _press(KEY_1 + (inventory.selected_index + 1) % 2)
	await _wait(4)


func _hold(id: StringName) -> void:
	var from := _slot_of(id)
	if from >= inventory.hotbar_size:
		inventory.bag.move(from, inventory.hotbar_size - 1)
		from = inventory.hotbar_size - 1
	inventory.select(from)
	await _wait(4)


func _slot_of(id: StringName) -> int:
	for index in inventory.bag.capacity:
		var stack := inventory.bag.stack_at(index)
		if stack != null and stack.item.id == id:
			return index
	return -1


func _all(id: StringName) -> Array[Movable]:
	return FurnitureState.pieces_of(current_scene).filter(func(piece: Movable) -> bool: return piece.is_collectible() and piece.item.id == id)


func _added(id: StringName) -> Movable:
	for piece in _all(id):
		if piece.added:
			return piece
	return null


# In the room, in the bag and in the chest.
func _total(id: StringName) -> int:
	return _all(id).size() + inventory.bag.count_of(id) + (_piece("StorageChest") as StorageChest).contents.count_of(id)


func _held_area() -> Rect2:
	return placer._piece.footprint_at(placer.spot.place)


func _piece(id: String) -> Node2D:
	return _object("Furniture/" + id)


func _movable(object: Node2D) -> Movable:
	return object.get_node("Movable")


func _middle(object: Node2D) -> Vector2:
	return Selection.visual(object).get_center()
