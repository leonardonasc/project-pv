extends Resource
class_name LootEntry
## Um item possível em uma LootTable.

@export var item: ItemData
## Chance em relação às outras entradas da tabela.
@export_range(0.0, 100.0, 0.5) var weight := 1.0
@export_range(1, 99, 1) var minimum := 1
@export_range(1, 99, 1) var maximum := 1
