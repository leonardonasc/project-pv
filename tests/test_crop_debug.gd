extends "res://tests/support.gd"

const CELL := Vector2i(17, 18)


func _play() -> void:
	var farm := await _open("res://scenes/levels/farm.tscn")
	var field := farm.find_field()
	var options := DebugSettings.current()
	_check(options.crop_progress_bars and options.shows_crop_progress(), "bars are on for validation")
	for crop in (load("res://resources/crops/crop_catalog.tres") as CropCatalog).crops:
		field.plant(CELL, crop)
		var plant := field.plant_at(CELL)
		var bar := _bar(plant)
		_check(bar != null and bar.ratio() == 0.0 and plant.progress() == Vector2i(0, crop.days_to_mature), "%s has a bar, empty at first" % crop.id)
		_check(bar.global_position.y < field.plant_at(CELL).global_position.y and bar.find_children("*", "CollisionObject2D", true, false).is_empty(), "above the plant, without collision")
		# The same path as a night: state out, one day, state in.
		var ok := true
		for day in range(1, crop.days_to_mature + 1):
			var state := field.save_state()
			state.watered = [[CELL.x, CELL.y]]
			FarmField.pass_day(state, &"spring")
			field.load_state(state)
			plant = field.plant_at(CELL)
			ok = ok and plant.progress().x == day and is_equal_approx(_bar(plant).ratio(), float(day) / crop.days_to_mature)
		_check(ok and plant.is_mature() and _bar(plant).ratio() == 1.0, "%s: the bar follows the real growth until it is full" % crop.id)
		var dry := field.save_state()
		FarmField.pass_day(dry, &"spring")
		field.harvest(CELL, inventory.bag)
		await _wait(2)
		if crop.regrow_days > 0:
			_check(_bar(plant).ratio() == 0.0 and plant.progress() == Vector2i(0, crop.regrow_days), "after a harvest it counts to the next one")
			plant.growth += 1
			_check(plant.progress() == Vector2i(1, crop.regrow_days), "from the new cycle")
			field.load_state({})
			await _wait(2)
		_check(not is_instance_valid(plant) and not is_instance_valid(bar) and farm.get_node("Crops").get_child_count() == 0, "%s: the bar leaves with the plant" % crop.id)
	options.crop_progress_bars = false
	field.plant(CELL, (_item(&"potato_seeds") as SeedData).crop)
	_check(_bar(field.plant_at(CELL)) == null, "one switch turns every bar off")
	options.crop_progress_bars = true


func _bar(plant: CropPlant) -> CropProgressBar:
	for child in plant.get_children():
		if child is CropProgressBar:
			return child
	return null
