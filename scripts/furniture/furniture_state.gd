extends RefCounted
class_name FurnitureState
## Móveis, cercas, barris e decorações de um mapa como parte do estado dele, e o único
## lugar em que um objeto passa do mapa para a mochila ou da mochila para o mapa. Cada
## passagem acontece inteira ou não acontece, então o objeto nunca está em dois lugares.
##
## Só guarda o que mudou em relação à cena; o conteúdo dos baús é guardado à parte, pelo
## storage_id.

const BAG_FULL := "Sem espaço no inventário"
const NOT_STORABLE := "Este móvel não pode ser guardado"
const FORMAT := 4
## Primeiro formato com os tampos dos móveis Penzilla.
const NEW_SURFACES := 4


## Anota o que a cena traz: quais objetos e em que lugares.
static func register(map: WorldMap) -> void:
	settle(map)
	if not map.furniture_editable:
		Fence.connect_all(map)
		return
	for piece in pieces_of(map):
		piece.factory_id = String(map.get_path_to(piece.object()))
		piece.uid = ObjectIds.of_scene(map.map_id, piece.factory_id)
		if piece.is_collectible():
			map.factory_decorations.append(piece.factory_id)
			if piece.support == null:
				map.factory_spots.get_or_add(piece.item.id, []).append({"at": piece.home, "facing": piece.home_facing})
	touch(map)


## Avisa que algo entrou, saiu ou mudou: prévias se refazem e cercas se religam.
static func touch(map: WorldMap) -> void:
	map.furniture_version += 1
	Fence.connect_all(map)


## Põe em cima do móvel certo os objetos desenhados sobre um tampo.
static func settle(map: WorldMap) -> void:
	var pieces := pieces_of(map)
	for piece in pieces:
		if piece.kind == Movable.Kind.SMALL:
			piece.set_place(piece.place, _support_at(piece.place, pieces))


## Leva um objeto, com tudo o que está em cima dele, para a mochila. Devolve o motivo da
## recusa, ou vazio; recusado, nada muda.
static func collect(map: WorldMap, piece: Movable, bag: Inventory) -> String:
	var group := piece.with_riders()
	var stacks: Array[ItemStack] = []
	for each in group:
		if not each.can_be_taken():
			return NOT_STORABLE
		stacks.append(ItemStack.new(each.item, 1, each.pack_state() if each.item.max_stack == 1 else {}, [each.uid]))
	if not bag.add_all(stacks):
		return BAG_FULL
	for each in group:
		_take_out(map, each)
	touch(map)
	return ""


## Põe no mapa um objeto que está na mochila, com os que vão em cima dele: riders é
## [{"piece", "uid", "offset"}]. Falso, sem mudar nada, se algum não está na mochila.
static func put(map: WorldMap, piece: Movable, uid: String, at: Vector2, on: Movable, bag: Inventory, riders: Array = []) -> bool:
	var group := [{"piece": piece, "uid": uid, "offset": Vector2.ZERO}] + riders
	var states := []
	for each: Dictionary in group:
		var slot := bag.slot_of(each.uid)
		if slot == -1 or bag.stack_at(slot).item != each.piece.item or each.piece.is_inside_tree() or find(map, each.uid) != null:
			return false
		states.append(bag.stack_at(slot).data)
	for index in group.size():
		bag.take_object(group[index].uid)
		put_new(map, group[index].piece, at + group[index].offset, piece if index > 0 else on, states[index], group[index].uid)
	return true


## Põe no mapa um objeto que não veio da mochila: do save ou recém-gerado. Um que já
## esteja no mapa é recusado.
static func put_new(map: WorldMap, piece: Movable, at: Vector2, on: Movable = null, state := {}, uid := "") -> bool:
	if not uid.is_empty() and find(map, uid) != null:
		push_error("O objeto %s já está no mapa." % uid)
		piece.object().free()
		return false
	piece.uid = uid if not uid.is_empty() else ObjectIds.create()
	map.furniture_parent(piece.kind).add_child(piece.object(), true)
	piece.load_state(state)
	piece.set_place(at, on)
	_give_followers(map, piece)
	touch(map)
	return true


