extends Node2D
class_name FarmField
## Terra preparada e regada de um mapa. Um tile só pode ser arado se estiver em
## uma área de Zones, se o terreno tiver o dado "tillable" e se estiver livre.

signal cell_tilled(cell: Vector2i)
signal cell_watered(cell: Vector2i)

const TILLABLE_DATA := "tillable"
const TOOL_LAYER := 1 << 4
const SCENERY_LAYER := 1 << 0
const DRY_ORIGIN := Vector2i(1, 1)
const WET_ORIGIN := Vector2i(6, 1)

@onready var _tilled: TileMapLayer = $TilledSoil
@onready var _watered: TileMapLayer = $WateredSoil
@onready var _zones: Area2D = $Zones


func is_tilled(cell: Vector2i) -> bool:
	return _tilled.get_cell_source_id(cell) != -1


func is_watered(cell: Vector2i) -> bool:
	return _watered.get_cell_source_id(cell) != -1


func can_till(cell: Vector2i) -> bool:
	return not is_tilled(cell) and _is_tillable_ground(cell) and _is_zone_and_free(cell)


func can_water(cell: Vector2i) -> bool:
	return is_tilled(cell) and not is_watered(cell)


func till(cell: Vector2i) -> void:
	_paint(_tilled, [cell], DRY_ORIGIN)
	cell_tilled.emit(cell)


func water(cell: Vector2i) -> void:
	_paint(_watered, [cell], WET_ORIGIN)
	cell_watered.emit(cell)


func save_state() -> Dictionary:
	return {"tilled": _tilled.get_used_cells(), "watered": _watered.get_used_cells()}


func load_state(state: Dictionary) -> void:
	_tilled.clear()
	_watered.clear()
	_paint(_tilled, state.get("tilled", []), DRY_ORIGIN)
	_paint(_watered, state.get("watered", []), WET_ORIGIN)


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
