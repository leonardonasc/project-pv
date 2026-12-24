extends RefCounted
class_name FurnitureLayout
## Regras de posicionamento de um objeto em um mapa. Mede uma vez o espaço livre sem
## ele e depois responde, para cada ponto do mouse, qual é o lugar, se serve e por quê.
##
## As paredes ajustam o lugar; os outros objetos só o tornam inválido.

const NO_ROOM := "Não cabe aqui"
const BLOCKS_WAY := "Bloqueia a passagem"
const BLOCKS_USE := "Deixe um lado livre para usar o móvel"
const SCENERY_LAYER := 1 << 0
## Volta do objeto em que se procura um desvio antes de examinar o mapa todo.
const DETOUR := 32.0
const HAND := float(PlayerTargeting.HAND_REACH * WorldMap.TILE)

var piece: Movable
## Piso ou parede em que o objeto pode ficar. Null ao ar livre.
var area: PlacementArea

var _map: WorldMap
var _step := 4
var _space: PhysicsDirectSpaceState2D
var _player_shape: Shape2D
# Corpo do jogador em relação à posição dele.
var _player_body: Rect2
var _player_at: Vector2
var _others: Array[Movable] = []
# Posições possíveis segundo as paredes.
var _places := PackedVector2Array()
# Posições que valem mesmo fora do grid: a de origem e as de fábrica.
var _marks := PackedVector2Array()
# Falso para um objeto que ainda está na mochila.
var _on_map := false
var _origin_facing := 0
var _group: HeldGroup
var _free: Dictionary[Vector2i, bool] = {}
var _seed := Vector2i.ZERO
# O que precisa continuar acessível: só o que já era antes de mexer no móvel.
var _entries: Array[Vector2i] = []
var _doors: Array[Rect2] = []
# Pontos alcançáveis em que o jogador toca cada porta.
var _door_cells: Array[Array] = []
var _usable: Array[InteractionPoint] = []


## group é a lembrança do que acabou de ser pego: o lugar de origem vale mesmo fora do
## grid.
func _init(map: WorldMap, moved: Movable, player: PlayerController, group: HeldGroup = null) -> void:
	_group = group
	_map = map
	piece = moved
	_on_map = piece.is_inside_tree()
	_origin_facing = piece.facing
	_step = map.path_step
	_space = map.get_world_2d().direct_space_state
	for other in FurnitureState.pieces_of(map):
		if other != piece and other.support != piece:
			_others.append(other)
	_player_shape = (player.get_node("CollisionShape2D") as CollisionShape2D).shape
	_player_body = Selection.shape_rect(player)
	_player_at = player.global_position
	_player_body.position -= _player_at
	if not map.outdoors:
		area = PlacementArea.for_kind(map, piece.kind)
	refit()
	if piece.kind == Movable.Kind.FLOOR:
		_measure_free_cells()
		_find_needs()


## Refaz as posições possíveis depois de uma rotação.
func refit() -> void:
	_marks.clear()
	if _on_map and piece.support == null and piece.facing == _origin_facing:
		_marks.append(piece.place)
	if _group != null and _group.support_uid.is_empty() and _group.facing == piece.facing:
		_marks.append(_group.origin)
	if area == null:
		return
	if not piece.is_collectible():
		_marks.append(piece.home)
	else:
		for spot: Dictionary in _map.factory_spots.get(piece.item.id, []):
			if spot.facing == piece.facing:
				_marks.append(spot.at)
	_places = area.places(piece.footprint_at(Vector2.ZERO), _map.furniture_grid)
	_places.append_array(_marks)


## Atualiza a posição do jogador, que pode andar com uma decoração na mão.
func follow(player: PlayerController) -> void:
	if player.global_position != _player_at:
		_player_at = player.global_position
		_find_seed()


## Lugar correspondente a um ponto do mouse. grip é a distância do ponto em que o
## móvel foi pego até a base dele.
func spot_at(pointer: Vector2, grip: Vector2) -> FurnitureSpot:
	if piece.kind == Movable.Kind.SMALL:
		for other in _others:
			if other.has_surface() and other.is_pointed_at(pointer):
				return _on_surface(other, pointer)
	var spot := FurnitureSpot.new()
	spot.place = _place_near(pointer + grip)
	# O lugar de origem está reservado, então sempre serve, a menos que o jogador esteja
	# nele: é como desistir.
	if _on_map and piece.support == null and spot.place == piece.place and piece.facing == _origin_facing and not _is_on_player(spot):
		spot.valid = true
	else:
		_check(spot)
	return spot


