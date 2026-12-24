extends Sprite2D
class_name CropPlant
## Uma planta no terreno. A passagem dos dias acontece em FarmField.

## O estado da planta mudou.
signal refreshed

const WITHERED := preload("res://resources/crops/withered.gdshader")

var crop: CropData
var growth := 0:
	set(value):
		growth = value
		refresh()
var harvests := 0:
	set(value):
		harvests = value
		refresh()
## Dias seguidos sem água. Regar zera a contagem.
var dry_days := 0:
	set(value):
		dry_days = value
		refresh()
## Morta por falta de água: não cresce, não dá frutos e não volta. Sai com a foice.
var dead := false:
	set(value):
		dead = value
		material = null
		if dead:
			material = ShaderMaterial.new()
			material.shader = WITHERED
		refresh()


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
	if DebugSettings.current().shows_crop_progress():
		add_child(CropProgressBar.new())


func is_mature() -> bool:
	return not dead and crop.is_mature(growth)


## Dias crescidos e necessários até a próxima colheita.
func progress() -> Vector2i:
	return crop.progress(growth, harvests)


func refresh() -> void:
	if crop != null:
		region_rect = crop.region_for(growth, harvests)
		refreshed.emit()
