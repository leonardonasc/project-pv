extends "res://tests/support.gd"
## Moving furniture in the house: picking up, preview, rules, collisions and saving.

const HOUSE := "res://scenes/levels/farmhouse_interior.tscn"

var mover: FurnitureMover
var placer: DecorationPlacer
var refusals: Array[String] = []


func _play() -> void:
	await _enter()
	await _check_pick_and_cancel()
	await _check_moving()
	await _check_homes()
	await _check_walls()
	await _check_rules()
	await _check_surfaces()
	await _check_bed()
	await _check_access()
	await _check_tools()
	await _check_other_maps()
	await _check_saving()


func _enter() -> void:
	await _open(HOUSE)
	_connect()
	await _stand(Vector2(192, 160), DOWN)


func _connect() -> void:
	mover = player.get_node("FurnitureMover")
	placer = player.get_node("DecorationPlacer")
	for source: Node2D in [mover, placer]:
		source.refused.connect(func(reason: String) -> void: refusals.append(reason))


func _check_pick_and_cancel() -> void:
	var chair := _piece("ChairLeft")
	var at := chair.position
	await _point_at(_middle(chair))
	_check(hud.feed.hint_for(&"use_item") == "Pegar" and mover.current_aim.source.get_parent() == chair, "pointing at furniture offers to pick it up")
	await _click(_middle(chair), MOUSE_BUTTON_LEFT)
	await _wait(4)
	_check(_carrying() and inventory.selected_item() == _item(&"chair") and not player.controls_locked and not clock.is_paused(), "a left click takes it to the hand, and the game goes on")
	_check(_piece("ChairLeft") == null and not _solid(at + Vector2(0, -4)), "it leaves the room at once")
	_check(not player.carrying and not (player.get_node("HeldItem") as Node2D).visible, "furniture is not lifted above the head")
	_check(hud.feed.hint_for(&"ui_cancel") == "Devolver", "the way back is shown")
	await _point_at(at + Vector2(-88, 10))
	_check(hud.feed.hint_for(&"use_item") == "Colocar" and placer.spot.valid and placer.spot.place != at, "the preview follows the mouse")
	await _click_screen(hud.settings_button.get_global_rect().get_center(), MOUSE_BUTTON_LEFT)
	_check(_carrying(), "clicks on the interface place nothing")
	if player.controls_locked:
		await _press(KEY_ESCAPE)
	await _wait(3)
	_check(_carrying() and not player.controls_locked, "closing a window keeps it in the hand")
	await _press(KEY_ESCAPE)
	await _wait(2)
	_check(not _carrying() and _piece("ChairLeft").position == at and inventory.bag.count_of(&"chair") == 0, "Esc puts it back where it was")
	_check(_solid(at + Vector2(0, -4)), "with its collision")


func _check_moving() -> void:
	var from := _piece("ChairLeft").position
	await _move("ChairLeft", Vector2(164, 150))
	_check(_piece("ChairLeft").position == Vector2(164, 150) and not _carrying(), "a second click puts it down: %s" % _piece("ChairLeft").position)
	await _move("ChairLeft", Vector2(166, 148))
	_check(_piece("ChairLeft").position == Vector2(164, 150), "positions snap to the grid")
	await _wait(2)
	_check(_solid(Vector2(164, 147)) and not _solid(from + Vector2(0, -4)), "the collision goes with it")
	await _move("ChairLeft", from + Vector2(2, -2))
	_check(_piece("ChairLeft").position == from, "it goes back exactly where it was")
	await _move("ChairLeft", Vector2(164, 150))


# Every piece, moved away, must be able to return to where the scene put it.
func _check_homes() -> void:
	for piece in FurnitureState.pieces_of(current_scene):
		var home := piece.place
		var on := piece.support
		if on != null or piece.home != home:
			continue
		piece.set_place(Vector2(192, 900))
		await _wait(2)
		var spot := FurnitureLayout.new(current_scene, piece, player).spot_at(home + Vector2(2, 1), Vector2.ZERO)
		_check(spot.valid and spot.place == home, "%s can return to its original place: %s %s" % [piece.object().name, spot.place, spot.reason])
		piece.set_place(home)
	await _wait(2)


