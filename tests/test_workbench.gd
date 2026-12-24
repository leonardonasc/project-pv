extends "res://tests/support.gd"
## The workbench: a piece of furniture that, for now, only says crafting is not ready.

const HOUSE := "res://scenes/levels/farmhouse_interior.tscn"
const FARM := "res://scenes/levels/farm.tscn"
const BENCH := &"workbench"
const NOTICE := "A fabricação ainda não está disponível"

var placer: DecorationPlacer
var refusals: Array[String] = []


func _play() -> void:
	_check_item()
	await _check_in_house()
	await _check_blocking()
	await _check_way_around()
	await _check_interaction()
	await _check_collecting()
	await _check_outdoors()
	await _check_old_save()


func _check_item() -> void:
	var item := _item(BENCH) as DecorationData
	var piece := item.create() if item != null else null
	_check(piece != null and piece.item == item and item.icon != null and item.display_name == "Bancada", "the workbench is a complete decoration")
	if piece != null:
		_check(not piece.has_surface(), "nothing goes on top of it")
		piece.object().free()


func _check_in_house() -> void:
	await _launch()
	_connect()
	var map := current_scene as WorldMap
	var bench := _bench()
	_check(map.map_id == &"farmhouse" and bench != null and _count() == 1, "the house comes with one workbench")
	for other in FurnitureState.pieces_of(map):
		if other != bench and other.support == null and other.kind == Movable.Kind.FLOOR:
			_check(not other.base().intersects(bench.base()), "it does not overlap %s" % other.object().name)
	var spot := FurnitureLayout.new(map, bench, player).spot_of(bench.home, null)
	_check(spot.valid, "its place follows the furniture rules: %s" % spot.reason)


func _check_blocking() -> void:
	var at := _bench().object().position
	# Walking left, into its right side.
	await _stand(at + Vector2(30, -2), LEFT)
	_key(KEY_A, true)
	await _wait(60)
	_key(KEY_A, false)
	await _wait(2)
	_check(player.position.x > at.x + 7.0 and player.position.x < at.x + 20.0, "the player walks up to it and stops: %s" % player.position)


# Walks the whole way around it, against the wall too, and uses it from every side.
func _check_way_around() -> void:
	var bench := _bench()
	var body := bench.body_at(Vector2.ZERO)
	var art := Selection.visual(bench.object())
	_check(body.size.y <= 8.0 and body.size.x <= art.size.x and body.end.y <= 0.0, "only its base is solid: %s" % body)
	var at := bench.object().position
	await _stand(at + Vector2(15, 5), LEFT)
	for step: Array in [[KEY_W, Vector2(15, -9)], [KEY_A, Vector2(-15, -9)], [KEY_S, Vector2(-15, 5)], [KEY_D, Vector2(15, 5)]]:
		var goal: Vector2 = at + step[1]
		var axis := 1 if step[0] in [KEY_W, KEY_S] else 0
		var way := signf(goal[axis] - player.position[axis])
		_key(step[0], true)
		for _i in 90:
			await physics_frame
			if (goal[axis] - player.position[axis]) * way <= 0.0:
				break
		_key(step[0], false)
		await _wait(2)
		_check((goal[axis] - player.position[axis]) * way <= 1.0, "nothing blocks the way around it: %s, going to %s" % [player.position - at, step[1]])
	var notice := hud.feed.get_node("%Notice") as Label
	for side: Array in [[Vector2(15, -2), LEFT], [Vector2(0, 5), UP], [Vector2(-15, -2), RIGHT], [Vector2(0, -9), DOWN]]:
		notice.text = ""
		await _stand(at + side[0], side[1])
		await _interact_at(_middle(bench))
		_check(notice.text == NOTICE, "it can be used from %s" % side[0])
	notice.text = ""


func _check_interaction() -> void:
	var bench := _bench()
	await _stand(bench.object().position + Vector2(20, 2), LEFT)
	await _point_at(_middle(bench))
	_check(hud.feed.hint_for(&"interact") == "Usar bancada", "pointing at it offers to use it")
	var notice := hud.feed.get_node("%Notice") as Label
	_check(notice.text != NOTICE, "no notice before using it")
	await _interact_at(_middle(bench))
	_check(notice.text == NOTICE and notice.modulate.a > 0.9, "using it says crafting is not available")
	_check(not hud.is_open() and not hud.dialog.visible and not hud.shop.visible and not hud.dialogue.visible and not player.controls_locked and not clock.is_paused(), "and opens nothing")


