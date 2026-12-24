extends "res://tests/support.gd"
## The whole economy loop on foot: harvest, sell and buy at the shops of the farm,
## cross the regions, plant, sleep and load the game again.

const CELL := Vector2i(17, 18)


func _play() -> void:
	worlds.closed_maps.clear()
	await _launch()
	var money: int = session.wallet.balance
	await _leave("farm", Vector2(192, 176), KEY_S)
	# A ripe potato, as if planted five days ago.
	var field := (current_scene as WorldMap).find_field()
	await _equip(&"hoe")
	await _use_on(CELL)
	await _equip(&"potato_seeds")
	await _use_on(CELL)
	field.plant_at(CELL).growth = 5
	await _stand(_center(CELL) + Vector2(0, 18), UP)
	await _interact_at(_center(CELL))
	_check(inventory.bag.count_of(&"potato") == 1, "the crop is harvested")
	await _leave("general_store", Vector2(680, 196), KEY_W)
	var seeds := inventory.bag.count_of(&"potato_seeds")
	await _talk("GeneralMerchant")
	(hud.shop.get_node("%SellTab") as Button).pressed.emit()
	(hud.shop.get_node("%ShopItems/Potato") as Button).pressed.emit()
	(hud.shop.get_node("%ShopConfirm") as Button).pressed.emit()
	hud.shop.close()
	_check(session.wallet.balance == money + 24 and inventory.bag.count_of(&"potato") == 0, "the harvest becomes money")
	await _leave("farm", Vector2(192, 174), KEY_S)
	_check(player.position.distance_to(Vector2(680, 198)) < 24.0, "the player leaves by the same door")
	await _leave("seed_shop", Vector2(536, 196), KEY_W)
	await _talk("SeedMerchant")
	(hud.shop.get_node("%ShopMore") as Button).pressed.emit()
	(hud.shop.get_node("%ShopConfirm") as Button).pressed.emit()
	hud.shop.close()
	_check(session.wallet.balance == money + 24 - 20 and inventory.bag.count_of(&"potato_seeds") == seeds + 2, "the money becomes seeds")
	await _leave("farm", Vector2(192, 174), KEY_S)
	await _leave("rural_path", Vector2(920, 226), KEY_D)
	await _leave("village", Vector2(886, 234), KEY_D)
	_check(player.position.distance_to(Vector2(40, 346)) < 24.0, "the player arrives at the village entrance")
	await _leave("rural_path", Vector2(40, 346), KEY_A)
	await _leave("wild_fields", Vector2(520, 500), KEY_S)
	await _leave("farm", Vector2(40, 426), KEY_A)
	_check(player.position.distance_to(Vector2(920, 386)) < 24.0, "the fields come out at the southeast of the farm")
	await _equip(&"potato_seeds")
	_check(await _use_on(CELL), "the new seed is planted")
	await _equip(&"watering_can")
	await _use_on(CELL)
	await _leave("farmhouse", Vector2(312, 134), KEY_W)
	var bag := JSON.stringify(inventory.bag.to_data())
	session.end_day(player)
	while session.is_ending_day() or worlds.is_changing_map():
		await process_frame
	await _launch()
	_check(clock.day == 2 and session.wallet.balance == money + 4 and JSON.stringify(inventory.bag.to_data()) == bag and energy.current == 100.0, "the game opens on the next day with the same money and bag")
	await _leave("farm", Vector2(192, 176), KEY_S)
	_check((current_scene as WorldMap).find_field().plant_at(CELL).growth == 1, "and the crop grew")
	_check(_repeated().is_empty(), "nothing was duplicated on the way")


func _leave(expected: String, from: Vector2, key: int) -> void:
	await _stand(from, DOWN)
	_key(key, true)
	for _i in 150:
		if worlds.is_changing_map() or (current_scene as WorldMap).map_id == StringName(expected):
			break
		await physics_frame
	_key(key, false)
	while worlds.is_changing_map():
		await process_frame
	await _wait(3)
	_check((current_scene as WorldMap).map_id == StringName(expected), "walked to " + expected)


func _talk(who: String) -> void:
	var npc := current_scene.get_node("Furniture/" + who) as Npc
	await _stand(Vector2(192, 128), UP)
	await _interact_at(npc.position + Vector2(0, -14))
	for _i in npc.data.lines.size():
		await _press(KEY_ENTER)
	_check(hud.shop.visible, who + " opens the shop")
