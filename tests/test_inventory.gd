extends SceneTree

var CATALOG: ItemCatalog = preload("res://resources/items/item_catalog.tres").duplicate()

var checks := 0
var failures: Array[String] = []
var wood: ItemData
var stone: ItemData
var hoe: ItemData


func _initialize() -> void:
	wood = CATALOG.find(&"wood")
	stone = CATALOG.find(&"stone")
	# Stands in for any item that does not stack.
	hoe = ItemData.new()
	hoe.id = &"hoe"
	hoe.display_name = "Enxada"
	hoe.description = "Item de teste."
	hoe.icon = wood.icon
	hoe.max_stack = 1
	CATALOG.items = CATALOG.items + ([hoe] as Array[ItemData])
	_check_catalog()
	_check_add_and_remove()
	_check_move()
	_check_split()
	_check_chest_transfer()
	_check_capacity()
	_check_persistence()
	_check_conservation()
	_finish("inventory")


func _check_catalog() -> void:
	var ids := {}
	for item in CATALOG.items:
		_check(item.id != &"" and not ids.has(item.id), "%s has a unique id" % item.display_name)
		ids[item.id] = true
		_check(not item.display_name.is_empty() and not item.description.is_empty() and item.icon != null and item.max_stack >= 1, "%s has name, description, icon and stack size" % item.id)
	_check(CATALOG.find(&"missing") == null, "unknown ids are not found")


func _check_add_and_remove() -> void:
	var bag := Inventory.new(3)
	var changed := []
	bag.slot_changed.connect(func(index: int) -> void: changed.append(index))
	_check(bag.add(wood, 150) == 0 and _layout(bag) == ["wood:99", "wood:51", ""], "adding fills a stack and continues in the next slot")
	_check(changed == [0, 1], "only the changed slots are announced")
	_check(bag.add(wood, 10) == 0 and bag.stack_at(1).quantity == 61, "adding tops up an existing stack")
	bag.add(hoe, 1)
	_check(bag.add(hoe, 1) == 1 and not bag.can_add(hoe, 1), "a full inventory returns what does not fit")
	_check(bag.can_add(wood, 38) and not bag.can_add(wood, 39) and not bag.can_add(stone, 1), "available space counts partial stacks")
	_check(bag.add(wood, 0) == 0 and bag.add(wood, -5) == 0 and bag.add(null, 3) == 3 and bag.count_of(&"wood") == 160, "invalid amounts change nothing")
	_check(not bag.remove(&"wood", 161) and bag.count_of(&"wood") == 160, "removing more than available removes nothing")
	_check(bag.remove(&"wood", 70) and bag.count_of(&"wood") == 90 and bag.stack_at(1) == null, "removing spans stacks and empties slots")
	_check(not bag.remove(&"wood", 0) and not bag.remove(&"wood", -1), "removing nothing is refused")


func _check_move() -> void:
	var bag := Inventory.new(4)
	bag.add(wood, 99)
	bag.add(stone, 20)
	_check(bag.move(0, 3) and _layout(bag) == ["", "stone:20", "", "wood:99"], "a stack moves to an empty slot")
	_check(bag.move(3, 1) and _layout(bag) == ["", "wood:99", "", "stone:20"], "different items swap")
	bag.move(1, 0, 30)
	_check(_layout(bag) == ["wood:30", "wood:69", "", "stone:20"], "part of a stack can be moved")
	_check(bag.move(0, 1, 10) and _layout(bag) == ["wood:20", "wood:79", "", "stone:20"], "equal items stack")
	bag.add(wood, 10)
	_check(bag.move(1, 0) and _layout(bag) == ["wood:99", "wood:10", "", "stone:20"], "stacking stops at the limit and keeps the rest")
	_check(not bag.move(1, 0), "a full stack accepts no more")
	_check(not bag.move(1, 3, 5), "part of a stack cannot swap with another item")
	_check(not bag.move(2, 0) and not bag.move(0, 0) and not bag.move(0, 9) and not bag.move(-1, 0) and not bag.move(1, 2, 11) and not bag.move(1, 2, 0), "invalid moves are refused")
	_check(_layout(bag) == ["wood:99", "wood:10", "", "stone:20"], "refused moves change nothing")


