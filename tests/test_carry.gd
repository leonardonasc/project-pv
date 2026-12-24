extends "res://tests/support.gd"
## An object is in exactly one place: the world, the bag or a chest. Includes
## the two bugs found by playing: the rug that came back twice and items lost with a full
## bag.

const HOUSE := "res://scenes/levels/farmhouse_interior.tscn"
const FARM := "res://scenes/levels/farm.tscn"
const NO_ROOM := "Sem espaço no inventário"

var mover: FurnitureMover
var placer: DecorationPlacer
var refusals: Array[String] = []


func _play() -> void:
	_check_atomic_bag()
	await _check_rug_regression()
	await _check_old_save()
	await _check_full_bag_regression()
	await _check_walking()
	await _check_riders()
	await _check_room_for_all()
	await _check_chest()
	await _check_bed()
	await _check_rotation()
	await _check_fast_clicks()
	await _check_leaving()
	await _check_random_play()


func _check_atomic_bag() -> void:
	var bag := Inventory.new(2)
	var wood := _item(&"wood")
	bag.add(wood, 95)
	bag.add(_item(&"stone"), 99)
	var before := bag.to_data()
	_check(not bag.add_all([ItemStack.new(wood, 4), ItemStack.new(wood, 1)]) and bag.to_data() == before, "what does not fit together is not added at all")
	_check(bag.add_all([ItemStack.new(wood, 4)]) and bag.count_of(&"wood") == 99, "room left in a stack counts")
	var chest := Inventory.new(1)
	var barrels := Inventory.new(2)
	barrels.add(_item(&"loot_barrel"), 1, {"seed": 7})
	barrels.add(_item(&"loot_barrel"), 1, {"seed": 8})
	barrels.move(1, 0)
	_check(barrels.stack_at(1).data.seed == 8, "two of a kind that do not stack keep their places")
	barrels.move(1, 0, -1, chest)
	var copy := Inventory.new(1)
	copy.load_data(JSON.parse_string(JSON.stringify(chest.to_data())), load(CATALOG))
	_check(int(copy.stack_at(0).data.seed) == 8 and barrels.stack_at(1) == null, "an object keeps its state through a chest and a save")


func _check_rug_regression() -> void:
	await _enter()
	var before := _total(&"rug_green")
	await _store(Vector2(176, 112))
	await _hold(&"rug_green")
	await _click(Vector2(216, 119), MOUSE_BUTTON_LEFT)
	_check(_all(&"rug_green").size() == 1 and _total(&"rug_green") == before, "the rug is placed again")
	for _trip in 2:
		await worlds.request_map_change(FARM, &"from_house", player)
		await worlds.request_map_change(HOUSE, &"from_farm", player)
		_check(_total(&"rug_green") == before, "leaving and coming back does not duplicate it: %d" % _total(&"rug_green"))


# The save written by the version with the bug: the rug was placed, but never noted as taken.
func _check_old_save() -> void:
	var old := {"added": [{"at": [184.0, 142.0], "item": "rug_green"}, {"at": [220.0, 117.0], "item": "flower_pot"}], "places": {}, "taken": ["Furniture/LogA", "TableTop/FlowerPot"], "entries": {}}
	await _load_old([], {"furniture": old})
	_check(_all(&"rug_green").size() == 1 and _all(&"rug_green")[0].place == Vector2(184, 142), "a save with the bug opens with a single rug, where it was put")
	_check(_all(&"flower_pot").size() == 2, "and nothing else is taken away")
	# The copy can also be in the bag, or in a chest, with the original on the floor.
	for place in ["bag", "chest"]:
		var kept := [{"id": "rug_green", "quantity": 1}, {"id": "log_decor", "quantity": 1}, {"id": "wall_clock", "quantity": 3}, {"id": "fence", "quantity": 4}]
		await _load_old(kept if place == "bag" else [], {"chests": {"house_chest": kept if place == "chest" else []}, "furniture": {"added": [{"at": [184.0, 142.0], "item": "rug_green"}], "places": {}, "taken": ["Furniture/LogA"], "entries": {}}})
		_check(_total(&"rug_green") == 1 and _total(&"log_decor") == _logs() and _total(&"wall_clock") == 1, "with copies in the %s, one of each is left" % place)
		_check(_total(&"fence") == 4, "and what did not come from the house is kept")
		_check(FileAccess.file_exists(session.save_path.get_basename() + session.OLD_COPY), "the old save is copied first")
		await session.end_day(player)
		await _launch()
		_check(_total(&"rug_green") == 1 and _total(&"wall_clock") == 1 and _repeated().is_empty(), "and it stays so")
	_delete_saves()
	session.saving_enabled = false


