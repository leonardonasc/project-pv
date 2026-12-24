extends "res://tests/support.gd"
## Loot barrels: contents, breaking, carrying, the daily renewal and saving.

const FARM := "res://scenes/levels/farm.tscn"
const HOUSE := "res://scenes/levels/farmhouse_interior.tscn"
const TABLE: LootTable = preload("res://resources/loot/farm_barrel.tres")
const RULE: DailySpawn = preload("res://resources/loot/farm_daily_barrels.tres")

var mover: FurnitureMover


func _play() -> void:
	_check_table()
	await _enter()
	_check_kinds()
	await _check_breaking()
	await _check_full_bag()
	await _check_carrying()
	await _check_places()
	await _check_limits()
	await _check_days()
	await _check_save_from_before()


func _check_table() -> void:
	var seen := {}
	var mixes := {}
	var fair := true
	for number in range(1, 3001):
		var loot := TABLE.roll(number)
		fair = fair and loot.size() >= TABLE.minimum_picks and loot.size() <= TABLE.maximum_picks
		var names := loot.map(func(stack: ItemStack) -> String: return String(stack.item.id))
		mixes["+".join(names)] = true
		for stack in loot:
			fair = fair and names.count(String(stack.item.id)) == 1
			seen[stack.item] = seen.get(stack.item, 0) + 1
			for entry in TABLE.entries:
				if entry.item == stack.item:
					fair = fair and stack.quantity >= entry.minimum and stack.quantity <= entry.maximum
	_check(fair, "every barrel gives amounts within the table, without repeating an item")
	_check(seen.size() == TABLE.entries.size() and mixes.size() > 20, "every item appears, in many combinations: %d" % mixes.size())
	_check(seen[_item(&"wood")] > seen[_item(&"strawberry_seeds")] * 2, "heavier entries are more common")
	_check(seen.keys().all(func(item: ItemData) -> bool: return _item(item.id) == item), "all of them exist in the catalog")
	_check(_same(TABLE.roll(5), TABLE.roll(5)), "the same barrel always holds the same")


	var with_coins := 0
	for number in range(1, 3001):
		var coins := TABLE.roll_coins(number)
		with_coins += int(coins > 0)
		fair = fair and (coins == 0 or coins >= TABLE.coin_minimum and coins <= TABLE.coin_maximum) and coins == TABLE.roll_coins(number)
	_check(fair and absf(with_coins / 3000.0 - TABLE.coin_chance) < 0.04, "some barrels also hold coins, always the same: %d of 3000" % with_coins)


func _check_kinds() -> void:
	_check(_barrels().size() == 3 and not current_scene.has_node("Props/BarrelOpen/Harvestable") and not current_scene.has_node("Props/BarrelOpen/Movable"), "closed barrels hold loot; the open one is decoration")
	var decor := (_item(&"barrel") as DecorationData).create()
	_check(not decor.object().has_node("Harvestable"), "the barrel of the house is decoration too")
	decor.object().free()


func _check_breaking() -> void:
	var barrel := _barrels()[0]
	var expected := barrel.loot_items()
	var before := _bag_after([])
	while TABLE.roll_coins(barrel.loot_seed) == 0:
		barrel.loot_seed += 1
	expected = barrel.loot_items()
	var money: int = session.wallet.balance
	await _stand(barrel.position + Vector2(0, 14), UP)
	await _equip(&"axe")
	_check(await _use_at(_middle(barrel)) and is_instance_valid(barrel) and _bag_after([]) == before and session.wallet.balance == money, "the first blow gives nothing yet")
	var wanted := _bag_after(expected)
	var coins := barrel.loot_coins()
	_check(await _use_at(_middle(barrel)), "the second breaks it")
	_check(not is_instance_valid(barrel) and _bag_after([]) == wanted and _barrels().size() == 2, "what was inside goes into the bag, once")
	_check(coins > 0 and session.wallet.balance == money + coins, "and its coins into the wallet: %d" % coins)
	_check(not current_scene.find_children("*", "LootBurst", true, false).is_empty() and hud.feed.get_node("%Pickups").get_child_count() > 0, "it bursts, and the items are shown")
	var cards := hud.feed.get_node("%Pickups").get_children().filter(func(card: Node) -> bool: return card.get_meta("item") == NoticeFeed.COINS)
	_check(cards.size() == 1 and cards[0].get_meta("quantity") == coins, "so are the coins, with how many")
	await create_timer(2.0).timeout
	_check(current_scene.find_children("*", "LootBurst", true, false).is_empty(), "the effect cleans up after itself")