## Avalia um lugar exato, no chão ou em cima de um móvel.
func spot_of(place: Vector2, on: Movable) -> FurnitureSpot:
	if on != null:
		return _on_surface(on, place)
	var spot := FurnitureSpot.new()
	spot.place = place
	_check(spot)
	return spot


# O lugar mais próximo que as paredes permitem. Além delas, é o encostado nelas.
func _place_near(point: Vector2) -> Vector2:
	var reach := _map.furniture_grid * 0.5
	var mark := PlacementArea.nearest(point, _marks)
	if mark.is_finite() and maxf(absf(mark.x - point.x), absf(mark.y - point.y)) <= reach:
		return mark
	if area == null:
		var grid := Vector2.ONE * (piece.grid if piece.grid > 0 else _map.furniture_grid)
		var corner := piece.footprint_at(Vector2.ZERO).position
		return (point + corner).snapped(grid) - corner
	# De preferência na mesma coluna ou fileira do mouse: além de uma parede, o objeto
	# encosta bem em frente, em vez de escapar pelo vão da porta.
	var in_line := PackedVector2Array()
	for option in _places:
		if minf(absf(option.x - point.x), absf(option.y - point.y)) <= reach:
			in_line.append(option)
	var near := PlacementArea.nearest(point, in_line if not in_line.is_empty() else _places)
	return near if near.is_finite() else point.round()


func _on_surface(on: Movable, pointer: Vector2) -> FurnitureSpot:
	var spot := FurnitureSpot.new()
	spot.support = on
	var grid := float(_map.furniture_grid)
	var limit := floorf(maxf(on.surface_width - piece.base().size.x, 0.0) * 0.5 / grid) * grid
	spot.place = on.surface_point(clampf(snappedf(pointer.x - on.place.x, grid), -limit, limit), on.place)
	spot.valid = true
	for other in _others:
		if other.support == on and absf(other.place.x - spot.place.x) < (other.base().size.x + piece.base().size.x) * 0.5:
			spot.valid = false
			spot.reason = NO_ROOM
	return spot


func _check(spot: FurnitureSpot) -> void:
	spot.reason = NO_ROOM
	var taken := piece.footprint_at(spot.place)
	# Um pixel de folga deixa os objetos encostarem uns nos outros.
	if not _map.is_within_furniture_reach(_player_at + PlayerTargeting.FEET, taken):
		spot.reason = PlayerTargeting.TOO_FAR
		return
	if not (area.fits(taken) if area != null else _is_open_ground(taken)) or _hits_object(taken.grow(-1.0)):
		return
	if piece.kind == Movable.Kind.FLOOR:
		var body := piece.body_at(spot.place)
		if _is_on_player(spot):
			return
		spot.reason = _blocked_access(spot, body)
		if not spot.reason.is_empty():
			return
	spot.reason = ""
	spot.valid = true


func _is_on_player(spot: FurnitureSpot) -> bool:
	return piece.kind == Movable.Kind.FLOOR and piece.body_at(spot.place).intersects(Rect2(_player_body.position + _player_at, _player_body.size))


# Ao ar livre: dentro do mapa, em terra firme, fora da terra preparada e sem nada que
# possa ser coletado embaixo.
func _is_open_ground(taken: Rect2) -> bool:
	if not Rect2(Vector2.ZERO, _map.map_size_tiles * WorldMap.TILE).encloses(taken):
		return false
	var field := _map.find_field()
	var first := PlayerTargeting.cell_at(taken.position)
	var last := PlayerTargeting.cell_at(taken.end - Vector2.ONE)
	for y in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			var cell := Vector2i(x, y)
			if _map.surface_of_tile((Vector2(cell) + Vector2(0.5, 0.5)) * WorldMap.TILE).is_empty():
				return false
			if field != null and (field.is_tilled(cell) or field.plant_at(cell) != null):
				return false
	for found: Harvestable in _map.find_children("*", "Harvestable", true, false):
		if found.is_available() and found.get_parent() != piece.object() and not found.get_parent().has_node("Movable") and found.base().intersects(taken):
			return false
	return true


# Tapetes só disputam lugar com tapetes, e objetos de parede com os da parede.
func _hits_object(taken: Rect2) -> bool:
	for other in _others:
		if _level(other) == _level(piece) and other.support == null and taken.intersects(other.base()):
			return true
	if piece.kind == Movable.Kind.WALL:
		return _hits_fixed_drawing(taken)
	# O que é fixo na sala. As paredes já foram consideradas em area.
	var shape := RectangleShape2D.new()
	shape.size = taken.size
	for hit in _space.intersect_shape(_query(shape, taken.get_center(), _bodies(FurnitureState.pieces_of(_map))), 32):
		if area == null or not (hit.collider is TileMapLayer or (hit.collider as Node).is_in_group(&"map_bounds")):
			return true
	return false