# How many logs the scene brings.
func _logs() -> int:
	var house := (load(HOUSE) as PackedScene).instantiate()
	var found := house.find_children("*", "Movable", true, false).filter(func(piece: Movable) -> bool: return piece.item != null and piece.item.id == &"log_decor").size()
	house.free()
	return found


func _load_old(bag: Array, house: Dictionary) -> void:
	_delete_saves()
	SaveFile.new(session.save_path).write({"clock": {"day": 5}, "player": {"bag": bag}, "maps": {"farmhouse": house}})
	await _launch()
	_connect()


func _check_full_bag_regression() -> void:
	await _enter()
	_fill_bag(0)
	var before := _census()
	for piece in FurnitureState.pieces_of(current_scene):
		var object := piece.object()
		var at := piece.place
		refusals.clear()
		await _pick(Selection.visual(object).get_center(), false)
		_check(refusals == [NO_ROOM] and object.visible and object.is_inside_tree() and piece.place == at, "%s stays with a full bag: %s" % [object.name, refusals])
	_check(_census() == before, "nothing is lost with a full bag")


func _check_walking() -> void:
	await _enter()
	var at := _object("Furniture/Barrel").position
	await _pick(_middle(_object("Furniture/Barrel")))
	var held := player.get_node("HeldItem") as HeldItemView
	_check(held.visible and player.carrying and player.sprite.animation.begins_with("carry_idle"), "a small object is held above the head, arms up: %s" % player.sprite.animation)
	_check(inventory.selected_index < inventory.hotbar_size and inventory.selected_item() == _item(&"barrel"), "and is already in the active slot")
	var from := player.position
	_key(KEY_W, true)
	await _wait(20)
	_check(player.sprite.animation == &"carry_walk_up", "the arms stay up on the way: %s" % player.sprite.animation)
	_key(KEY_W, false)
	await _wait(2)
	_check(player.position.y < from.y - 5 and _carrying(), "the player walks with it")
	_check(not tools.try_use(), "and uses no tool meanwhile")
	var chosen := inventory.selected_index
	await _press(KEY_1)
	await _wait(4)
	_check(not held.visible and not player.carrying and inventory.bag.count_of(&"barrel") == 1, "another slot just leaves it in the bag")
	inventory.select(chosen)
	await _wait(4)
	_check(held.visible and hud.feed.hint_for(&"ui_cancel") != "Devolver", "coming back to it, it is an item like any other")
	await _stand(Vector2(160, 150), DOWN)
	await _click(_aim_for(placer._piece, at), MOUSE_BUTTON_LEFT)
	_check(_object("Furniture/Barrel").position == at, "and can be placed")
	# Standing where it was, Esc cannot return it on top of the player.
	await _pick(_middle(_object("Furniture/Barrel")))
	await _stand(at + Vector2(0, -2), DOWN)
	refusals.clear()
	await _press(KEY_ESCAPE)
	_check(refusals == [DecorationPlacer.ORIGIN_TAKEN] and _carrying() and inventory.bag.count_of(&"barrel") == 1, "it is not put back on the player: %s" % [refusals])
	await _stand(Vector2(160, 150), DOWN)
	await _press(KEY_ESCAPE)
	_check(_object("Furniture/Barrel") != null and _object("Furniture/Barrel").position == at, "but it is from anywhere else")
	inventory.bag.add(_item(&"potato"), 1)
	await _hold(&"potato")
	_check(held.visible and player.carrying, "crops are held up too")
	inventory.bag.remove(&"potato", 1)
	await _wait(3)
	_check(not held.visible and not player.carrying, "until there are none")


func _check_riders() -> void:
	await _enter()
	var gap := _movable("TableTop/Lamp").place - _movable("Furniture/Nightstand").place
	await _pick(_middle(_object("Furniture/Nightstand")))
	_check(inventory.bag.count_of(&"nightstand") == 1 and inventory.bag.count_of(&"lamp") == 1 and _object("TableTop/Lamp") == null, "what is on top is taken along")
	await _click(_aim_for(placer._piece, Vector2(215, 112)), MOUSE_BUTTON_LEFT)
	var lamp := _movable("TableTop/Lamp")
	var stand := _movable("Furniture/Nightstand")
	_check(not _carrying() and lamp.support == stand and lamp.place - stand.place == gap and inventory.bag.count_of(&"lamp") == 0, "and is placed with it, in the same spot")
	await _store(_middle(stand.object()))
	await _hold(&"nightstand")
	await _click(_aim_for(placer._piece, Vector2(215, 112)), MOUSE_BUTTON_LEFT)
	_check(_object("Furniture/Nightstand") != null and inventory.bag.count_of(&"lamp") == 1, "after a slot change each one is an item of its own")


