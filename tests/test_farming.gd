extends "res://tests/support.gd"

const CELL := Vector2i(17, 18)
const DRY_CELL := Vector2i(18, 18)


func _play() -> void:
	_check_definitions()
	_check_growth_rules()
	await _check_field()


func _check_definitions() -> void:
	var catalog := load("res://resources/crops/crop_catalog.tres") as CropCatalog
	_check(catalog.crops.size() == 3, "three crops")
	for crop in catalog.crops:
		var seeds := _item(String(crop.id) + "_seeds") as SeedData
		_check(seeds != null and seeds.crop == crop and seeds.energy_cost == 0.0 and seeds.category == ItemData.Category.SEED, "%s has seeds" % crop.id)
		_check(_item(crop.product.id) == crop.product and crop.product.category == ItemData.Category.PRODUCE, "%s produce is in the item catalogue" % crop.id)
		var image := crop.sheet.get_image()
		var stages := range(crop.days_to_mature + 1).map(func(day: int) -> int: return crop.frame_for(day, 0))
		_check(stages[0] == 0 and stages.back() == crop.frames - 1 and stages[-2] < crop.frames - 1, "%s shows the last stage only when ripe" % crop.id)
		var advances := true
		for index in crop.days_to_mature:
			advances = advances and stages[index + 1] >= stages[index]
		_check(advances and stages[1] > 0, "%s changes from the first day on" % crop.id)
		_check(range(crop.frames).all(func(frame: int) -> bool: return not image.get_region(Rect2i(crop.first_frame + Vector2i(16 * frame, 0), crop.frame_size)).is_invisible()), "%s has art for every stage" % crop.id)


func _check_growth_rules() -> void:
	var crop := CropData.new()
	crop.days_to_mature = 3
	_check(crop.growth_after_day(1, false, &"spring") == 1, "without water the plant waits")
	_check(crop.growth_after_day(1, true, &"winter") == 2 and crop.growth_after_day(3, true, &"spring") == 3, "growth stops when ripe")
	crop.seasons = [&"summer"]
	_check(crop.growth_after_day(1, true, &"spring") == 1 and crop.growth_after_day(1, true, &"summer") == 2, "seasonal rules come from the data")
	var state := {"watered": [[1, 2]], "crops": [{"cell": [1, 2], "id": "potato", "growth": 0, "harvests": 0}, {"cell": [3, 2], "id": "potato", "growth": 0, "harvests": 0}, {"cell": [4, 2], "id": "gone", "growth": 0, "harvests": 0}]}
	FarmField.pass_day(state, &"spring")
	FarmField.pass_day(state, &"spring")
	_check(state.crops[0].growth == 1 and state.crops[1].growth == 0 and state.watered.is_empty(), "one watering is worth one day")
	FarmField.pass_day({}, &"spring")


func _check_field() -> void:
	var farm := await _open("res://scenes/levels/farm.tscn")
	var field := farm.find_field()
	var refusals := []
	tools.use_refused.connect(func(reason: String) -> void: refusals.append(reason))
	await _equip(&"potato_seeds")
	await _use_on(CELL)
	_check(field.plant_at(CELL) == null and refusals.size() == 1 and inventory.bag.count_of(&"potato_seeds") == 5, "seeds need prepared soil, and the player is told why")
	await _equip(&"hoe")
	await _use_on(CELL)
	await _use_on(DRY_CELL)
	await _equip(&"potato_seeds")
	var spent := energy.current
	await _use_on(CELL)
	_check(field.plant_at(CELL) != null and inventory.bag.count_of(&"potato_seeds") == 4 and energy.current == spent, "planting uses one seed and no energy")
	await _use_on(CELL)
	_check(inventory.bag.count_of(&"potato_seeds") == 4, "a cell holds one plant")
	await _equip(&"watering_can")
	await _use_on(CELL)
	_check(field.is_watered(CELL), "planted soil can be watered")
	var plant := field.plant_at(CELL)
	_check(plant.get_parent() == farm.get_node("Crops") and (farm.get_node("Crops") as Node2D).y_sort_enabled, "plants are sorted with the player")
	_check(not field.harvest(CELL, inventory.bag), "a young plant cannot be harvested")

	# Single and recurring harvests.
	plant.growth = plant.crop.days_to_mature
	plant.refresh()
	await _stand(Vector2(CELL * 16) + Vector2(8, 26), UP)
	await _point_at(_center(CELL))
	_check(hud.feed.hint_for(&"interact") == "Colher batata" and (hud.feed.get_node("%Prompt") as Control).visible, "a ripe plant offers the harvest")
	var bag := inventory.bag.to_data()
	inventory.bag.add(_item(&"wood"), 99 * 24)
	await _interact_at(_center(CELL))
	_check(field.plant_at(CELL) != null and (hud.feed.get_node("%Notice") as Label).text == "Inventário cheio", "a full inventory keeps the plant and says so")
	inventory.bag.load_data(bag, load(CATALOG))
	await _interact_at(_center(CELL))
	_check(field.plant_at(CELL) == null and inventory.bag.count_of(&"potato") == 1 and field.is_tilled(CELL), "single harvest leaves the soil free")
	await _interact_at(_center(CELL))
	_check(inventory.bag.count_of(&"potato") == 1, "it is harvested only once")
	var strawberry := (_item(&"strawberry_seeds") as SeedData).crop
	field.plant(CELL, strawberry)
	plant = field.plant_at(CELL)
	plant.growth = strawberry.days_to_mature
	await _wait(2)
	await _interact_at(_center(CELL))
	_check(field.plant_at(CELL) == plant and plant.growth == strawberry.days_to_mature - 3 and not plant.is_mature() and plant.crop.frame_for(plant.growth, plant.harvests) == strawberry.frames - 2, "a recurring crop stays, without fruit")
	_check(inventory.bag.count_of(&"strawberry") == 1, "and gives its fruit")
	var state: Dictionary = JSON.parse_string(JSON.stringify(field.save_state()))
	field.load_state(state)
	field.load_state(state)
	await _wait(2)
	_check(farm.get_node("Crops").get_child_count() == 1 and field.plant_at(CELL).growth == 4 and field.plant_at(CELL).harvests == 1, "loading twice does not duplicate plants")

	# The same data describes something that is not sown in tilled soil.
	var tree := strawberry.duplicate() as CropData
	tree.needs_tilled_soil = false
	tree.needs_water = false
	_check(field.can_plant(Vector2i(20, 20), tree) and not field.can_plant(Vector2i(28, 14), tree) and not field.can_plant(Vector2i(20, 20), strawberry), "fruit trees can be described by the data")
	_check(tree.growth_after_day(1, false, &"winter") == 2, "and grow without watering")

	# Refusals and energy.
	energy.set_current(0.5)
	await _equip(&"hoe")
	refusals.clear()
	await _use_on(Vector2i(20, 20))
	_check(refusals == [ToolUser.NO_ENERGY] and not field.is_tilled(Vector2i(20, 20)), "without energy nothing happens and the player is told")
	_check((hud.feed.get_node("%Pickups") as Control).get_child_count() > 0, "collected items are announced")