# Janelas e a chaminé: o que está desenhado na parede e não tem Movable.
func _hits_fixed_drawing(taken: Rect2) -> bool:
	for kind: Movable.Kind in [Movable.Kind.WALL, Movable.Kind.FLOOR]:
		for object in _map.furniture_parent(kind).get_children():
			if not object.has_node("Movable") and Selection.visual(object).intersects(taken):
				return true
	return false


func _level(other: Movable) -> int:
	return Movable.Kind.FLOOR if other.kind == Movable.Kind.SMALL else other.kind


func _blocked_access(spot: FurnitureSpot, body: Rect2) -> String:
	if _usable.is_empty() and spot_followers().is_empty() and _has_detour(body):
		return ""
	var reach := _reachable(body)
	for cell in _entries:
		if not reach.has(cell):
			return BLOCKS_WAY
	for door in _doors:
		if not _touches(reach, door):
			return BLOCKS_WAY
	for point in _usable:
		if not _can_use(point, reach, spot, body):
			return BLOCKS_USE
	for entry in spot_followers():
		var beside := _space_beside(entry, reach, spot)
		if not beside.is_finite():
			return BLOCKS_USE
		spot.entries[entry] = beside
	return ""


## Pontos de chegada que precisam de espaço ao lado de um móvel: os que já acompanham um
## e os que esperam por este.
func spot_followers() -> Array[EntryPoint]:
	var found := FurnitureState.followers_of(_map)
	for entry: EntryPoint in _map.find_children("*", "EntryPoint", true, false):
		if entry.waits_for(piece.object()):
			found.append(entry)
	return found


# Resposta rápida para o caso comum: se em volta do objeto ainda se passa de qualquer
# lado para qualquer outro, ele não separa nada.
func _has_detour(body: Rect2) -> bool:
	for cell in _entries:
		if _body_at(Vector2(cell) * _step).intersects(body):
			return false
	for cells in _door_cells:
		if cells.all(func(cell: Vector2i) -> bool: return _body_at(Vector2(cell) * _step).intersects(body)):
			return false
	var around := body.grow(DETOUR)
	var first := Vector2i((around.position / _step).ceil())
	var last := Vector2i((around.end / _step).floor())
	var near: Dictionary[Vector2i, bool] = {}
	for y in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			var cell := Vector2i(x, y)
			if _free.has(cell) and not _body_at(Vector2(cell) * _step).intersects(body):
				near[cell] = true
	if near.is_empty():
		return false
	var queue: Array[Vector2i] = [near.keys()[0]]
	near.erase(queue[0])
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if near.erase(cell + step):
				queue.append(cell + step)
	return near.is_empty()


func _measure_free_cells() -> void:
	var ignored := _bodies([piece])
	var size := _map.map_size_tiles * WorldMap.TILE / _step
	for y in size.y:
		for x in size.x:
			var at := Vector2(x, y) * _step
			if _map.ground_tile_at(at) != null and _space.intersect_shape(_query(_player_shape, _body_at(at).get_center(), ignored), 1).is_empty():
				_free[Vector2i(x, y)] = true


func _find_seed() -> void:
	_seed = _cell(_player_at)
	if not _free.has(_seed):
		_seed = _nearest_free(_player_at)


func _find_needs() -> void:
	_find_seed()
	var here := piece.body_at(piece.place) if _on_map else Rect2()
	var reach := _reachable(here)
	for entry: EntryPoint in _map.find_children("*", "EntryPoint", true, false):
		if entry.beside == null and not entry.is_waiting() and reach.has(_cell(entry.global_position)):
			_entries.append(_cell(entry.global_position))
	for door: MapTransition in _map.find_children("*", "MapTransition", true, false):
		if _touches(reach, Selection.shape_rect(door)):
			_doors.append(Selection.shape_rect(door))
			_door_cells.append(reach.keys().filter(func(cell: Vector2i) -> bool: return _body_at(Vector2(cell) * _step).intersects(Selection.shape_rect(door))))
	var now := FurnitureSpot.new()
	now.place = piece.place
	for point: InteractionPoint in _map.find_children("*", "InteractionPoint", true, false):
		if point.enabled and point.keep_reachable and _can_use(point, reach, now, here):
			_usable.append(point)
	# O que está na mão também precisa ficar com um lado livre.
	if not _on_map:
		for point: InteractionPoint in piece.object().find_children("*", "InteractionPoint", true, false):
			if point.enabled and point.keep_reachable:
				_usable.append(point)


