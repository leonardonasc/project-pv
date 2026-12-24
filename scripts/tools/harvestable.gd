extends Area2D
class_name Harvestable
## Torna coletável o objeto pai. Só objetos com este nó reagem a ferramentas; os
## demais são decoração ou estrutura. Use as cenas de scenes/objects/harvestable/:
## arraste uma para dentro do objeto, ou apague o nó para torná-lo decorativo.

const GROUP := &"harvestable"

## Ferramenta que o atinge: "tree" (toda madeira), "rock" ou "vegetation".
@export var kind: StringName
## Resistência. Cada golpe tira dela o poder da ferramenta.
@export_range(1, 50, 1) var durability := 3
## Número fixo de golpes, seja qual for o poder da ferramenta. 0 = vale a
## resistência.
@export_range(0, 50, 1) var fixed_blows := 0
## Ferramenta mais fraca que consegue atingi-lo.
@export var minimum_tier := ToolData.Tier.BASIC
@export var drop: ItemData
@export_range(0, 99, 1) var drop_quantity := 1
## Dias até o objeto voltar depois de coletado. 0 = não volta.
@export_range(0, 112, 1) var regrow_days := 0
## Objeto que fica no lugar, como um toco. Opcional. Também pode ser coletável.
@export var leaves: PackedScene
## Efeito ao quebrar, com raiz LootBurst. Opcional.
@export var break_effect: PackedScene

## Golpes já dados. Guardado no save só por objetos com estado próprio.
var blows := 0
var _removed := false

@onready var _remaining := durability


func _ready() -> void:
	add_to_group(GROUP)


## Por que a ferramenta não pode agir, ou vazio se pode.
func refusal(tool: ToolData, bag: Inventory) -> String:
	if tool.tier < minimum_tier:
		return "Ferramenta fraca demais: é preciso uma %s" % ToolData.TIER_NAMES[minimum_tier]
	if not bag.can_add_all(_items()):
		return "Inventário cheio"
	return ""


func blows_needed(tool: ToolData) -> int:
	return fixed_blows if fixed_blows > 0 else ceili(float(durability) / tool.power)


func has_regrown(days: int) -> bool:
	return regrow_days > 0 and days >= regrow_days


func is_available() -> bool:
	return not _removed


## Base do objeto no chão: de onde se mede o alcance.
func base() -> Rect2:
	return Selection.shape_rect(self)


func is_pointed_at(point: Vector2) -> bool:
	return Selection.is_over(get_parent(), point)


func hit(power: int, bag: Inventory) -> void:
	blows += 1
	_remaining -= power
	var broken := blows >= fixed_blows if fixed_blows > 0 else _remaining <= 0
	if not broken:
		_shake()
		return
	var items := _items()
	if not bag.add_all(items):
		return
	var wallet := get_node("/root/GameSession").wallet as Wallet
	var coins := mini(_coins(), wallet.currency.maximum_balance - wallet.balance)
	if coins > 0:
		wallet.collect(coins)
	var map := _map()
	if break_effect != null and map != null:
		var effect := break_effect.instantiate() as LootBurst
		effect.position = (get_parent() as Node2D).position
		get_parent().add_sibling(effect)
		effect.play(items, map.find_player(), wallet.currency.icon if coins > 0 else null)
	# Um objeto que muda de lugar é identificado pelo estado dos móveis, e não volta.
	var piece := get_parent().get_node_or_null("Movable") as Movable
	if piece != null and map != null:
		_removed = true
		FurnitureState.destroy(map, piece)
		return
	if map != null:
		map.record_harvest(self)
	remove_from_map()


## Retira o objeto do mapa e deixa o que sobra dele. Também usada ao restaurar o
## estado de um mapa já visitado.
func remove_from_map() -> void:
	_removed = true
	var object := get_parent() as Node2D
	if leaves != null:
		var rest := leaves.instantiate() as Node2D
		# Nome previsível: o save identifica pelo caminho o que também for coletado.
		rest.name = object.name + "Rest"
		rest.position = object.position
		object.add_sibling(rest)
	object.queue_free()


# Um objeto com conteúdo próprio, como um barril de loot, decide o que solta.
func _items() -> Array[ItemStack]:
	var object := get_parent()
	if object != null and object.has_method("loot_items"):
		return object.loot_items()
	var items: Array[ItemStack] = []
	if drop != null and drop_quantity > 0:
		items.append(ItemStack.new(drop, drop_quantity))
	return items


func _coins() -> int:
	var object := get_parent()
	return object.loot_coins() if object != null and object.has_method("loot_coins") else 0


# O que sobra de uma árvore não pertence à cena do mapa, então owner não serve.
func _map() -> WorldMap:
	var node := get_parent()
	while node != null and not node is WorldMap:
		node = node.get_parent()
	return node as WorldMap


func _shake() -> void:
	var sprite := Selection.sprite_of(get_parent())
	if sprite == null:
		return
	var tween := create_tween()
	for x: float in [1.0, -1.0, 1.0, 0.0]:
		tween.tween_property(sprite, "position:x", x, 0.04)