## Objeto do mapa com uma identidade, ou null.
static func find(map: WorldMap, uid: String) -> Movable:
	for piece in pieces_of(map):
		if piece.uid == uid:
			return piece
	return null


## Tira do mapa, de vez, um objeto destruído.
static func destroy(map: WorldMap, piece: Movable) -> void:
	_take_out(map, piece)
	touch(map)


## {"format": 4, "places": id -> [x, y, orientação], "states": id -> estado próprio,
## "entries": ponto de chegada -> [x, y], "taken": ids recolhidos,
## "added": [{"id": identidade, "item": item, "at": [x, y], "facing": n, "state": {}}]}
static func capture(map: WorldMap) -> Dictionary:
	if not map.furniture_editable:
		return {}
	var places := {}
	var states := {}
	var added := []
	var present := {}
	for piece in pieces_of(map):
		var state := piece.save_state()
		if piece.added:
			added.append({"id": piece.uid, "item": String(piece.item.id), "at": [piece.place.x, piece.place.y], "facing": piece.facing, "state": state})
			continue
		present[piece.factory_id] = true
		if piece.place != piece.home or piece.facing != piece.home_facing:
			places[piece.factory_id] = [piece.place.x, piece.place.y, piece.facing]
		if not state.is_empty():
			states[piece.factory_id] = state
	var taken := Array(map.factory_decorations).filter(func(id: String) -> bool: return not present.has(id))
	var entries := {}
	for entry in followers_of(map):
		entries[String(entry.name)] = [entry.position.x, entry.position.y]
	if places.is_empty() and added.is_empty() and taken.is_empty() and states.is_empty():
		return {}
	return {"format": FORMAT, "places": places, "states": states, "entries": entries, "taken": taken, "added": added}


## Uma posição que não serve mais nunca faz perder o objeto: ele volta ao lugar de
## fábrica ou vai para o piso mais próximo.
static func restore(map: WorldMap, state: Dictionary, catalog: ItemCatalog) -> void:
	var by_id: Dictionary[String, Movable] = {}
	for piece in pieces_of(map):
		if not piece.added:
			by_id[piece.factory_id] = piece
	var added := _list(state.get("added")).filter(func(entry: Variant) -> bool: return entry is Dictionary)
	var taken := _list(state.get("taken"))
	for id: Variant in taken:
		if id is String and by_id.has(id) and by_id[id].is_collectible():
			_take_out(map, by_id[id])
			by_id.erase(id)
	for entry: Dictionary in added:
		_restore_added(map, entry, catalog)
	var places := _dictionary(state.get("places"))
	var states := _dictionary(state.get("states"))
	for id in by_id:
		by_id[id].load_state(_dictionary(states.get(id)))
		var point := _point(places.get(id))
		if point.is_finite():
			_turn(by_id[id], places[id][2] if places[id].size() > 2 else by_id[id].home_facing)
			by_id[id].set_place(point)
	if int(state.get("format", 0)) < NEW_SURFACES:
		_raise_to_new_surfaces(map)
	settle(map)
	_rescue(map)
	touch(map)
	var entries := _dictionary(state.get("entries"))
	for entry in followers_of(map):
		var point := _point(entries.get(String(entry.name)))
		if point.is_finite() and map.ground_tile_at(map.to_global(point)) != null:
			entry.position = point


static func pieces_of(map: WorldMap) -> Array[Movable]:
	var found: Array[Movable] = []
	found.assign(map.find_children("*", "Movable", true, false))
	return found


## Pontos de chegada que acompanham um móvel, como o de acordar ao lado da cama.
static func followers_of(map: WorldMap) -> Array[EntryPoint]:
	var found: Array[EntryPoint] = []
	for entry: Node in map.find_children("*", "EntryPoint", true, false):
		if (entry as EntryPoint).beside != null:
			found.append(entry)
	return found


