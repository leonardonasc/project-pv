extends StaticBody2D
class_name LootBarrel
## Barril que guarda recursos até ser quebrado. Pode mudar de lugar inteiro: a semente do
## conteúdo e os golpes já dados vão com ele para a mochila e para o save. Um barril
## decorativo é outro objeto, sem este script nem Harvestable.

@export var loot: LootTable

## Decide o conteúdo e identifica o barril.
var loot_seed := 0

@onready var _harvestable: Harvestable = $Harvestable


func _ready() -> void:
	if loot_seed == 0:
		loot_seed = randi_range(1, 0x7fffffff)


## O que sai ao quebrar. Usado por Harvestable.
func loot_items() -> Array[ItemStack]:
	return loot.roll(loot_seed)


## Moedas que saem junto. Vão direto para o saldo, sem ocupar a mochila.
func loot_coins() -> int:
	return loot.roll_coins(loot_seed)


func save_state() -> Dictionary:
	return {"seed": loot_seed, "blows": _harvestable.blows}


func load_state(state: Dictionary) -> void:
	loot_seed = maxi(int(state.get("seed", loot_seed)), 1)
	_harvestable.blows = maxi(int(state.get("blows", 0)), 0)
