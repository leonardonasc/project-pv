extends Resource
class_name ItemCatalog
## Todos os itens do jogo. Converte os ids de um save de volta em itens.

@export var items: Array[ItemData]


func find(id: StringName) -> ItemData:
	for item in items:
		if item != null and item.id == id:
			return item
	return null
