extends StaticBody2D
class_name Fence
## Segmento de cerca, um por tile. Liga-se sozinho aos vizinhos inteiros; danificado, não
## se liga a nada e pode ser reparado com madeira. O estado só muda por ação do jogador.

enum Condition { INTACT, DAMAGED }
## Orientações: para que lados o segmento se liga.
enum Links { ALL, ACROSS, DOWN }

const NORTH := 1
const EAST := 2
const SOUTH := 4
const WEST := 8
const STEPS := { NORTH: Vector2i.UP, EAST: Vector2i.RIGHT, SOUTH: Vector2i.DOWN, WEST: Vector2i.LEFT }
# Tile da folha para cada combinação de vizinhos ligados.
const TILES: Array[Vector2i] = [Vector2i(1, 4), Vector2i(1, 4), Vector2i(1, 3), Vector2i(0, 2), Vector2i(0, 1), Vector2i(0, 1), Vector2i(0, 0), Vector2i(0, 0), Vector2i(2, 3), Vector2i(2, 2), Vector2i(1, 2), Vector2i(1, 2), Vector2i(2, 0), Vector2i(2, 0), Vector2i(1, 2), Vector2i(1, 2)]
const DAMAGED_TILE := Vector2i(1, 0)
# Da origem do objeto, na base, até o centro do tile.
const TO_CENTER := Vector2(0, -5)

@export var condition := Condition.INTACT
@export var intact_item: DecorationData
@export var damaged_item: DecorationData
@export_group("Reparo")
@export var repair_material: ItemData
@export_range(1, 99, 1) var repair_cost := 2

@onready var _first_condition := condition
@onready var _point: InteractionPoint = $InteractionPoint


func _ready() -> void:
	_point.interacted.connect(func(_from: InteractionPoint, player: PlayerController) -> void: _repair_for(player))
	_show_condition()


## Religa todas as cercas de um mapa conforme os vizinhos de agora.
static func connect_all(map: WorldMap) -> void:
	var by_cell := _by_cell(map)
	for cell in by_cell:
		by_cell[cell]._show_links(by_cell[cell]._links_at(cell, by_cell))


func movable() -> Movable:
	return $Movable


func is_damaged() -> bool:
	return condition == Condition.DAMAGED


func facing_count() -> int:
	return 1 if is_damaged() else Links.size()


## Desenho que o segmento teria em outro lugar do mapa.
func region_at(map: WorldMap, place: Vector2) -> Rect2:
	return _region(_links_at(_cell_of(place), _by_cell(map)))


## Gasta a madeira e conserta. Falso, sem gastar nada, se ela não for suficiente.
func repair(bag: Inventory) -> bool:
	if not is_damaged() or not bag.remove(repair_material.id, repair_cost):
		return false
	condition = Condition.INTACT
	_show_condition()
	var map := _map()
	if map != null:
		FurnitureState.touch(map)
	return true


func save_state() -> Dictionary:
	return {"condition": condition} if condition != _first_condition else {}


func load_state(state: Dictionary) -> void:
	condition = Condition.DAMAGED if int(state.get("condition", condition)) == Condition.DAMAGED else Condition.INTACT
	_show_condition()


func _map() -> WorldMap:
	var node := get_parent()
	while node != null and not node is WorldMap:
		node = node.get_parent()
	return node as WorldMap


func _repair_for(player: PlayerController) -> void:
	var feed := (player.get_node("Hud") as PlayerHud).feed
	var bag := (player.get_node("Inventory") as PlayerInventory).bag
	if repair(bag):
		($Sound as AudioStreamPlayer).play()
		feed.notify("Cerca reparada: -%d %s" % [repair_cost, repair_material.display_name])
	else:
		feed.notify("O reparo custa %d %s, e você tem %d" % [repair_cost, repair_material.display_name, bag.count_of(repair_material.id)])


func _show_condition() -> void:
	movable().item = damaged_item if is_damaged() else intact_item
	_point.enabled = is_damaged()
	_point.prompt = "Reparar (%d %s)" % [repair_cost, repair_material.display_name]
	_show_links(0)


func _show_links(links: int) -> void:
	($Sprite2D as Sprite2D).region_rect = _region(links)
	for link: int in STEPS:
		(get_node({NORTH: "North", EAST: "East", SOUTH: "South", WEST: "West"}[link]) as CollisionShape2D).disabled = links & link == 0


func _region(links: int) -> Rect2:
	return Rect2((DAMAGED_TILE if is_damaged() else TILES[links]) * WorldMap.TILE, Vector2.ONE * WorldMap.TILE)


func _links_at(cell: Vector2i, by_cell: Dictionary[Vector2i, Fence]) -> int:
	var links := 0
	for link: int in STEPS:
		var other: Fence = by_cell.get(cell + STEPS[link])
		if other != null and other != self and _allows(link) and other._allows(link):
			links |= link
	return links


# Uma ligação vale para os dois lados: esquerda e direita são o mesmo sentido.
func _allows(link: int) -> bool:
	if is_damaged():
		return false
	var links := movable().facing
	return links == Links.ALL or (links == Links.ACROSS) == (link == EAST or link == WEST)


static func _cell_of(place: Vector2) -> Vector2i:
	return PlayerTargeting.cell_at(place + TO_CENTER)


static func _by_cell(map: WorldMap) -> Dictionary[Vector2i, Fence]:
	var found: Dictionary[Vector2i, Fence] = {}
	for fence: Fence in map.find_children("*", "Fence", true, false):
		found[_cell_of(fence.movable().place)] = fence
	return found