# Along each wall and in the corners, with the mouse far into the wall.
func _check_walls() -> void:
	for piece in FurnitureState.pieces_of(current_scene):
		if piece.kind != Movable.Kind.FLOOR and piece.kind != Movable.Kind.RUG and piece.kind != Movable.Kind.SMALL:
			continue
		var layout := FurnitureLayout.new(current_scene, piece, player)
		var room := Rect2(112, 80, 160, 93)
		var name := piece.object().name
		var touching := func(point: Vector2) -> Rect2: return piece.footprint_at(layout.spot_at(point, Vector2.ZERO).place)
		var top: Rect2 = touching.call(Vector2(200, 20))
		var left: Rect2 = touching.call(Vector2(40, 130))
		var right: Rect2 = touching.call(Vector2(340, 130))
		_check(top.position.y == room.position.y and left.position.x == room.position.x and right.end.x == room.end.x, "%s stops against the walls: %s %s %s" % [name, top, left, right])
		_check(touching.call(Vector2(130, 260)).end.y == room.end.y, "%s stops against the front wall" % name)
		var corner: Rect2 = touching.call(Vector2(20, 10))
		var other: Rect2 = touching.call(Vector2(360, 220))
		_check(corner.position == room.position and other.end == room.end, "%s reaches the corners: %s %s" % [name, corner, other])


func _check_rules() -> void:
	var home := _piece("ChairRight").position
	refusals.clear()
	await _move("ChairRight", Vector2(192, 160))
	_check(_carrying() and not placer.spot.valid and refusals == [FurnitureLayout.NO_ROOM], "furniture cannot be placed on the player: %s" % [refusals])
	await _point_at(_aim_for(placer._piece, Vector2(164, 150)))
	_check(not placer.can_place() and placer.spot.reason == FurnitureLayout.NO_ROOM, "nor on another piece")
	await _press(KEY_ESCAPE)
	_check(_piece("ChairRight") != null and _piece("ChairRight").position == home, "and goes back")
	# Past the wall the preview stays on the floor, but never slides away from furniture.
	refusals.clear()
	await _move("ChairRight", Vector2(182, 62))
	_check(refusals == [FurnitureLayout.NO_ROOM] and placer.spot.place.y == 86.0 and absf(placer.spot.place.x - 182.0) <= 4.0, "in front of the fireplace it is refused, not pushed aside: %s" % placer.spot.place)
	await _press(KEY_ESCAPE)
	# The doorway is 32 pixels wide: a table in it leaves no way out.
	await _stand(Vector2(192, 150), DOWN)
	refusals.clear()
	await _move("Table", Vector2(192, 190))
	_check(refusals == [FurnitureLayout.BLOCKS_WAY], "nor in front of the door: %s" % [refusals])
	await _press(KEY_ESCAPE)
	await _stand(Vector2(192, 160), DOWN)


func _check_surfaces() -> void:
	_check(_movable(_object("TableTop/Lamp")).support == _movable(_piece("Nightstand")), "the lamp stands on the nightstand")
	var gap := _middle(_object("TableTop/Lamp")) - _middle(_piece("Nightstand"))
	await _move("Nightstand", Vector2(215, 112))
	_check(_piece("Nightstand").position == Vector2(215, 112) and (_middle(_object("TableTop/Lamp")) - _middle(_piece("Nightstand"))).is_equal_approx(gap), "what is on top goes along: %s" % _piece("Nightstand").position)


func _check_bed() -> void:
	var home := _piece("Bed").position
	var wake := current_scene.get_node("EntryPoints/WakeUp") as Node2D
	await _move("Bed", Vector2(264, 104))
	_check(_carrying() and placer.spot.reason == FurnitureLayout.NO_ROOM, "the bed does not fit over the shelf")
	await _press(KEY_ESCAPE)
	refusals.clear()
	await _move("Bed", Vector2(152, 62))
	_check(_piece("Bed") != null and _piece("Bed").position == Vector2(152, 106), "with the mouse on the wall it stands against it: %s" % [refusals])
	await _move("Bed", home + Vector2(1, -30))
	_check(_piece("Bed").position == home, "and returns to its original corner: %s" % [refusals])
	await _move("Bed", Vector2(264, 130))
	var bed := _piece("Bed")
	_check(bed.position == Vector2(264, 130), "the bed can be moved: %s %s" % [bed.position, refusals])
	await _wait(2)
	var body := Rect2(wake.position + Vector2(-6, -4), Vector2(12, 4))
	_check(absf(wake.position.x - bed.position.x) < 24.0 and not _solid_area(body), "the player will wake beside it, on free floor: %s" % wake.position)
	await _stand(wake.position, DOWN)
	await _interact_at(_middle(bed))
	_check(hud.dialog.visible and not _carrying(), "right click still sleeps")
	await _press(KEY_ESCAPE)
	await _stand(Vector2(192, 160), DOWN)


