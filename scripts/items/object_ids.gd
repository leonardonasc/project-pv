extends RefCounted
class_name ObjectIds
## Identidade dos objetos que podem ser colocados no cenário. Cada um nasce com um id que
## o acompanha no mapa, na mochila, no baú e no save. O mesmo id nunca vale em dois
## lugares: clean() garante isso sobre o estado inteiro da partida.
##
## Um objeto que veio com a cena de um mapa tem o id "mapa:caminho do nó"; os demais, um
## número sorteado. Assim, se um objeto da cena está na mochila, sabe-se qual não deve
## reaparecer no mapa.


static func create() -> String:
	return "n" + Crypto.new().generate_random_bytes(8).hex_encode()


static func of_scene(map_id: StringName, path: String) -> String:
	return "%s:%s" % [map_id, path]


static func is_of_scene(id: String) -> bool:
	return id.contains(":")


## Tira do estado da partida qualquer objeto repetido e anota como retirados da cena os
## que estão em outro lugar. Se houver repetição, vale primeiro a mochila, depois os
## mapas e por fim os baús. Devolve quantos foram retirados.
static func clean(maps: Dictionary, bag: Array) -> int:
	var seen := {}
	var removed := _clean_slots(bag, seen)
	for state: Dictionary in maps.values():
		var furniture := _dictionary(state.get("furniture"))
		if furniture.get("added") is Array:
			var kept := []
			for entry: Variant in furniture.added:
				if entry is Dictionary and _claim(entry.get("id"), seen):
					kept.append(entry)
				else:
					removed += 1
			furniture.added = kept
	for state: Dictionary in maps.values():
		for slots: Variant in _dictionary(state.get("chests")).values():
			if slots is Array:
				removed += _clean_slots(slots, seen)
	for id: String in seen:
		if is_of_scene(id):
			_mark_taken(maps, id.get_slice(":", 0), id.substr(id.find(":") + 1))
	return removed


## Dá identidade aos objetos de um save anterior a ela. Cada um recebe a de um objeto da
## cena inicial ainda não usada. Naqueles saves nenhuma decoração da casa podia ser
## fabricada, então as que sobram são cópias do defeito de duplicação e saem. Devolve
## quantas saíram.
static func adopt(maps: Dictionary, bag: Array, home: WorldMap, catalog: ItemCatalog) -> int:
	var origins := {}
	var kinds := {}
	var taken: Array = _dictionary(_dictionary(maps.get(String(home.map_id))).get("furniture")).get("taken", [])
	for piece: Movable in home.find_children("*", "Movable", true, false):
		if piece.item == null:
			continue
		var path := String(home.get_path_to(piece.object()))
		kinds[String(piece.item.id)] = true
		var list: Array = origins.get_or_add(String(piece.item.id), [])
		# As já recolhidas primeiro: são elas que estão na mochila ou recolocadas.
		if path in taken:
			list.push_front(of_scene(home.map_id, path))
		else:
			list.push_back(of_scene(home.map_id, path))
	var next := func(item: String) -> String:
		if not kinds.has(item):
			return create()
		return origins[item].pop_front() if not origins[item].is_empty() else ""
	var removed := _adopt_slots(bag, next, catalog)
	for state: Dictionary in maps.values():
		var furniture := _dictionary(state.get("furniture"))
		if furniture.get("added") is Array:
			for entry: Variant in furniture.added:
				if entry is Dictionary and not entry.has("id"):
					entry.id = next.call(String(entry.get("item", "")))
			var kept: Array = furniture.added.filter(func(entry: Variant) -> bool: return entry is Dictionary and entry.id != "")
			removed += furniture.added.size() - kept.size()
			furniture.added = kept
	for state: Dictionary in maps.values():
		for slots: Variant in _dictionary(state.get("chests")).values():
			if slots is Array:
				removed += _adopt_slots(slots, next, catalog)
	return removed


## Verdadeiro se há objetos sem identidade, ou seja, se o save é de antes dela.
static func needs_adoption(maps: Dictionary, bag: Array, catalog: ItemCatalog) -> bool:
	var groups := [bag]
	for state: Dictionary in maps.values():
		groups.append_array(_dictionary(state.get("chests")).values())
		for entry: Variant in _dictionary(state.get("furniture")).get("added", []):
			if entry is Dictionary and not entry.has("id"):
				return true
	return groups.any(func(slots: Variant) -> bool:
		return slots is Array and slots.any(func(entry: Variant) -> bool:
			return entry is Dictionary and not entry.has("ids") and catalog.find(StringName(String(entry.get("id", "")))) is DecorationData))


static func _adopt_slots(slots: Array, next: Callable, catalog: ItemCatalog) -> int:
	var removed := 0
	for index in slots.size():
		var entry: Variant = slots[index]
		if entry is not Dictionary or entry.has("ids") or catalog.find(StringName(String(entry.get("id", "")))) is not DecorationData:
			continue
		var ids := []
		for _unit in int(entry.get("quantity", 1)):
			var id: String = next.call(String(entry.id))
			if id.is_empty():
				removed += 1
			else:
				ids.append(id)
		entry.ids = ids
		entry.quantity = ids.size()
		if ids.is_empty():
			slots[index] = null
	return removed


static func _clean_slots(slots: Array, seen: Dictionary) -> int:
	var removed := 0
	for index in slots.size():
		var entry: Variant = slots[index]
		if entry is not Dictionary or entry.get("ids") is not Array:
			continue
		var kept: Array = entry.ids.filter(func(id: Variant) -> bool: return _claim(id, seen))
		removed += entry.ids.size() - kept.size()
		entry.ids = kept
		entry.quantity = kept.size()
		# Um baú guardado leva o próprio conteúdo.
		var inside: Variant = _dictionary(entry.get("data")).get("contents")
		if inside is Array:
			removed += _clean_slots(inside, seen)
		if kept.is_empty():
			slots[index] = null
	return removed


static func _claim(id: Variant, seen: Dictionary) -> bool:
	if id is not String or seen.has(id):
		return false
	seen[id] = true
	return true


static func _mark_taken(maps: Dictionary, map_id: String, path: String) -> void:
	var furniture: Dictionary = maps.get_or_add(map_id, {}).get_or_add("furniture", {})
	var taken: Array = furniture.get_or_add("taken", [])
	if path not in taken:
		taken.append(path)


static func _dictionary(value: Variant) -> Dictionary:
	return value if value is Dictionary else {}