func _check_collecting() -> void:
	var home := _bench().place
	var uid := _bench().uid
	await _collect()
	_check(_carrying() and _bench() == null and inventory.bag.count_of(BENCH) == 1, "a left click takes it to the hand")
	await _click(_aim_for(placer._piece, Vector2(164, 128)), MOUSE_BUTTON_LEFT)
	await _wait(3)
	var bench := _bench()
	_check(bench != null and bench.place != home and bench.uid == uid and _count() == 1, "it is put down elsewhere in the house, the same one: %s" % [refusals])
	if bench == null:
		return
	var at := bench.place
	await worlds.request_map_change(FARM, &"from_house", player)
	await worlds.request_map_change(HOUSE, &"from_farm", player)
	_check(_bench() != null and _bench().place == at and _count() == 1, "it is still there after a walk outside")
	await session.end_day(player)
	await _launch()
	_connect()
	_check(_bench() != null and _bench().place == at and _bench().uid == uid and _count() == 1 and _repeated().is_empty(), "and after closing the game")


func _check_outdoors() -> void:
	await _stand(_bench().object().position + Vector2(20, 2), LEFT)
	var uid := _bench().uid
	await _collect()
	await worlds.request_map_change(FARM, &"from_house", player)
	_connect()
	await _wait(3)
	_check(_bench() == null and inventory.bag.count_of(BENCH) == 1, "it goes outside in the bag")
	await _hold()
	await _click(player.position + Vector2(24, 24), MOUSE_BUTTON_LEFT)
	await _wait(3)
	var bench := _bench()
	_check(bench != null and bench.uid == uid and _count() == 1, "it can be put down outdoors: %s" % [refusals])
	if bench == null:
		return
	var at := bench.place
	var notice := hud.feed.get_node("%Notice") as Label
	notice.text = ""
	await _stand(at + Vector2(0, 12), UP)
	await _interact_at(_middle(bench))
	_check(notice.text == NOTICE, "and used there")
	await worlds.request_map_change(HOUSE, &"from_farm", player)
	_check(_bench() == null and _count() == 0, "the house does not grow another one")
	await session.end_day(player)
	await _launch()
	_check(_bench() == null, "nor does loading")
	await worlds.request_map_change(FARM, &"from_house", player)
	_check(_bench() != null and _bench().place == at and _bench().uid == uid and _count() == 1 and _repeated().is_empty(), "and it stays where it was left")


# State saved before the workbench existed: it moved some furniture and knows nothing of it.
func _check_old_save() -> void:
	await _open(HOUSE)
	var map := current_scene as WorldMap
	map.restore_state({"harvested": [], "chests": {}, "furniture": {"format": 4, "places": {"Furniture/ChairLeft": [164, 150, 0]}, "states": {}, "entries": {}, "taken": ["Furniture/Barrel"], "added": []}})
	var bench := _bench()
	_check(bench != null and bench.place == bench.home and _count() == 1, "an older save shows the workbench in its place")
	_check(_object("Furniture/ChairLeft").position == Vector2(164, 150) and _object("Furniture/Barrel") == null, "and keeps the rest of its layout")
	var state: Dictionary = JSON.parse_string(JSON.stringify(map.capture_state()))
	await _open(HOUSE)
	(current_scene as WorldMap).restore_state(state)
	_check(_bench() != null and _count() == 1 and _repeated().is_empty(), "saving it again adds nothing")


func _connect() -> void:
	placer = player.get_node("DecorationPlacer")
	refusals.clear()
	for source: Node2D in [player.get_node("FurnitureMover"), placer]:
		source.refused.connect(func(reason: String) -> void: refusals.append(reason))


func _collect() -> void:
	inventory.select(0)
	await _wait(3)
	await _click(_middle(_bench()), MOUSE_BUTTON_LEFT)
	await _wait(4)


func _hold() -> void:
	for index in inventory.bag.capacity:
		var stack := inventory.bag.stack_at(index)
		if stack != null and stack.item.id == BENCH:
			if index >= inventory.hotbar_size:
				inventory.bag.move(index, inventory.hotbar_size - 1)
				index = inventory.hotbar_size - 1
			inventory.select(index)
			break
	await _wait(4)


func _bench() -> Movable:
	for piece in FurnitureState.pieces_of(current_scene):
		if piece.is_collectible() and piece.item.id == BENCH:
			return piece
	return null


# On this map and in the bag.
func _count() -> int:
	return FurnitureState.pieces_of(current_scene).filter(func(piece: Movable) -> bool: return piece.is_collectible() and piece.item.id == BENCH).size() + inventory.bag.count_of(BENCH)


func _middle(piece: Movable) -> Vector2:
	return Selection.visual(piece.object()).get_center()