static func _take_out(map: WorldMap, piece: Movable) -> void:
	var object := piece.object()
	piece.support = null
	for entry in followers_of(map):
		if entry.beside == object:
			entry.beside = null
	object.get_parent().remove_child(object)
	object.queue_free()


# Um ponto de chegada sem móvel passa a acompanhar o próximo do mesmo grupo.
static func _give_followers(map: WorldMap, piece: Movable) -> void:
	for entry: EntryPoint in map.find_children("*", "EntryPoint", true, false):
		if entry.waits_for(piece.object()):
			entry.beside = piece.object()


static func _restore_added(map: WorldMap, entry: Dictionary, catalog: ItemCatalog) -> void:
	var item := catalog.find(StringName(String(entry.get("item", "")))) as DecorationData
	var piece := item.create() if item != null else null
	if piece == null:
		push_warning("Objeto desconhecido ignorado: %s" % entry.get("item", ""))
		return
	var point := _point(entry.get("at"))
	if put_new(map, piece, point if point.is_finite() else Vector2.ZERO, null, _dictionary(entry.get("state")), String(entry.get("id", ""))):
		_turn(piece, entry.get("facing"))


# Uma folga de um pixel aceita posições salvas antes de a ocupação ser ajustada.
static func _rescue(map: WorldMap) -> void:
	if not map.furniture_editable:
		return
	if map.outdoors:
		_rescue_outdoors(map)
		return
	var areas := {false: PlacementArea.floor_of(map), true: PlacementArea.wall_of(map)}
	for piece in pieces_of(map):
		if not piece.added and piece.support == null and not areas[piece.kind == Movable.Kind.WALL].fits(piece.base().grow(-1.0)):
			_send_home(piece)
	settle(map)
	for piece in pieces_of(map):
		var area: PlacementArea = areas[piece.kind == Movable.Kind.WALL]
		if piece.support == null and not area.fits(piece.base().grow(-1.0)):
			var near := PlacementArea.nearest(piece.place, area.places(piece.footprint_at(Vector2.ZERO), map.furniture_grid))
			piece.set_place(near if near.is_finite() else piece.home)


static func _rescue_outdoors(map: WorldMap) -> void:
	var ground := Rect2(Vector2.ZERO, map.map_size_tiles * WorldMap.TILE)
	for piece in pieces_of(map):
		if not ground.encloses(piece.base()):
			if piece.added:
				piece.set_place(map.world_spawn(WorldMap.DEFAULT_ENTRY) + Vector2(WorldMap.TILE * 2, 0))
			else:
				_send_home(piece)


# O que estava em cima de um móvel sobe com o tampo novo.
static func _raise_to_new_surfaces(map: WorldMap) -> void:
	var pieces := pieces_of(map)
	for piece in pieces:
		if piece.kind != Movable.Kind.SMALL:
			continue
		for other in pieces:
			var away := (piece.place - other.place + Vector2(0, other.old_surface_height)).abs()
			if other.old_surface_height > 0.0 and away.x <= other.surface_width * 0.5 + 1.0 and away.y <= 1.0:
				piece.set_place(other.surface_point(piece.place.x - other.place.x, other.place))
				break


static func _send_home(piece: Movable) -> void:
	piece.set_facing(piece.home_facing)
	piece.set_place(piece.home)


static func _turn(piece: Movable, facing: Variant) -> void:
	if (facing is float or facing is int) and int(facing) != piece.facing:
		piece.set_facing(int(facing))


static func _support_at(point: Vector2, pieces: Array[Movable]) -> Movable:
	for piece in pieces:
		if piece.has_surface():
			var away := (point - piece.surface_point(0.0, piece.place)).abs()
			if away.x <= piece.surface_width * 0.5 + 1.0 and away.y <= 1.0:
				return piece
	return null


static func _list(value: Variant) -> Array:
	return value if value is Array else []


static func _dictionary(value: Variant) -> Dictionary:
	return value if value is Dictionary else {}


static func _point(value: Variant) -> Vector2:
	if value is Array and value.size() >= 2 and value.all(func(part: Variant) -> bool: return part is float or part is int):
		return Vector2(value[0], value[1])
	return Vector2.INF
