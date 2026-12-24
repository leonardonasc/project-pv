extends Resource
class_name MapRegion
## Um mapa ao ar livre desenhado no mapa do mundo.

@export var map_id: StringName
@export var title: String
## Desenho do mapa, feito por scripts/dev/render_map_pictures.gd.
@export var picture: Texture2D
## Canto e tamanho no mapa do mundo, em tiles.
@export var area := Rect2i()