# A wall of furniture around the bed or the chest would make them useless.
func _check_access() -> void:
	await _open(HOUSE)
	_connect()
	await _stand(Vector2(192, 160), DOWN)
	var chest := _piece("StorageChest")
	# Against the foot of the bed, with a barrel in front: only its right side is free.
	_place(chest, Vector2(120, 114))
	var layout := FurnitureLayout.new(current_scene, _movable(_piece("Table")), player)
	var free := layout.spot_at(Vector2(200, 112), Vector2.ZERO)
	_check(free.valid, "a table in the open is fine: %s" % free.reason)
	_place(_piece("Barrel"), Vector2(120, 124))
	_place(_piece("CrateSmall"), Vector2(140, 106))
	_place(_piece("ShelfLow"), Vector2(140, 126))
	await _wait(2)
	layout = FurnitureLayout.new(current_scene, _movable(_piece("Table")), player)
	var closing := layout.spot_at(Vector2(144, 120), Vector2.ZERO)
	_check(not closing.valid and closing.reason == FurnitureLayout.BLOCKS_USE, "a piece that shuts the chest in is refused: %s" % closing.reason)


func _check_tools() -> void:
	await _equip(&"axe")
	results.clear()
	var before := energy.current
	await _click((_middle(_piece("ShelfLow"))), MOUSE_BUTTON_LEFT)
	_check(_carrying() and not tools.is_using(), "with a tool in hand, a click on furniture moves it instead of swinging")
	await _wait(4)
	await _press(KEY_ESCAPE)
	await _equip(&"axe")
	_check(not _carrying() and results.is_empty() and energy.current == before, "putting it back costs nothing")
	await _click(player.position + Vector2(0, 8), MOUSE_BUTTON_LEFT)
	_check(tools.is_using(), "away from furniture the tool works as before")
	while tools.is_using():
		await physics_frame


func _check_other_maps() -> void:
	var farm := await _open("res://scenes/levels/farm.tscn")
	_connect()
	var barrel := farm.get_node("Props/BarrelOpen") as Node2D
	await _stand(barrel.position + Vector2(0, 12), UP)
	await _click(_middle(barrel), MOUSE_BUTTON_LEFT)
	_check(not _carrying(), "props without Movable stay where they are")
	while tools.is_using():
		await physics_frame


func _check_saving() -> void:
	await _launch()
	_connect()
	await _stand(Vector2(192, 160), DOWN)
	var chest := _piece("StorageChest") as StorageChest
	chest.contents.add(_item(&"wood"), 7)
	var kept: Array = chest.contents.to_data()
	await _move("StorageChest", Vector2(167, 128))
	chest = _piece("StorageChest")
	_check(chest.position == Vector2(167, 128) and chest.contents.to_data() == kept, "moving a chest keeps what is inside")
	await _move("Bed", Vector2(264, 130))
	var wake := (current_scene.get_node("EntryPoints/WakeUp") as Node2D).position
	await session.end_day(player)
	_check(_piece("StorageChest").position == Vector2(167, 128) and player.position == wake, "a new day keeps the layout and starts beside the bed")
	await _launch()
	_connect()
	chest = _piece("StorageChest") as StorageChest
	_check(chest.position == Vector2(167, 128) and _piece("Bed").position == Vector2(264, 130) and player.position == wake, "positions survive closing the game")
	_check(chest.contents.to_data() == kept, "with the contents of the chest")
	await _stand(Vector2(167, 142), UP)
	await _interact_at(_middle(chest))
	_check(hud.is_open() and hud.storage_slots.size() == chest.capacity, "which opens in its new place")
	hud.set_open(false)
	# Damaged or outdated positions never lose a piece.
	var map := current_scene as WorldMap
	map.restore_state({"furniture": {"places": {"Furniture/Table": [9000, 0], "Furniture/ChairLeft": "x", "Furniture/Gone": [1, 2]}, "entries": {"WakeUp": [null, 3]}}})
	_check(_piece("Table").position == Vector2(242, 140) and _piece("ChairLeft").position == Vector2(261, 138), "invalid positions are ignored")


# Picks a piece by its middle and clicks where its base should go.
func _move(id: String, to: Vector2) -> void:
	var piece := _movable(_piece(id))
	var target := _aim_for(piece, to)
	inventory.select(0)
	await _wait(3)
	await _click(_middle(piece.object()), MOUSE_BUTTON_LEFT)
	await _wait(4)
	await _click(target, MOUSE_BUTTON_LEFT)


func _place(object: Node2D, at: Vector2) -> void:
	_movable(object).set_place(at)


func _piece(id: String) -> Node2D:
	return _object("Furniture/" + id)


func _movable(object: Node2D) -> Movable:
	return object.get_node("Movable")


func _middle(object: Node2D) -> Vector2:
	return Selection.visual(object).get_center()


func _solid(point: Vector2) -> bool:
	return _solid_area(Rect2(point - Vector2.ONE, Vector2.ONE * 2.0))


func _solid_area(area: Rect2) -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	var shape := RectangleShape2D.new()
	shape.size = area.size
	query.shape = shape
	query.transform = Transform2D(0.0, area.get_center())
	query.collision_mask = 1
	return not (current_scene as WorldMap).get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()
