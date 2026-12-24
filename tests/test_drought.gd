extends "res://tests/support.gd"
## Crops die after a week without water, each with its own count.

const FARM := "res://scenes/levels/farm.tscn"
const HOUSE := "res://scenes/levels/farmhouse_interior.tscn"
const A := Vector2i(17, 18)
const B := Vector2i(18, 18)
const C := Vector2i(19, 18)

var field: FarmField


func _play() -> void:
	_check_rules()
	await _launch()
	await _go()
	for cell in [A, B, C]:
		field.till(cell)
	field.plant(A, _crop(&"potato"))
	field.plant(B, _crop(&"strawberry"))
	field.water(A)
	field.water(B)
	await _night()
	_check(field.plant_at(A).growth == 1 and field.plant_at(A).dry_days == 0, "a watered day grows and counts nothing")
	for _day in 3:
		await _night()
	_check(field.plant_at(A).dry_days == 3 and field.plant_at(A).growth == 1, "dry days are counted and do not grow")
	field.plant(C, _crop(&"onion"))
	field.water(A)
	_check(field.plant_at(A).dry_days == 0 and field.plant_at(B).dry_days == 3, "watering clears the count of that plant only")
	# Closing the game in the middle keeps the counts.
	await _night()
	await _launch()
	await _go()
	_check([field.plant_at(A).dry_days, field.plant_at(B).dry_days, field.plant_at(C).dry_days] == [0, 4, 1], "each has its own count, kept by the save")
	for _day in 2:
		await _night()
	_check(not field.plant_at(B).dead and field.plant_at(B).dry_days == 6, "six days are still survived")
	await _night()
	_check(field.plant_at(B).dead and not field.plant_at(A).dead, "the seventh kills it")
	_check(field.plant_at(B).material is ShaderMaterial and field.plant_at(A).material == null, "and it looks withered")
	await _check_dead()
	await _check_clearing()


func _check_rules() -> void:
	for crop in FarmField.CROPS.crops:
		_check(crop.days_without_water_limit == 7 and crop.dies_after(7) and not crop.dies_after(6), "%s: seven days, by data" % crop.id)
	var cactus := (_crop(&"potato").duplicate() as CropData)
	cactus.days_without_water_limit = 0
	_check(not cactus.dies_after(500), "zero means never")
	# A save from before has no count.
	var state := {"watered": [], "crops": [{"cell": [1, 1], "id": "potato", "growth": 2, "harvests": 0}]}
	FarmField.pass_day(state, &"spring")
	_check(state.crops[0].dry_days == 1 and not state.crops[0].dead, "an old save starts counting now")


func _check_dead() -> void:
	var plant := field.plant_at(B)
	var growth := plant.growth
	field.water(B)
	_check(plant.dead and plant.dry_days == 7, "water does not bring it back")
	await _night()
	_check(field.plant_at(B).dead and field.plant_at(B).growth == growth, "nor does a watered night")
	field.plant_at(B).growth = 99
	_check(not field.plant_at(B).is_mature() and not field.harvest(B, inventory.bag), "it gives no harvest")
	field.plant_at(B).growth = growth
	await session.end_day(player)
	await _launch()
	await _go()
	_check(field.plant_at(B).dead, "it is still dead after loading")


func _check_clearing() -> void:
	inventory.bag.add(_item(&"potato_seeds"), 1)
	for index in inventory.bag.capacity:
		if inventory.bag.stack_at(index) != null and inventory.bag.stack_at(index).item.id == &"potato_seeds":
			inventory.bag.move(index, 7)
			break
	await _equip(&"potato_seeds")
	await _use_on(B)
	_check(field.plant_at(B).dead and inventory.bag.count_of(&"potato_seeds") > 0, "nothing is planted over it")
	_check((hud.feed.get_node("%Notice") as Label).text == "Retire a planta morta com a foice", "and the player is told what to do")
	await _equip(&"sickle")
	_check(not await _use_on(A) and field.plant_at(A) != null, "the sickle spares living plants")
	var before := energy.current
	_check(await _use_on(B) and field.plant_at(B) == null, "and removes a dead one")
	_check(energy.current < before and field.is_tilled(B), "for its energy, leaving the soil ready")
	await _equip(&"potato_seeds")
	_check(await _use_on(B) and field.plant_at(B) != null and not field.plant_at(B).dead, "where another can be planted")


func _go() -> void:
	await worlds.request_map_change(FARM, &"from_house", player)
	field = (current_scene as WorldMap).find_field()


func _night() -> void:
	await session.end_day(player)
	await _go()


func _crop(id: StringName) -> CropData:
	return FarmField.CROPS.find(id)
