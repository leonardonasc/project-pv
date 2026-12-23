extends Resource
class_name CropData
## Definição de uma cultura. Uma cultura nova é só outro recurso no CropCatalog.
## Com needs_tilled_soil e needs_water desligados e frame_size maior, o mesmo
## recurso descreve uma árvore frutífera.

## Único e definitivo: é o que os saves guardam.
@export var id: StringName
@export var display_name: String
## Dias de crescimento até a primeira colheita.
@export_range(1, 112, 1) var days_to_mature := 4
## Dias até colher de novo. 0 = colheita única, a planta sai do terreno.
@export_range(0, 112, 1) var regrow_days := 0
@export var product: ItemData
@export_range(1, 99, 1) var product_quantity := 1

@export_group("Condições")
@export var needs_tilled_soil := true
## Sem água no dia, a planta não cresce, mas também não morre.
@export var needs_water := true
## Estações em que pode ser plantada e cresce. Vazio = todas.
@export var seasons: Array[StringName]

@export_group("Aparência")
@export var sheet: Texture2D
## Canto do primeiro estágio na folha; os demais seguem para a direita.
@export var first_frame := Vector2i.ZERO
@export var frame_size := Vector2i(16, 32)
## Da semente à planta madura.
@export_range(2, 16, 1) var frames := 6


func grows_in(season: StringName) -> bool:
	return seasons.is_empty() or season in seasons


func is_mature(growth: int) -> bool:
	return growth >= days_to_mature


## Crescimento após a passagem de um dia.
func growth_after_day(growth: int, watered: bool, season: StringName) -> int:
	if (needs_water and not watered) or not grows_in(season):
		return growth
	return mini(growth + 1, days_to_mature)


func growth_after_harvest() -> int:
	return maxi(days_to_mature - regrow_days, 0)


## O último estágio só aparece quando já dá para colher.
func frame_for(growth: int, harvests: int) -> int:
	if is_mature(growth):
		return frames - 1
	if harvests > 0:
		return frames - 2
	return mini(ceili(float(growth * (frames - 1)) / days_to_mature), frames - 2)


func region_for(growth: int, harvests: int) -> Rect2:
	return Rect2(first_frame + Vector2i(frame_size.x * frame_for(growth, harvests), 0), frame_size)
