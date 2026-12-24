extends RefCounted
class_name ItemStack
## Conteúdo de um slot: qual item e quantos.

var item: ItemData
var quantity: int
## Estado próprio do objeto guardado, em tipos simples. Só para itens que não empilham,
## como um barril de loot, que precisa continuar sendo o mesmo.
var data: Dictionary
## Identidade de cada unidade, nos itens que viram objetos do cenário. Ver ObjectIds.
var ids: Array


func _init(stack_item: ItemData, stack_quantity: int, stack_data := {}, stack_ids := []) -> void:
	item = stack_item
	quantity = stack_quantity
	data = stack_data
	ids = stack_ids
