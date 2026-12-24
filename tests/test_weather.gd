extends "res://tests/support.gd"
## Weather, seasons, ambience, the world map and the village houses.

const VILLAGE := "res://scenes/levels/village.tscn"
const HOUSES := ["a", "b", "c", "d", "e"]


func _play() -> void:
	_check_forecast()
	await _check_look()
	await _check_ambience()
	await _check_map()
	await _check_closed()
	worlds.closed_maps.clear()
	await _check_whole_map()
	await _check_houses()


func _check_forecast() -> void:
	var weather: Weather = session.weather
	var calendar := clock.settings
	weather.load_state(1234)
	_check(weather.spell_of(1, calendar.seasons[0]).is_empty(), "the first day is clear")
	var kinds := {}
	for index in calendar.seasons.size():
		var season := calendar.seasons[index]
		var count := {}
		for day in range(2, 402):
			var spell := weather.spell_of(day, season)
			_check(spell == weather.spell_of(day, season), "the same day has the same weather") if day < 4 else null
			if not spell.is_empty():
				count[spell.kind] = count.get(spell.kind, 0) + 1
				if spell.from < calendar.day_start() or spell.to > calendar.day_end():
					_check(false, "a spell stays inside the day")
		kinds[season.id] = count
		_check(absf(count.get(Weather.Kind.RAIN, 0) / 400.0 - season.rain_chance) < 0.08 and absf(count.get(Weather.Kind.SNOW, 0) / 400.0 - season.snow_chance) < 0.08, "%s follows its chances: %s" % [season.id, count])
	_check(kinds[&"winter"].has(Weather.Kind.SNOW) and not kinds[&"summer"].has(Weather.Kind.SNOW), "it only snows in winter")
	var other := weather.save_state()
	weather.load_state(other)
	_check(weather.save_state() == 1234, "the forecast is saved")


func _check_look() -> void:
	var farm := await _open("res://scenes/levels/farm.tscn")
	var grass := farm.get_node("Ground/Grass") as CanvasItem
	var tree := farm.get_node("Trees").find_children("*", "Sprite2D", true, false)[0] as CanvasItem
	_check(tree.material == null, "spring is the art as it is")
	for index in 4:
		clock.set_season(index)
		await process_frame
		_check((grass.material != null) == (index == 3) and not farm.has_node(SeasonLook.DETAILS), "the ground only changes under the snow: %s" % clock.season().id)
		_check((tree.material != null) == (index > 0), "the trees follow the season: %s" % clock.season().id)
	var view := session.get_node("WeatherView") as WeatherView
	session.weather.force(Weather.Kind.RAIN)
	await process_frame
	await process_frame
	_check(view.visible, "it rains outside")
	await _open("res://scenes/levels/farmhouse_interior.tscn")
	await process_frame
	_check(not view.visible, "not inside")
	session.weather.force(Weather.AUTOMATIC)
	clock.set_season(0)


func _check_ambience() -> void:
	var ambience := session.get_node("Ambience") as Ambience
	clock.set_time(12 * 60)
	_check(ambience.audible() == [&"day"], "day sounds by day")
	_check(Ambience.SOUNDS.keys().all(func(id: StringName) -> bool: return (Ambience.find_stream(id) == null) != ambience.players.has(id)), "every file present has a player")
	ambience.process_mode = Node.PROCESS_MODE_ALWAYS
	paused = true
	await create_timer(0.3).timeout
	paused = false
	_check(not ambience.players.has(&"day") or ambience.players[&"day"].playing and ambience.players[&"day"].volume_db > Ambience.SILENCE, "and are heard, even in the pause menu")
	ambience.process_mode = Node.PROCESS_MODE_DISABLED
	clock.set_time(22 * 60)
	session.weather.force(Weather.Kind.STORM)
	_check(ambience.audible() == [&"night", &"rain"], "night and rain in a night storm")
	session.weather.force(Weather.AUTOMATIC)
	clock.set_time(9 * 60)


func _check_map() -> void:
	await _launch()
	var chest := current_scene.find_children("*", "StorageChest", true, false)[0] as StorageChest
	_check(chest.contents.count_of(&"world_map") + inventory.bag.count_of(&"world_map") == 1, "the map waits in the chest at home")
	await _launch()
	chest = current_scene.find_children("*", "StorageChest", true, false)[0]
	_check(chest.contents.count_of(&"world_map") + inventory.bag.count_of(&"world_map") == 1, "and is not given twice")
	inventory.bag.remove(&"world_map", 1)
	await _press(KEY_M)
	_check(not hud.map_window.visible and (hud.feed.get_node("%Notice") as Label).text == "Você não tem um mapa", "M needs a map in the bag")
	inventory.bag.add(_item(&"world_map"), 1)
	for index in inventory.bag.capacity:
		if inventory.bag.stack_at(index) != null and inventory.bag.stack_at(index).item.id == &"world_map":
			inventory.bag.move(index, inventory.bag.capacity - 1)
			break
	await _press(KEY_M)
	_check(hud.map_window.visible and player.controls_locked, "M opens it from anywhere in the bag")
	_check(hud.map_window.atlas.regions.map(func(region: MapRegion) -> StringName: return region.map_id) == [&"farm"] and hud.map_window.atlas.places.size() == 4, "with only the farm on it: the house, the shops and the mine")
	await _wait(2)
	_check(root.get_visible_rect().encloses((hud.map_window.get_node("Panel") as Control).get_global_rect()), "it fits the screen")
	await _press(KEY_M)
	_check(not hud.map_window.visible and not player.controls_locked, "and M closes it")


