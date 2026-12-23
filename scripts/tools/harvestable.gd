extends Area2D
class_name Harvestable
## Torna coletável o objeto pai. Só objetos com este nó reagem a ferramentas; os
## demais são decoração. Use as cenas prontas em scenes/objects/harvestable/.

## Ferramenta que o atinge: "tree", "rock" ou "vegetation".
@export var kind: StringName
@export_range(1, 50, 1) var durability := 3
@export var minimum_tier := 1
@export var drop: ItemData
@export_range(0, 99, 1) var drop_quantity := 1
## Objeto que fica no lugar, como um toco. Opcional.
@export var leaves: PackedScene

@onready var _remaining := durability


## Por que a ferramenta não pode agir, ou vazio se pode.
func refusal(tool: ToolData, bag: Inventory) -> String:
	if tool.tier < minimum_tier:
		return "Esta ferramenta não é forte o bastante"
	if _gives_items() and not bag.can_add(drop, drop_quantity):
		return "Inventário cheio"
	return ""


func highlight_rect() -> Rect2:
	var shape_node := $CollisionShape2D as CollisionShape2D
	return shape_node.global_transform * shape_node.shape.get_rect()


func hit(power: int, bag: Inventory) -> void:
	_remaining -= power
	if _remaining > 0:
		_shake()
		return
	if _gives_items():
		bag.add(drop, drop_quantity)
	var map := owner as WorldMap
	if map != null:
		map.record_harvest(self)
	remove_from_map()


## Retira o objeto do mapa e deixa o que sobra dele. Também usada ao restaurar o
## estado de um mapa já visitado.
func remove_from_map() -> void:
	var object := get_parent() as Node2D
	if leaves != null:
		var rest := leaves.instantiate() as Node2D
		rest.position = object.position
		object.add_sibling(rest)
	object.queue_free()


func _gives_items() -> bool:
	return drop != null and drop_quantity > 0


func _shake() -> void:
	var sprite := get_parent().get_node_or_null("Sprite2D") as Sprite2D
	if sprite == null:
		return
	var tween := create_tween()
	for x: float in [1.0, -1.0, 1.0, 0.0]:
		tween.tween_property(sprite, "position:x", x, 0.04)
