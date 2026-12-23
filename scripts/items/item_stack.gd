extends RefCounted
class_name ItemStack
## Conteúdo de um slot: qual item e quantos.

var item: ItemData
var quantity: int


func _init(stack_item: ItemData, stack_quantity: int) -> void:
	item = stack_item
	quantity = stack_quantity