# Pontos em que o jogador consegue chegar a pé com uma área ocupada.
func _reachable(occupied: Rect2) -> Dictionary[Vector2i, bool]:
	var visited: Dictionary[Vector2i, bool] = {_seed: true}
	var queue: Array[Vector2i] = [_seed]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := cell + step
			if _free.has(next) and not visited.has(next) and not _body_at(Vector2(next) * _step).intersects(occupied):
				visited[next] = true
				queue.append(next)
	return visited


func _touches(reach: Dictionary[Vector2i, bool], zone: Rect2) -> bool:
	return reach.keys().any(func(cell: Vector2i) -> bool: return _body_at(Vector2(cell) * _step).intersects(zone))


# Existe um ponto ao alcance do objeto e sem nada no meio.
func _can_use(point: InteractionPoint, reach: Dictionary[Vector2i, bool], spot: FurnitureSpot, body: Rect2) -> bool:
	var moved := point.get_parent() == piece.object()
	var target := point.base() if point.is_inside_tree() else _base_in_hand(point)
	if moved:
		target.position += spot.place - piece.place
	var ignored := _bodies([piece])
	if point.get_parent() is CollisionObject2D:
		ignored.append((point.get_parent() as CollisionObject2D).get_rid())
	for cell in reach:
		var feet := Vector2(cell) * _step + PlayerTargeting.FEET
		var nearest := feet.clamp(target.position, target.end)
		var gap := (nearest - feet).abs()
		if maxf(gap.x, gap.y) > HAND - _step or (not moved and _crosses(feet, nearest, body)):
			continue
		if gap == Vector2.ZERO:
			return true
		if _space.intersect_ray(PhysicsRayQueryParameters2D.create(feet, nearest, SCENERY_LAYER, ignored)).is_empty():
			return true
	return false


func _base_in_hand(point: InteractionPoint) -> Rect2:
	var shape := point.get_node("CollisionShape2D") as CollisionShape2D
	return piece.object().transform * (point.transform * (shape.transform * shape.shape.get_rect()))


# Lugar livre encostado no móvel que o ponto de chegada acompanha; o atual, se servir.
func _space_beside(entry: EntryPoint, reach: Dictionary[Vector2i, bool], spot: FurnitureSpot) -> Vector2:
	var moved := entry.beside == piece.object() or entry.beside == null
	var around := Selection.shape_rect(entry.beside) if entry.beside != null else piece.body_at(piece.place)
	var shift := spot.place - piece.place if moved else Vector2.ZERO
	around.position += shift
	var half := _player_body.size.x * 0.5 + 2.0
	var middle := around.get_center()
	var now := entry.global_position + shift if entry.beside != null else Vector2.INF
	for at: Vector2 in [now, Vector2(around.end.x + half, middle.y), Vector2(around.position.x - half, middle.y), Vector2(middle.x, around.end.y + _player_body.size.y + 2.0), Vector2(middle.x, around.position.y - 2.0)]:
		if not at.is_finite():
			continue
		var cell := _cell(at)
		if reach.has(cell):
			return at if at == entry.global_position else Vector2(cell) * _step
	return Vector2.INF


func _crosses(from: Vector2, to: Vector2, body: Rect2) -> bool:
	var steps := maxi(ceili(from.distance_to(to) / 2.0), 1)
	for index in steps + 1:
		if body.has_point(from.lerp(to, float(index) / steps)):
			return true
	return false


func _bodies(pieces: Array) -> Array[RID]:
	var found: Array[RID] = []
	for other: Movable in pieces:
		if other.object() is CollisionObject2D:
			found.append((other.object() as CollisionObject2D).get_rid())
	return found


func _query(shape: Shape2D, center: Vector2, ignored: Array[RID]) -> PhysicsShapeQueryParameters2D:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, center)
	query.collision_mask = SCENERY_LAYER
	query.exclude = ignored
	return query


func _body_at(at: Vector2) -> Rect2:
	return Rect2(_player_body.position + at, _player_body.size)


func _cell(at: Vector2) -> Vector2i:
	return Vector2i((at / _step).round())


func _nearest_free(at: Vector2) -> Vector2i:
	var best := _cell(at)
	var distance := INF
	for cell in _free:
		var away := at.distance_squared_to(Vector2(cell) * _step)
		if away < distance:
			distance = away
			best = cell
	return best