func _check_room_for_all() -> void:
	await _enter()
	_fill_bag(1)
	var before := _census()
	var stand := _movable("Furniture/Nightstand")
	var lamp := _movable("TableTop/Lamp")
	var places := [stand.place, lamp.place]
	refusals.clear()
	await _pick(_middle(stand.object()), false)
	_check(refusals == [NO_ROOM] and [stand.place, lamp.place] == places and lamp.support == stand and _census() == before, "with room for only one of the two, nothing moves: %s" % [refusals])
	_check((hud.feed.get_node("%Notice") as Label).text == NO_ROOM, "and the player is told")
	# A stack that still has room is enough for the second.
	inventory.bag.take(23, 99)
	inventory.bag.add(_item(&"lamp"), 1)
	inventory.bag.take(22, 99)
	refusals.clear()
	await _store(_middle(stand.object()))
	_check(refusals.is_empty() and inventory.bag.count_of(&"lamp") == 2 and inventory.bag.count_of(&"nightstand") == 1, "stacks with room are used")


func _check_chest() -> void:
	await _enter()
	var chest := _object("Furniture/StorageChest") as StorageChest
	var home := chest.position
	chest.contents.add(_item(&"wood"), 7)
	chest.contents.add(_item(&"lamp"), 1)
	var kept := chest.contents.to_data()
	await _store(_middle(chest))
	_check(inventory.bag.count_of(&"storage_chest") == 1 and _object("Furniture/StorageChest") == null and _repeated().is_empty(), "a chest goes into the bag")
	await _hold(&"storage_chest")
	_check(inventory.bag.stack_at(7).data.contents == kept, "with what is inside")
	await session.end_day(player)
	_connect()
	await _stand(Vector2(192, 160), DOWN)
	await _hold(&"storage_chest")
	await _click(_aim_for(placer._piece, home), MOUSE_BUTTON_LEFT)
	chest = _object("Furniture/StorageChest") as StorageChest
	_check(chest != null and chest.contents.to_data() == JSON.parse_string(JSON.stringify(kept)) or _same(chest.contents.to_data(), kept), "and it is all there when placed again")
	inventory.bag.add(_item(&"storage_chest"), 1)
	var slot := range(24).filter(func(index: int) -> bool: return inventory.bag.stack_at(index) != null and inventory.bag.stack_at(index).item.id == &"storage_chest")[0] as int
	_check(not inventory.bag.move(slot, 10, -1, chest.contents) and chest.contents.add(_item(&"storage_chest"), 1) == 1, "a chest does not go into another")
	await worlds.request_map_change(FARM, &"from_house", player)
	await worlds.request_map_change(HOUSE, &"from_farm", player)
	_connect()
	_check(_same((_object("Furniture/StorageChest") as StorageChest).contents.to_data(), kept), "and keeps everything through a trip")


# Numbers come back from a file as decimals.
func _same(one: Array, other: Array) -> bool:
	return JSON.stringify(JSON.parse_string(JSON.stringify(one))) == JSON.stringify(JSON.parse_string(JSON.stringify(other)))


func _check_bed() -> void:
	await _enter()
	await _store(_middle(current_scene.get_node("Furniture/Bed")))
	_check(inventory.bag.count_of(&"bed_blue") == 1 and not current_scene.has_node("Furniture/Bed"), "the bed can be stored")
	await session.end_day(player)
	mover = null
	_check(player.position == (current_scene.get_node("EntryPoints/Start") as Node2D).position and _all(&"bed_blue").is_empty(), "without a bed the day still starts, by the door")
	_connect()
	await _stand(Vector2(192, 160), DOWN)
	await _hold(&"bed_blue")
	await _click(Vector2(124, 90), MOUSE_BUTTON_LEFT)
	var wake := current_scene.get_node("EntryPoints/WakeUp") as EntryPoint
	_check(_all(&"bed_blue").size() == 1 and wake.beside == _all(&"bed_blue")[0].object(), "placed again, it is where the player will wake")
	await session.end_day(player)
	wake = current_scene.get_node("EntryPoints/WakeUp")
	_check(player.position == wake.position and wake.beside != null and wake.position.distance_to(wake.beside.position) < 40.0, "also after the night: %s" % player.position)
	_connect()
	await _interact_at(_middle(wake.beside))
	_check(hud.dialog.visible, "and it can be slept in")
	await _press(KEY_ESCAPE)


