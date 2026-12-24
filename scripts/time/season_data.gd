extends Resource
class_name SeasonData
## Uma estação do calendário. As regras de cada cultura citam o id.

@export var id: StringName
@export var display_name: String
@export_group("Clima")
## Chance de cada tempo aparecer em algum momento do dia. A soma não passa de 1.
@export_range(0.0, 1.0, 0.05) var rain_chance := 0.0
@export_range(0.0, 1.0, 0.05) var storm_chance := 0.0
@export_range(0.0, 1.0, 0.05) var snow_chance := 0.0
@export_group("Aparência")
## Cores do gramado e da folhagem, do tom escuro ao claro. Sem elas, valem as da arte.
@export var grass: Gradient
@export var foliage: Gradient
## Pinta também as folhas cor-de-rosa.
@export var recolors_blossoms := false
## Enfeites espalhados pelo gramado, sem colisão.
@export var ground_details: Array[Texture2D]
## Um enfeite a cada tantos tiles de grama.
@export_range(5, 500, 1) var tiles_per_detail := 45