func _check_closed() -> void:
	await _open("res://scenes/levels/farm.tscn")
	for door: MapTransition in current_scene.get_node("Passages").get_children():
		if worlds.is_open(door.target_map_id):
			continue
		player.position = Selection.shape_rect(door).get_center()
		await _wait(5)
		_check(not worlds.is_changing_map() and (hud.feed.get_node("%Notice") as Label).text == MapTransition.CLOSED, "%s is closed" % door.name)
		await _stand(Vector2(300, 220), DOWN)


func _check_whole_map() -> void:
	var atlas := load("res://resources/world/map/world_atlas.tres") as WorldAtlas
	for spec: Array in [["farm", Vector2(300, 300)], ["village", Vector2(400, 300)], ["wild_fields", Vector2(300, 300)], ["rural_path", Vector2(300, 300)]]:
		var map := await _open("res://scenes/levels/%s.tscn" % spec[0])
		player.position = spec[1]
		inventory.bag.load_data([], session.item_catalog)
		inventory.bag.add(_item(&"world_map"), 1)
		await _equip(&"world_map")
		await _click(player.position + Vector2(0, 40), MOUSE_BUTTON_LEFT)
		_check(hud.map_window.visible and player.controls_locked, "clicking with the map in hand opens it in %s" % spec[0])
		var area := atlas.region(map.map_id).area
		_check(area.size == map.map_size_tiles and hud.map_window.marker() == hud.map_window.to_board(Vector2(area.position) + spec[1] / 16.0), "the mark is where the player is")
		await _wait(2)
		_check(root.get_visible_rect().encloses((hud.map_window.get_node("Panel") as Control).get_global_rect()), "the map fits the screen")
		await _press(KEY_ESCAPE)
		_check(not hud.map_window.visible and not hud.settings_menu.visible and not player.controls_locked, "Esc closes only the map")


func _check_houses() -> void:
	for id: String in HOUSES:
		var village := await _open(VILLAGE)
		var house := village.get_node("Buildings/House" + id.to_upper()) as Node2D
		var walls := _walls_of(house)
		var body := house.get_node("Body") as Sprite2D
		# From just under the ridge, whatever the height of the house.
		var top := body.position.y + 10.0
		_check(walls.position.y >= body.position.y, "nothing solid above the roof of house %s" % id)
		# Only the eaves may reach past the walls.
		_check(walls.grow_side(SIDE_LEFT, 6.0).grow_side(SIDE_RIGHT, 6.0).encloses(Rect2(body.position.x, top, body.region_rect.size.x, -8.0 - top)), "the walls of house %s cover its drawing" % id)
		# From the back and from both sides nobody gets through.
		for spec: Array in [[Vector2(0, -80), KEY_S], [Vector2(walls.position.x - 20, -30), KEY_D], [Vector2(walls.end.x + 20, -30), KEY_A]]:
			player.position = house.position + spec[0]
			await _wait(2)
			_key(spec[1], true)
			await _wait(50)
			_key(spec[1], false)
			var inside := Rect2(house.position + Vector2(walls.position.x + 4, top), Vector2(walls.size.x - 8, -8.0 - top)).has_point(player.position)
			_check(not inside, "house %s is solid from %s: %s" % [id, spec[0], player.position - house.position])
		player.position = house.position + Vector2(12, 20)
		await _wait(2)
		_key(KEY_W, true)
		for _i in 90:
			await physics_frame
			if current_scene is WorldMap and (current_scene as WorldMap).map_id != &"village":
				break
		_key(KEY_W, false)
		await _wait(8)
		_check((current_scene as WorldMap).map_id == StringName("village_house_" + id), "house %s can be entered" % id)
		if (current_scene as WorldMap).map_id == &"village":
			continue
		_use_player((current_scene as WorldMap).find_player())
		_key(KEY_S, true)
		for _i in 90:
			await physics_frame
			if current_scene is WorldMap and (current_scene as WorldMap).map_id == &"village":
				break
		_key(KEY_S, false)
		await _wait(8)
		_check((current_scene as WorldMap).map_id == &"village", "and left")


func _walls_of(house: Node2D) -> Rect2:
	var collision := house.get_node("CollisionShape2D") as CollisionShape2D
	var rect := collision.shape.get_rect()
	rect.position += collision.position
	return rect