func _check_split() -> void:
	var bag := Inventory.new(3)
	bag.add(wood, 7)
	_check(bag.split(0) and _layout(bag) == ["wood:4", "wood:3", ""], "splitting an odd stack loses nothing")
	bag.split(0)
	_check(_layout(bag) == ["wood:2", "wood:3", "wood:2"] and not bag.split(1), "splitting needs an empty slot")
	bag = Inventory.new(2)
	bag.add(hoe, 1)
	_check(not bag.split(0) and not bag.split(1), "single items and empty slots cannot be split")


func _check_chest_transfer() -> void:
	var bag := Inventory.new(2)
	var chest := Inventory.new(2)
	bag.add(wood, 50)
	chest.add(stone, 5)
	_check(bag.move(0, 0, -1, chest) and bag.stack_at(0).item == stone and chest.stack_at(0).item == wood, "items swap between two inventories")
	_check(chest.move(0, 1, 20, bag) and bag.count_of(&"wood") == 20 and chest.count_of(&"wood") == 30, "part of a stack moves between inventories")


func _check_capacity() -> void:
	var bag := Inventory.new(2)
	bag.add(wood, 120)
	_check(not bag.resize(1) and bag.capacity == 2, "shrinking never discards items")
	_check(bag.resize(30) and bag.capacity == 30 and bag.count_of(&"wood") == 120, "capacity can grow with items inside")
	_check(Inventory.new(0).add(wood, 1) == 1, "an inventory without slots accepts nothing")


func _check_persistence() -> void:
	var bag := Inventory.new(5)
	bag.add(hoe, 1)
	bag.add(wood, 120)
	bag.move(1, 4)
	var restored := Inventory.new(5)
	restored.load_data(JSON.parse_string(JSON.stringify(bag.to_data())), CATALOG)
	_check(_layout(restored) == _layout(bag), "contents survive a JSON round trip, slot by slot")
	restored.load_data([{"id": "wood", "quantity": 500}, {"id": "hoe", "quantity": 0}], CATALOG)
	_check(_layout(restored) == ["wood:99", "hoe:1", "", "", ""], "saved quantities are brought back within limits")


# Random operations must never create or destroy items.
func _check_conservation() -> void:
	seed(7)
	var bag := Inventory.new(6)
	var chest := Inventory.new(4)
	bag.add(wood, 250)
	bag.add(stone, 60)
	bag.add(hoe, 1)
	var valid := true
	for _i in 3000:
		var source := bag if randi() % 2 else chest
		if randi() % 4 == 0:
			source.split(randi() % 6)
		else:
			source.move(randi() % 6, randi() % 6, randi_range(-1, 60), bag if randi() % 2 else chest)
		for index in 6:
			for stack: ItemStack in [bag.stack_at(index), chest.stack_at(index)]:
				valid = valid and (stack == null or (stack.quantity >= 1 and stack.quantity <= stack.item.max_stack))
	_check(valid, "no stack is ever empty or above its limit")
	for spec in [[&"wood", 250], [&"stone", 60], [&"hoe", 1]]:
		_check(bag.count_of(spec[0]) + chest.count_of(spec[0]) == spec[1], "3000 random moves keep every %s" % spec[0])


func _layout(bag: Inventory) -> Array:
	var result := []
	for index in bag.capacity:
		var stack := bag.stack_at(index)
		result.append("" if stack == null else "%s:%d" % [stack.item.id, stack.quantity])
	return result


func _finish(suite: String) -> void:
	if failures.is_empty():
		print("PASS: " + suite + " tests (" + str(checks) + " checks)")
	for failure in failures:
		printerr("FAIL: " + failure)
	quit(0 if failures.is_empty() else 1)


func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)