func _check_rotation() -> void:
	await _enter()
	var home := _movable("Furniture/ChairLeft").place
	var side := _movable("Furniture/ChairLeft").facing
	await _pick(_middle(_object("Furniture/ChairLeft")))
	_check(hud.feed.hint_for(&"rotate_object") == "Girar", "a piece with more sides offers to turn")
	var regions := []
	for _turn in 4:
		regions.append(Selection.sprite_of(placer._piece.object()).region_rect)
		await _press(KEY_R)
	_check(regions.size() == 4 and regions.all(func(region: Rect2) -> bool: return regions.count(region) == 1) and placer._piece.facing == side, "R goes through the four sides")
	await _press(KEY_R)
	await _press(KEY_ESCAPE)
	_check(_movable("Furniture/ChairLeft").facing == side and _movable("Furniture/ChairLeft").place == home, "Esc brings the original side back")
	# The bed lies down: drawing, floor, collision and preview all change.
	await _pick(_middle(_object("Furniture/Bed")))
	await _press(KEY_R)
	await _point_at(Vector2(192, 125))
	_check(placer._piece.footprint_at(Vector2.ZERO).size == Vector2(30, 15) and placer.spot.valid, "the bed takes other floor lying down: %s" % placer.spot.reason)
	await _point_at(Vector2(128, 168))
	_check(not placer.spot.valid, "the place is checked again for the new side")
	await _click(Vector2(192, 125), MOUSE_BUTTON_LEFT)
	await _wait(2)
	var bed := _movable("Furniture/Bed")
	var at := bed.place
	_check(not _carrying() and bed.facing == 1 and Selection.shape_rect(bed.object()).size == Vector2(30, 16) and Selection.shape_rect(bed.object().get_node("InteractionPoint")).size == Vector2(30, 16), "collision and use follow")
	await worlds.request_map_change(FARM, &"from_house", player)
	await worlds.request_map_change(HOUSE, &"from_farm", player)
	_connect()
	bed = _movable("Furniture/Bed")
	_check(bed.facing == 1 and bed.place == at and Selection.shape_rect(bed.object()).size == Vector2(30, 16), "the side is kept: %s" % bed.place)
	await _stand(Vector2(192, 160), DOWN)
	refusals.clear()
	await _pick(_middle(_object("Furniture/Table")))
	await _press(KEY_R)
	_check(refusals == [FurniturePreview.NO_FACINGS], "a piece drawn from one side only says so")
	await _press(KEY_ESCAPE)
	# What stands on a turned surface.
	await _enter()
	var stand := _movable("Furniture/Dresser")
	var pot := _movable("TableTop/FlowerPot")
	pot.set_place(pot.place + Vector2(3, 0), stand)
	var turned := FacingData.new()
	turned.region = Rect2(112, 120, 16, 16)
	turned.offset = Vector2(-8, -16)
	turned.body = Rect2(-5, -9, 10, 8)
	turned.surface_width = 10.0
	turned.surface_height = 14.0
	stand.facing_set = FacingSet.new()
	stand.facing_set.facings = [turned, turned]
	stand.set_facing(1)
	_check(pot.support == stand and pot.place == stand.surface_point(1.0, stand.place), "what is on top moves to the new surface: %s" % (pot.place - stand.place))


func _check_fast_clicks() -> void:
	await _enter()
	var before := _census()
	var lamp := _middle(current_scene.get_node("TableTop/Lamp"))
	await _point_at(lamp)
	for _click_again in 6:
		await _click_screen(root.get_canvas_transform() * lamp, MOUSE_BUTTON_LEFT)
	await _press(KEY_ESCAPE)
	_check(_census() == before, "fast clicks change no total")
	await _store(_middle(current_scene.get_node("Furniture/Barrel")))
	await _hold(&"barrel")
	await _point_at(Vector2(216, 116))
	for _click_again in 4:
		await _click_screen(root.get_canvas_transform() * Vector2(216, 116), MOUSE_BUTTON_LEFT)
		await _press(KEY_1)
		await _press(KEY_8)
	await _press(KEY_ESCAPE)
	_check(_census() == before, "nor do clicks while changing slots")


