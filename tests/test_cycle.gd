extends "res://tests/support.gd"
## The whole rural day, played with the keyboard, for several days.

const POTATO := Vector2i(17, 18)
const BERRY := Vector2i(18, 18)

var days := []
var seasons := []


func _play() -> void:
	clock.day_changed.connect(func(day: int) -> void: days.append(day))
	clock.season_changed.connect(func(season: SeasonData) -> void: seasons.append(season.id))
	await _launch()
	_check((current_scene as WorldMap).map_id == &"farmhouse" and energy.current == 100.0 and clock.minutes < 370.0, "a new game starts at home, rested, at 06:00")
	_check(player.position == Vector2(142, 100), "beside the bed")

	# Chest: take the strawberry seeds.
	await _stand(Vector2(138, 122), LEFT)
	await _interact_at((current_scene.get_node("Furniture/StorageChest") as Node2D).position + Vector2(0, -6))
	hud.transfer(hud._storage, 2, inventory.bag)
	await _press(KEY_E)
	_check(inventory.bag.count_of(&"strawberry_seeds") == 5, "seeds come from the chest")

	await _walk_out()
	var field := (current_scene as WorldMap).find_field()
	await _equip(&"hoe")
	await _use_on(POTATO)
	await _use_on(BERRY)
	await _equip(&"potato_seeds")
	await _use_on(POTATO)
	await _equip(&"strawberry_seeds")
	await _use_on(BERRY)
	_check(field.plant_at(POTATO) != null and field.plant_at(BERRY) != null, "both crops are planted")
	await _equip(&"axe")
	var tree := current_scene.get_node("Trees/MapleSmall03") as Node2D
	await _stand(tree.position + Vector2(0, 5), UP)
	var trunk := tree.position + Vector2(0, -4)
	for _i in 4:
		await _use_at(trunk)
	_check(inventory.bag.count_of(&"wood") == 3 and is_equal_approx(energy.current, 94.0), "six effective blows cost six points")
	await _water()

	# Bed: refusing changes nothing; accepting runs one day only.
	await _walk_home()
	await _use_bed()
	_check(hud.dialog.visible and clock.is_paused(), "the bed asks first")
	await _press(KEY_ESCAPE)
	_check(not hud.dialog.visible and clock.day == 1 and not player.controls_locked and not clock.is_paused(), "staying awake changes nothing")
	await _use_bed()
	worlds.screen_transition.cover_duration = 0.3
	worlds.screen_transition.reveal_duration = 0.3
	await _press(KEY_ENTER)
	_check(session.is_ending_day() and clock.day == 1, "the screen closes before the day changes")
	for _i in 12:
		session.end_day(player)
		clock.day_time_over.emit()
		await _click_screen(Vector2(400, 300), MOUSE_BUTTON_RIGHT)
	await _slept(1)
	worlds.screen_transition.cover_duration = 0.0
	worlds.screen_transition.reveal_duration = 0.0
	_check(clock.day == 2 and days == [2], "repeated requests end the day only once")
	_check(energy.current == 100.0 and clock.minutes < 365.0 and player.position == Vector2(142, 100), "the player wakes up rested at home at 06:00")
	_check(FileAccess.file_exists(session.save_path), "the day was saved")

	await _walk_out()
	field = (current_scene as WorldMap).find_field()
	_check(field.plant_at(POTATO).growth == 1 and field.plant_at(BERRY).growth == 1 and not field.is_watered(POTATO) and field.is_tilled(POTATO), "watered crops grew one day and the soil dried")

	# Close and open again, three times: nothing grows, moves or multiplies.
	var saved := FileAccess.get_file_as_string(session.save_path)
	for _i in 3:
		await _launch()
	_check(clock.day == 2 and FileAccess.get_file_as_string(session.save_path) == saved, "opening does not advance or rewrite the save")
	_check(inventory.bag.count_of(&"wood") == 3 and inventory.bag.count_of(&"strawberry_seeds") == 4 and inventory.bag.count_of(&"potato_seeds") == 4 and inventory.bag.count_of(&"hoe") == 1, "items are not duplicated")
	_check(inventory.selected_item().id == &"watering_can", "the selected slot is kept")
	_check(player.visual_profile.resource_path.ends_with("tiny_farm_visual_profile.tres"), "the appearance is kept")
	var chest := current_scene.get_node("Furniture/StorageChest") as StorageChest
	_check(chest.contents.count_of(&"strawberry_seeds") == 0 and chest.contents.count_of(&"onion_seeds") == 5, "the chest is as it was left")
	await _walk_out()
	field = (current_scene as WorldMap).find_field()
	_check(field.plant_at(POTATO).growth == 1 and current_scene.get_node("Crops").get_child_count() == 2, "crops are as they were left")
	_check(current_scene.get_node_or_null("Trees/MapleSmall03") == null, "the felled tree is still gone")

	# A dry day, by midnight instead of the bed.
	clock.minutes = 1439.5
	await _slept(2)
	_check(clock.day == 3 and (current_scene as WorldMap).map_id == &"farmhouse", "midnight brings the player home")
	# Water until the potato is ripe.
	for _i in 4:
		await _farm_day()
	await _walk_out()
	field = (current_scene as WorldMap).find_field()
	_check(field.plant_at(POTATO).growth == 5 and field.plant_at(POTATO).is_mature() and field.plant_at(BERRY).growth == 5, "the dry day did not count")
	await _harvest(POTATO)
	_check(inventory.bag.count_of(&"potato") == 1 and field.plant_at(POTATO) == null, "the ripe potato is harvested")
	await _water()
	await _sleep()
	await _farm_day()
	await _walk_out()
	await _harvest(BERRY)
	_check(inventory.bag.count_of(&"strawberry") == 1, "the first strawberry")
	await _water()
	await _sleep()
	await _farm_day()
	await _farm_day()
	await _walk_out()
	await _harvest(BERRY)
	_check(inventory.bag.count_of(&"strawberry") == 2, "and another three days later")
	await _walk_home()

	while clock.day < 15:
		await _sleep()
	_check(seasons == [&"summer"] and clock.season().id == &"summer" and clock.day_of_season() == 1, "summer starts once, on day 15")
	_check(days == range(2, 16), "every day changed exactly once")
	await _launch()
	_check(clock.day == 15 and hud.status.get_node("%Date").text == "Verão, dia 1" and inventory.bag.count_of(&"strawberry") == 2, "the new season survives closing the game")


