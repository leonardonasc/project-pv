extends RefCounted
class_name DailySpawner
## Aplica as regras DailySpawn de um mapa: escolhe lugares livres, alcançáveis a pé e
## visíveis, em que nada fica bloqueado.
##
## Trabalha só com retângulos, e não com a física, porque roda no mesmo quadro em que o
## mapa é montado.

const STEP := 8

var _map: WorldMap
var _solids: Array[Rect2] = []
# Desenhos que esconderiam o objeto.
var _drawings: Array[Rect2] = []
var _reach: Dictionary[Vector2i, bool] = {}


## Gera os objetos de um ou mais dias. A mesma semente dá sempre os mesmos lugares.
static func run(map: WorldMap, days: int, from_seed: int) -> void:
	if days <= 0 or map.daily_spawns.is_empty():
		return
	var random := RandomNumberGenerator.new()
	random.seed = from_seed
	for rule in map.daily_spawns:
		var amount := 0
		for _day in days:
			amount += random.randi_range(rule.daily_minimum, maxi(rule.daily_minimum, rule.daily_maximum))
		amount = mini(amount, rule.max_active - active(map, rule).size())
		if amount > 0:
			DailySpawner.new(map)._spawn(rule, amount, random)


static func active(map: WorldMap, rule: DailySpawn) -> Array[Movable]:
	return FurnitureState.pieces_of(map).filter(func(piece: Movable) -> bool: return piece.item == rule.item)


func _init(map: WorldMap) -> void:
	_map = map
	_solids = PlacementArea.tile_bodies(map) + PlacementArea.boundaries(map)
	for shape: CollisionShape2D in map.find_children("*", "CollisionShape2D", true, false):
		var owner_node := shape.get_parent()
		if owner_node is StaticBody2D and not owner_node.is_in_group(&"map_bounds") and not shape.disabled and not _is_leaving(owner_node):
			_solids.append(shape.global_transform * shape.shape.get_rect())
	for found: Node in map.find_children("*", "Sprite2D", true, false):
		var object := found.get_parent()
		if (object is StaticBody2D or object.has_node("Harvestable") or object.has_node("Movable")) and not _is_leaving(object):
			_drawings.append(Selection.visual(object))
	_walk_from(map.world_spawn(WorldMap.DEFAULT_ENTRY))


## Lugares possíveis para uma regra, sem contar a distância entre os gerados.
func places(rule: DailySpawn) -> PackedVector2Array:
	var keep_clear := _keep_clear(rule.clearance)
	var found := PackedVector2Array()
	for y in _map.map_size_tiles.y:
		for x in _map.map_size_tiles.x:
			var tile := Rect2(Vector2(x, y) * WorldMap.TILE, Vector2.ONE * WorldMap.TILE)
			if _suits(tile, rule, keep_clear):
				found.append(tile.position + Vector2(8, 14))
	return found


func _spawn(rule: DailySpawn, amount: int, random: RandomNumberGenerator) -> void:
	var taken := active(_map, rule).map(func(piece: Movable) -> Vector2: return piece.place)
	var options := places(rule)
	while amount > 0 and not options.is_empty():
		var index := random.randi_range(0, options.size() - 1)
		var at := options[index]
		options.remove_at(index)
		if taken.any(func(other: Vector2) -> bool: return other.distance_to(at) < rule.spacing):
			continue
		var piece := rule.item.create()
		if piece == null:
			return
		FurnitureState.put_new(_map, piece, at, null, {"seed": random.randi_range(1, 0x7fffffff)})
		taken.append(at)
		amount -= 1


# Com a volta toda livre e alcançável, o objeto nunca fecha uma passagem.
func _suits(tile: Rect2, rule: DailySpawn, keep_clear: Array[Rect2]) -> bool:
	for corner: Vector2 in [Vector2(1, 1), Vector2(15, 1), Vector2(1, 15), Vector2(15, 15)]:
		if _map.surface_of_tile(tile.position + corner) not in rule.surfaces:
			return false
	for area in _drawings + keep_clear:
		if area.intersects(tile):
			return false
	var around := Rect2i(Vector2i(tile.position) / STEP - Vector2i.ONE, Vector2i.ONE * 5)
	for y in range(around.position.y, around.end.y):
		for x in range(around.position.x, around.end.x):
			if not _reach.has(Vector2i(x, y)):
				return false
	return true


func _keep_clear(margin: int) -> Array[Rect2]:
	var found: Array[Rect2] = []
	for door: Node in _map.find_children("*", "MapTransition", true, false):
		found.append(Selection.shape_rect(door).grow(margin))
	for entry: Node2D in _map.find_children("*", "EntryPoint", true, false):
		found.append(Rect2(entry.global_position, Vector2.ZERO).grow(margin))
	# A área de cultivo inteira, mesmo onde ainda não há plantação.
	var field := _map.find_field()
	if field != null:
		for zone: CollisionShape2D in field.get_node("Zones").get_children():
			found.append(zone.global_transform * zone.shape.get_rect())
	return found


func _walk_from(start: Vector2) -> void:
	var size := _map.map_size_tiles * WorldMap.TILE / STEP
	var blocked: Dictionary[Vector2i, bool] = {}
	# Posições do jogador em que o corpo dele, de 12 x 4 acima dos pés, tocaria o sólido.
	for solid in _solids:
		var area := Rect2(solid.position - Vector2(6, 0), solid.size + Vector2(12, 4)).grow(-0.01)
		var first := Vector2i((area.position / STEP).ceil())
		var last := Vector2i((area.end / STEP).floor())
		for y in range(maxi(first.y, 0), mini(last.y, size.y) + 1):
			for x in range(maxi(first.x, 0), mini(last.x, size.x) + 1):
				blocked[Vector2i(x, y)] = true
	var queue: Array[Vector2i] = [Vector2i((start / STEP).round())]
	_reach[queue[0]] = true
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := cell + step
			if not _reach.has(next) and not blocked.has(next) and Rect2i(Vector2i.ZERO, size).has_point(next):
				_reach[next] = true
				queue.append(next)


func _is_leaving(node: Node) -> bool:
	while node != _map and node != null:
		if node.is_queued_for_deletion():
			return true
		node = node.get_parent()
	return false
