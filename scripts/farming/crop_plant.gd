extends Sprite2D
class_name CropPlant
## Uma planta no terreno. A passagem dos dias acontece em FarmField.

var crop: CropData
var growth := 0
var harvests := 0


func setup(planted: CropData, cell: Vector2i, days := 0, harvest_count := 0) -> void:
	crop = planted
	growth = clampi(days, 0, crop.days_to_mature)
	harvests = maxi(harvest_count, 0)
	texture = crop.sheet
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	region_enabled = true
	centered = false
	# A origem fica perto da base do tile, para a ordenação com o jogador.
	position = Vector2(cell * WorldMap.TILE) + Vector2(8, 14)
	offset = Vector2(-crop.frame_size.x * 0.5, 2 - crop.frame_size.y)
	refresh()


func is_mature() -> bool:
	return crop.is_mature(growth)


func refresh() -> void:
	region_rect = crop.region_for(growth, harvests)