func _farm_day() -> void:
	await _walk_out()
	await _water()
	await _sleep()


func _water() -> void:
	var field := (current_scene as WorldMap).find_field()
	await _equip(&"watering_can")
	for cell: Vector2i in [POTATO, BERRY]:
		if field.plant_at(cell) != null:
			await _use_on(cell)


func _harvest(cell: Vector2i) -> void:
	await _stand(Vector2(cell * 16) + Vector2(8, 26), UP)
	await _interact_at(_center(cell))


func _use_bed() -> void:
	await _stand(Vector2(142, 100), LEFT)
	await _interact_at((current_scene.get_node("Furniture/Bed") as Node2D).position + Vector2(0, -14))


func _sleep() -> void:
	if (current_scene as WorldMap).map_id == &"farm":
		await _walk_home()
	var day := clock.day
	await _use_bed()
	await _press(KEY_ENTER)
	await _slept(day)


func _slept(day: int) -> void:
	for _i in 300:
		await physics_frame
		if clock.day > day and not session.is_ending_day():
			break
	await _wait(3)


func _walk_out() -> void:
	await _walk(Vector2(192, 176), KEY_S, &"farm")


func _walk_home() -> void:
	await _walk(Vector2(312, 146), KEY_W, &"farmhouse")


func _walk(from: Vector2, key: int, to: StringName) -> void:
	if (current_scene as WorldMap).map_id == to:
		return
	player.position = from
	_key(key, true)
	for _i in 120:
		await physics_frame
		if (current_scene as WorldMap) != null and (current_scene as WorldMap).map_id == to and not worlds.is_changing_map():
			break
	_key(key, false)
	await _wait(3)
	_check((current_scene as WorldMap).map_id == to, "walks to %s" % to)
