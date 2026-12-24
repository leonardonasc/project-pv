extends RefCounted
class_name PlacementArea
## Onde o mapa aceita objetos, sem considerar os que já estão lá: o piso entre as
## paredes ou a face da parede. Responde também qual é o lugar mais próximo de um
## ponto, e é isso que mantém um móvel encostado quando o mouse passa da parede.

# Folga para comparar bordas que se tocam.
const TOUCH := 0.01

var bounds := Rect2()

var _solid: Array[Rect2] = []


static func for_kind(map: WorldMap, kind: Movable.Kind) -> PlacementArea:
	return wall_of(map) if kind == Movable.Kind.WALL else floor_of(map)


static func wall_of(map: WorldMap) -> PlacementArea:
	var area := PlacementArea.new()
	area.bounds = map.wall_area
	return area


static func floor_of(map: WorldMap) -> PlacementArea:
	var area := PlacementArea.new()
	var gaps: Array[Rect2] = []
	for y in map.map_size_tiles.y:
		for x in map.map_size_tiles.x:
			var tile := Rect2(Vector2(x, y) * WorldMap.TILE, Vector2.ONE * WorldMap.TILE)
			if map.ground_tile_at(tile.get_center()) == null:
				gaps.append(tile)
			else:
				area.bounds = area.bounds.merge(tile) if area.bounds.has_area() else tile
	for solid in gaps + tile_bodies(map) + boundaries(map):
		if solid.intersects(area.bounds):
			area._solid.append(solid)
	return area


## Verdadeiro se a área inteira está livre de paredes. Encostar é permitido.
func fits(area: Rect2) -> bool:
	area = area.grow(-TOUCH)
	if not bounds.encloses(area):
		return false
	for solid in _solid:
		if solid.intersects(area):
			return false
	return true


## Todas as posições de um objeto com esta ocupação: as alinhadas ao grid, contado a
## partir do canto da área, e as encostadas em uma parede.
func places(footprint: Rect2, grid: float) -> PackedVector2Array:
	var found := PackedVector2Array()
	var across := _steps(footprint.size, grid, Vector2.AXIS_X)
	var down := _steps(footprint.size, grid, Vector2.AXIS_Y)
	for y: float in down:
		for x: float in across:
			var area := Rect2(Vector2(x, y), footprint.size)
			if not fits(area):
				continue
			# Fora do grid, só vale se estiver mesmo encostado.
			if across[x] != 0 and fits(Rect2(area.position + Vector2(across[x], 0), area.size)):
				continue
			if down[y] != 0 and fits(Rect2(area.position + Vector2(0, down[y]), area.size)):
				continue
			found.append(area.position - footprint.position)
	return found


static func nearest(point: Vector2, options: PackedVector2Array) -> Vector2:
	var best := Vector2.INF
	for option in options:
		if not best.is_finite() or option.distance_squared_to(point) < best.distance_squared_to(point):
			best = option
	return best


# Bordas possíveis em um eixo -> lado da parede em que encostam (0 = no grid).
func _steps(size: Vector2, grid: float, axis: int) -> Dictionary[float, int]:
	var found: Dictionary[float, int] = {}
	var at := bounds.position[axis]
	while at + size[axis] <= bounds.end[axis] + TOUCH:
		found[at] = 0
		at += grid
	var edges: Array[Rect2] = _solid.duplicate()
	edges.append(Rect2(bounds.end, Vector2.ZERO))
	for solid in edges:
		found.get_or_add(solid.position[axis] - size[axis], 1)
		found.get_or_add(solid.end[axis], -1)
	return found


static func tile_bodies(map: WorldMap) -> Array[Rect2]:
	var found: Array[Rect2] = []
	for layer: TileMapLayer in map.find_children("*", "TileMapLayer", true, false):
		if layer.tile_set == null or layer.tile_set.get_physics_layers_count() == 0:
			continue
		for cell in layer.get_used_cells():
			var tile := layer.get_cell_tile_data(cell)
			for index in tile.get_collision_polygons_count(0) if tile != null else 0:
				var points := tile.get_collision_polygon_points(0, index)
				var area := Rect2(points[0], Vector2.ZERO)
				for point in points:
					area = area.expand(point)
				area.position += layer.map_to_local(cell)
				found.append(area)
	return found


static func boundaries(map: WorldMap) -> Array[Rect2]:
	var found: Array[Rect2] = []
	for body in map.get_tree().get_nodes_in_group(&"map_bounds"):
		if map.is_ancestor_of(body):
			for shape: CollisionShape2D in body.find_children("*", "CollisionShape2D", false, false):
				found.append(shape.global_transform * shape.shape.get_rect())
	return found
