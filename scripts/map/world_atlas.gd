extends Resource
class_name WorldAtlas
## O mapa do mundo: as regiões, onde ficam umas em relação às outras e os lugares.

const ROOM := Vector2(860, 490)

@export var regions: Array[MapRegion]
@export var places: Array[MapPlace]


func region(map_id: StringName) -> MapRegion:
	for candidate in regions:
		if candidate.map_id == map_id:
			return candidate
	return null


## Uma cópia sem alguns mapas e sem os lugares deles.
func without(closed: Array[StringName]) -> WorldAtlas:
	var copy := WorldAtlas.new()
	copy.regions = regions.filter(func(each: MapRegion) -> bool: return each.map_id not in closed)
	copy.places = places.filter(func(each: MapPlace) -> bool: return each.region not in closed)
	return copy


## Tamanho do desenho: quantos pixels da interface por tile, para caber na janela.
func tile_pixels() -> int:
	var room := ROOM / Vector2(bounds().size)
	return maxi(floori(minf(room.x, room.y)), 1)


func bounds() -> Rect2i:
	var all := regions[0].area
	for each in regions:
		all = all.merge(each.area)
	return all


## Onde o jogador está no mapa do mundo, em tiles, ou null em um mapa que não consta.
func locate(map_id: StringName, position: Vector2) -> Variant:
	var outside := region(map_id)
	if outside != null:
		return Vector2(outside.area.position) + position / WorldMap.TILE
	for place in places:
		if place.interior_id == map_id and region(place.region) != null:
			return Vector2(region(place.region).area.position) + place.tile
	return null
