extends Node
class_name PlayerInventory
## Mochila do jogador e o slot ativo da hotbar. A hotbar não guarda itens: ela é
## uma vista dos primeiros slots da mochila.

signal selection_changed(index: int)

@export_range(1, 96, 1) var capacity := 24
@export_range(1, 10, 1) var hotbar_size := 8
@export var starting_items: Array[ItemData]
## Itens iniciais em quantidade, como sementes.
@export var starting_supplies: Dictionary[ItemData, int]

var bag: Inventory
var selected_index := 0


func _ready() -> void:
	bag = Inventory.new(capacity)
	for item in starting_items:
		bag.add(item, 1)
	for item: ItemData in starting_supplies:
		bag.add(item, starting_supplies[item])


func select(index: int) -> void:
	var next := posmod(index, mini(hotbar_size, bag.capacity))
	if next != selected_index:
		selected_index = next
		selection_changed.emit(next)


func selected_item() -> ItemData:
	var stack := bag.stack_at(selected_index)
	return stack.item if stack != null else null