func _check_leaving() -> void:
	await _enter()
	var before := _census()
	await _pick(_middle(_object("Furniture/Barrel")))
	await worlds.request_map_change(FARM, &"from_house", player)
	await _wait(3)
	_check(not _carrying() and inventory.bag.count_of(&"barrel") == 1, "leaving with an object in the hands takes it along")
	await worlds.request_map_change(HOUSE, &"from_farm", player)
	_check(_census() == before and _object("Furniture/Barrel") == null, "and none is left behind")
	_connect()
	await session.end_day(player)
	_check(_census() == before and inventory.bag.count_of(&"barrel") == 1, "the same after a night")


# Ten seconds of anything, with the bag almost full, counting after every step.
func _check_random_play() -> void:
	seed(20)
	await _enter()
	_fill_bag(2)
	var before := _census()
	var until := Time.get_ticks_msec() + 10000
	var steps := 0
	var log: Array[String] = []
	while Time.get_ticks_msec() < until and _census() == before and _repeated().is_empty():
		steps += 1
		var dice := randf()
		var held := range(inventory.bag.capacity).filter(func(index: int) -> bool: return inventory.bag.stack_at(index) != null and inventory.bag.stack_at(index).item is DecorationData)
		if dice < 0.2 and not held.is_empty():
			log.append("hold")
			inventory.bag.move(held.pick_random(), 7)
			inventory.select(7)
			await _wait(3)
		elif dice < 0.65:
			var piece: Movable = FurnitureState.pieces_of(current_scene).pick_random()
			var at := _middle(piece.object()) if randf() < 0.5 else Vector2(randf_range(100, 285), randf_range(30, 190))
			log.append("click %s" % at)
			await _click(at, MOUSE_BUTTON_LEFT)
		elif dice < 0.8:
			log.append("slot")
			await _press(KEY_1 + randi_range(0, 7))
		elif dice < 0.9:
			log.append("turn")
			await _press(KEY_R)
		elif dice < 0.95:
			log.append("cancel")
			await _press(KEY_ESCAPE)
		else:
			log.append("trip")
			await worlds.request_map_change(FARM, &"from_house", player)
			await worlds.request_map_change(HOUSE, &"from_farm", player)
	_check(_census() == before and _repeated().is_empty(), "random play never changes a total nor repeats an identity: %s" % [log.slice(-6)])
	_check(steps > 30, "enough was tried: %d" % steps)


func _enter() -> void:
	worlds.map_states = {}
	clock.load_state({})
	await _open(HOUSE)
	_connect()
	await _stand(Vector2(192, 160), DOWN)


func _connect() -> void:
	mover = player.get_node("FurnitureMover")
	placer = player.get_node("DecorationPlacer")
	refusals.clear()
	if not mover.refused.is_connected(_on_refused):
		mover.refused.connect(_on_refused)
		placer.refused.connect(_on_refused)


func _on_refused(reason: String) -> void:
	refusals.append(reason)


func _pick(point: Vector2, works := true) -> void:
	inventory.select(0)
	await _wait(4)
	await _click(point, MOUSE_BUTTON_LEFT)
	_check(_carrying() == works, "something is picked up at %s" % point)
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
	await _wait(5)


func _fill_bag(free: int) -> void:
	var wood := _item(&"wood")
	while inventory.bag.first_empty() != -1:
		inventory.bag.add(wood, wood.max_stack)
	for index in free:
		inventory.bag.take(23 - index, 99)


# How many of each decoration there are, wherever they are.
func _census() -> Dictionary:
	var found := {}
	for piece in FurnitureState.pieces_of(current_scene):
		if piece.is_collectible():
			found[piece.item.id] = found.get(piece.item.id, 0) + 1
	var bags: Array[Inventory] = [inventory.bag]
	for index in inventory.bag.capacity:
		var packed := inventory.bag.stack_at(index)
		if packed != null and packed.data.get("contents") is Array:
			var inside := Inventory.new(packed.data.contents.size())
			inside.load_data(packed.data.contents, load(CATALOG))
			bags.append(inside)
	for chest: StorageChest in current_scene.find_children("*", "StorageChest", true, false):
		bags.append(chest.contents)
	for bag in bags:
		for index in bag.capacity:
			var stack := bag.stack_at(index)
			if stack != null and stack.item is DecorationData:
				found[stack.item.id] = found.get(stack.item.id, 0) + stack.quantity
	return found


func _total(id: StringName) -> int:
	return _census().get(id, 0)


func _all(id: StringName) -> Array[Movable]:
	return FurnitureState.pieces_of(current_scene).filter(func(piece: Movable) -> bool: return piece.is_collectible() and piece.item.id == id)


func _movable(path: String) -> Movable:
	return _object(path).get_node("Movable")


func _middle(object: Node2D) -> Vector2:
	return Selection.visual(object).get_center()