func _check_full_bag() -> void:
	var barrel := _barrels()[0]
	barrel.loot_seed = _seed_with(&"stone")
	var kept := inventory.bag.to_data()
	while inventory.bag.first_empty() != -1:
		inventory.bag.add(_item(&"hoe"), 1)
	inventory.bag.remove(&"stone", inventory.bag.count_of(&"stone"))
	while inventory.bag.first_empty() != -1:
		inventory.bag.add(_item(&"hoe"), 1)
	var before := inventory.bag.to_data()
	var money: int = session.wallet.balance
	await _stand(barrel.position + Vector2(0, 14), UP)
	await _equip(&"axe")
	for _blow in 3:
		await _use_at(_middle(barrel))
	_check(is_instance_valid(barrel) and barrel.is_inside_tree() and not _carrying() and inventory.bag.to_data() == before and session.wallet.balance == money, "with a full bag the barrel stays whole")
	_check((hud.feed.get_node("%Notice") as Label).text == "Inventário cheio", "and the player is told why")
	inventory.bag.load_data(kept, load(CATALOG))


func _check_carrying() -> void:
	var barrel := _barrels()[0]
	await _stand(barrel.position + Vector2(0, 14), UP)
	await _equip(&"axe")
	await _use_at(_middle(barrel))
	var state := barrel.save_state()
	_check(int(state.blows) == 1, "it remembers the blow")
	await _equip(&"hoe")
	await _wait(3)
	var bag := _bag_after([])
	await _click(_middle(barrel), MOUSE_BUTTON_LEFT)
	await _wait(4)
	_check(not _carrying() and _bag_after([]) == bag and is_instance_valid(barrel) and not mover.has_target(), "it cannot be taken, with any other tool")
	_check(FurnitureState.collect(current_scene, barrel.get_node("Movable"), inventory.bag) == FurnitureState.NOT_STORABLE, "nor in any other way")
	while tools.is_using():
		await physics_frame
	# One stored by an older save can still be put on the ground.
	FurnitureState.destroy(current_scene, barrel.get_node("Movable"))
	inventory.bag.add(_item(&"loot_barrel"), 1, state)
	for index in inventory.bag.capacity:
		if inventory.bag.stack_at(index) != null and inventory.bag.stack_at(index).item.id == &"loot_barrel":
			inventory.bag.move(index, 7)
			break
	inventory.select(7)
	await _wait(6)
	await _click(player.position + Vector2(0, 16), MOUSE_BUTTON_LEFT)
	var placed := current_scene.get_node("Placed").get_children()
	_check(placed.size() == 1 and (placed[0] as LootBarrel).save_state() == state, "placed again it is the same barrel")
	await _equip(&"axe")
	_check(await _use_at(_middle(placed[0])) and not is_instance_valid(placed[0]), "and one more blow is enough")


func _check_places() -> void:
	await _enter()
	var map := current_scene as WorldMap
	var start := Time.get_ticks_usec()
	var spawner := DailySpawner.new(map)
	var options := spawner.places(RULE)
	print("spawner %d us, %d places" % [Time.get_ticks_usec() - start, options.size()])
	_check(options.size() > 40, "the farm has room: %d" % options.size())
	var crop := map.get_node("Field/Zones/CropArea") as CollisionShape2D
	var crops := crop.global_transform * crop.shape.get_rect()
	var bad: Array[String] = []
	for at in options:
		var area := Rect2(at + Vector2(-8, -14), Vector2(16, 16))
		if map.surface_at(at + Vector2(0, -6)) != &"grass":
			bad.append("%s is not grass" % at)
		if area.intersects(crops):
			bad.append("%s is farmland" % at)
		if _solid(area):
			bad.append("%s is taken" % at)
		for found: Harvestable in map.find_children("*", "Harvestable", true, false):
			if found.base().intersects(area):
				bad.append("%s is on %s" % [at, found.get_parent().name])
		for entry: Node2D in map.find_children("*", "EntryPoint", true, false):
			if entry.global_position.distance_to(at) < 24:
				bad.append("%s is at an entrance" % at)
	_check(bad.is_empty(), "every place is free, dry and clear of the ways: %s" % [bad.slice(0, 5)])
	# Walking there for real: the player's own reach, measured by physics.
	var layout := FurnitureLayout.new(map, (_barrels()[0].get_node("Movable") as Movable), player)
	var reach := layout._reachable(Rect2())
	var far := Array(options).filter(func(at: Vector2) -> bool: return not reach.has(Vector2i(((at + Vector2(0, 10)) / 8).round())))
	_check(far.is_empty(), "and can be walked to %s" % [far])


