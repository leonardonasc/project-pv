extends Node2D
class_name FarmField
## Terra preparada, regada e plantada de um mapa. Um tile só pode ser arado se estiver em
## uma área de Zones, se o terreno tiver o dado "tillable" e se estiver livre.

signal cell_tilled(cell: Vector2i)
signal cell_watered(cell: Vector2i)
signal crop_planted(cell: Vector2i, crop: CropData)
signal crop_harvested(cell: Vector2i, crop: CropData)

const TILLABLE_DATA := "tillable"
const TOOL_LAYER := 1 << 4
const SCENERY_LAYER := 1 << 0
const DRY_ORIGIN := Vector2i(1, 1)
const WET_ORIGIN := Vector2i(6, 1)
const CROPS := preload("res://resources/crops/crop_catalog.tres")

## Onde as plantas são criadas. Precisa ordenar por Y com o jogador.
@export var plants_parent: Node2D

var _plants: Dictionary[Vector2i, CropPlant] = {}

@onready var _tilled: TileMapLayer = $TilledSoil
@onready var _watered: TileMapLayer = $WateredSoil
@onready var _zones: Area2D = $Zones


func is_tilled(cell: Vector2i) -> bool:
	return _tilled.get_cell_source_id(cell) != -1


func is_watered(cell: Vector2i) -> bool:
	return _watered.get_cell_source_id(cell) != -1


func can_till(cell: Vector2i) -> bool:
	return not is_tilled(cell) and plant_at(cell) == null and _is_tillable_ground(cell) and _is_zone_and_free(cell)


func can_water(cell: Vector2i) -> bool:
	return is_tilled(cell) and not is_watered(cell)


func till(cell: Vector2i) -> void:
	_paint(_tilled, [cell], DRY_ORIGIN)
	cell_tilled.emit(cell)


func water(cell: Vector2i) -> void:
	_paint(_watered, [cell], WET_ORIGIN)
	cell_watered.emit(cell)


func plant_at(cell: Vector2i) -> CropPlant:
	return _plants.get(cell)


func can_plant(cell: Vector2i, crop: CropData) -> bool:
	return plant_at(cell) == null and (is_tilled(cell) if crop.needs_tilled_soil else can_till(cell))


func plant(cell: Vector2i, crop: CropData) -> void:
	_add_plant(cell, crop, 0, 0)
	crop_planted.emit(cell, crop)


## Colhe a planta madura e guarda o produto. Falso se não estiver madura ou se
## não houver espaço.
func harvest(cell: Vector2i, bag: Inventory) -> bool:
	var found := plant_at(cell)
	if found == null or not found.is_mature() or not bag.can_add(found.crop.product, found.crop.product_quantity):
		return false
	var crop := found.crop
	bag.add(crop.product, crop.product_quantity)
	if crop.regrow_days > 0:
		found.harvests += 1
		found.growth = crop.growth_after_harvest()
		found.refresh()
	else:
		_plants.erase(cell)
		found.queue_free()
	crop_harvested.emit(cell, crop)
	return true


## Aplica a passagem de um dia a um estado de save_state(): plantas crescem e a
## terra seca. É o único lugar em que plantas crescem.
static func pass_day(state: Dictionary, season: StringName) -> void:
	var watered: Array = state.get("watered", [])
	for entry: Dictionary in state.get("crops", []):
		var crop := CROPS.find(StringName(entry.id))
		if crop != null:
			entry.growth = crop.growth_after_day(int(entry.growth), entry.cell in watered, season)
	state["watered"] = []


## Tipos simples, compatíveis com JSON: células são pares [x, y].
func save_state() -> Dictionary:
	var crops := []
	for cell in _plants:
		var found := _plants[cell]
		crops.append({"cell": _pair(cell), "id": String(found.crop.id), "growth": found.growth, "harvests": found.harvests})
	return {"tilled": _tilled.get_used_cells().map(_pair), "watered": _watered.get_used_cells().map(_pair), "crops": crops}


func load_state(state: Dictionary) -> void:
	_tilled.clear()
	_watered.clear()
	for cell in _plants:
		_plants[cell].queue_free()
	_plants.clear()
	_paint(_tilled, state.get("tilled", []).map(_cell), DRY_ORIGIN)
	_paint(_watered, state.get("watered", []).map(_cell), WET_ORIGIN)
	for entry: Dictionary in state.get("crops", []):
		var crop := CROPS.find(StringName(entry.id))
		if crop == null:
			push_warning("Cultura desconhecida ignorada: %s" % entry.id)
		elif plant_at(_cell(entry.cell)) == null:
			_add_plant(_cell(entry.cell), crop, int(entry.growth), int(entry.harvests))


func _add_plant(cell: Vector2i, crop: CropData, growth: int, harvests: int) -> void:
	var added := CropPlant.new()
	added.setup(crop, cell, growth, harvests)
	_plants[cell] = added
	plants_parent.add_child(added)


func _pair(cell: Vector2i) -> Array:
	return [cell.x, cell.y]


func _cell(pair: Array) -> Vector2i:
	return Vector2i(int(pair[0]), int(pair[1]))


func _is_tillable_ground(cell: Vector2i) -> bool:
	var tile := (get_parent() as WorldMap).ground_tile_at(_center(cell))
	return tile != null and tile.get_custom_data(TILLABLE_DATA) == true


func _is_zone_and_free(cell: Vector2i) -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2.ONE * (WorldMap.TILE - 4)
	query.shape = shape
	query.transform = Transform2D(0.0, _center(cell))
	query.collision_mask = SCENERY_LAYER | TOOL_LAYER
	query.collide_with_areas = true
	var in_zone := false
	for hit in get_world_2d().direct_space_state.intersect_shape(query):
		if hit.collider != _zones:
			return false
		in_zone = true
	return in_zone


func _center(cell: Vector2i) -> Vector2:
	return _tilled.to_global(_tilled.map_to_local(cell))


# Escolhe a borda pelos vizinhos: a folha tem uma coluna e uma linha para cada
# combinação (sozinho, início, meio, fim).
func _paint(layer: TileMapLayer, cells: Array, origin: Vector2i) -> void:
	for cell: Vector2i in cells:
		layer.set_cell(cell, 0, origin)
	for cell: Vector2i in cells:
		for step: Vector2i in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var near := cell + step
			if layer.get_cell_source_id(near) != -1:
				layer.set_cell(near, 0, origin + Vector2i(_edge(layer, near, Vector2i.RIGHT), _edge(layer, near, Vector2i.DOWN)))


func _edge(layer: TileMapLayer, cell: Vector2i, axis: Vector2i) -> int:
	var before := layer.get_cell_source_id(cell - axis) != -1
	var after := layer.get_cell_source_id(cell + axis) != -1
	if before:
		return 2 if after else 3
	return 1 if after else 0
