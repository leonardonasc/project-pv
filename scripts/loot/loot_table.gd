extends Resource
class_name LootTable
## O que um objeto pode soltar. Sorteia algumas entradas, sem repetir, e a quantidade de
## cada uma. A mesma semente dá sempre o mesmo resultado, então o conteúdo de um objeto
## já está decidido quando ele aparece, e recarregar o jogo não o muda.

@export var entries: Array[LootEntry]
@export_range(1, 10, 1) var minimum_picks := 1
@export_range(1, 10, 1) var maximum_picks := 2

@export_group("Moedas")
## Chance de haver moedas além dos itens. 0 = nunca.
@export_range(0.0, 1.0, 0.05) var coin_chance := 0.0
@export_range(1, 999, 1) var coin_minimum := 1
@export_range(1, 999, 1) var coin_maximum := 1


func roll(from_seed: int) -> Array[ItemStack]:
	var random := RandomNumberGenerator.new()
	random.seed = from_seed
	var left := entries.duplicate()
	var found: Array[ItemStack] = []
	for _pick in random.randi_range(minimum_picks, maxi(minimum_picks, maximum_picks)):
		var picked := _pick_from(left, random)
		if picked == null:
			break
		left.erase(picked)
		found.append(ItemStack.new(picked.item, random.randi_range(picked.minimum, maxi(picked.minimum, picked.maximum))))
	return found


func _pick_from(options: Array[LootEntry], random: RandomNumberGenerator) -> LootEntry:
	var total := 0.0
	for option in options:
		total += option.weight
	var at := random.randf() * total
	for option in options:
		at -= option.weight
		if at < 0.0:
			return option
	return null


## Moedas que acompanham os itens de roll(), ou 0. O sorteio é separado, para que mudar
## as moedas não mude os itens de um objeto que já existe.
func roll_coins(from_seed: int) -> int:
	var random := RandomNumberGenerator.new()
	random.seed = hash("coins:%d" % from_seed)
	if random.randf() >= coin_chance:
		return 0
	return random.randi_range(coin_minimum, maxi(coin_minimum, coin_maximum))