func _check_limits() -> void:
	var map := current_scene as WorldMap
	DailySpawner.run(map, 1, 11)
	var first := _barrels().size() - 3
	_check(first >= RULE.daily_minimum and first <= RULE.daily_maximum, "one day brings the amount of the rule: %d" % first)
	DailySpawner.run(map, 30, 12)
	_check(_barrels().size() == RULE.max_active, "never more than the limit: %d" % _barrels().size())
	var close := false
	var spawned := _barrels().filter(func(barrel: LootBarrel) -> bool: return (barrel.get_node("Movable") as Movable).added)
	for one: LootBarrel in spawned:
		for other in _barrels():
			close = close or (one != other and one.position.distance_to(other.position) < RULE.spacing)
	_check(not close, "nor two of them together")
	var seeds := {}
	for barrel in _barrels():
		seeds[barrel.loot_seed] = true
	_check(seeds.size() == RULE.max_active, "each is a different barrel")


func _check_days() -> void:
	await _launch()
	await worlds.request_map_change(FARM, &"from_house", player)
	_check(_barrels().size() == 3, "the first day has only the barrels of the farm")
	await session.end_day(player)
	await worlds.request_map_change(FARM, &"from_house", player)
	var grown := _barrels().size()
	_check(grown > 3, "a new day brings more: %d" % grown)
	var picture := _picture()
	for _visit in 3:
		await worlds.request_map_change(HOUSE, &"from_farm", player)
		await worlds.request_map_change(FARM, &"from_house", player)
	_check(_picture() == picture, "going in and out does not bring any other")
	# One is broken; the rest survives the night and a reload.
	var gone := _barrels()[0]
	var id := gone.loot_seed
	gone.get_node("Harvestable").hit(9, Inventory.new(8))
	gone.get_node("Harvestable").hit(9, Inventory.new(8))
	picture = _picture()
	await session.end_day(player)
	await _launch()
	await worlds.request_map_change(FARM, &"from_house", player)
	var after := _picture()
	_check(picture.keys().all(func(key: int) -> bool: return after.get(key) == picture[key]) and not after.has(id), "saved barrels keep place and contents, and a broken one does not return")
	_check(after.size() > picture.size() or after.size() == RULE.max_active, "the next day adds its own: %d -> %d" % [picture.size(), after.size()])
	await _launch()
	await worlds.request_map_change(FARM, &"from_house", player)
	_check(_picture() == after, "loading the same save twice gives the same day")
	for _night in 4:
		await session.end_day(player)
	await worlds.request_map_change(FARM, &"from_house", player)
	_check(_barrels().size() == RULE.max_active, "nights without a visit stop at the limit: %d" % _barrels().size())


func _check_save_from_before() -> void:
	await _enter()
	clock.load_state({"day": 10})
	(current_scene as WorldMap).restore_state({"harvested": [], "field": {}, "chests": {}, "furniture": {}})
	_check(_barrels().size() > 3 and _barrels().size() <= 3 + RULE.daily_maximum, "a save from before the barrels gets a single day of them")
	clock.load_state({})


func _enter() -> void:
	worlds.map_states = {}
	clock.load_state({})
	await _open(FARM)
	mover = player.get_node("FurnitureMover")


func _barrels() -> Array[LootBarrel]:
	var found: Array[LootBarrel] = []
	found.assign(current_scene.find_children("*", "LootBarrel", true, false).filter(func(barrel: Node) -> bool: return not barrel.is_queued_for_deletion()))
	return found


# Contents -> place of every barrel.
func _picture() -> Dictionary:
	var found := {}
	for barrel in _barrels():
		found[barrel.loot_seed] = barrel.position
	return found


func _bag_after(more: Array[ItemStack]) -> Dictionary:
	var found := {}
	for index in inventory.bag.capacity:
		var stack := inventory.bag.stack_at(index)
		if stack != null:
			found[String(stack.item.id)] = found.get(String(stack.item.id), 0) + stack.quantity
	for stack in more:
		found[String(stack.item.id)] = found.get(String(stack.item.id), 0) + stack.quantity
	return found


func _seed_with(id: StringName) -> int:
	for number in range(1, 500):
		if TABLE.roll(number).any(func(stack: ItemStack) -> bool: return stack.item.id == id):
			return number
	return 0


func _same(one: Array[ItemStack], other: Array[ItemStack]) -> bool:
	return one.map(func(stack: ItemStack) -> Array: return [stack.item, stack.quantity]) == other.map(func(stack: ItemStack) -> Array: return [stack.item, stack.quantity])


func _middle(object: Node2D) -> Vector2:
	return Selection.visual(object).get_center()


func _solid(area: Rect2) -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	var shape := RectangleShape2D.new()
	shape.size = area.size
	query.shape = shape
	query.transform = Transform2D(0.0, area.get_center())
	query.collision_mask = 1
	return not (current_scene as WorldMap).get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()
