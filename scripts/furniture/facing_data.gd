extends Resource
class_name FacingData
## Uma orientação de um móvel: o desenho e as áreas dela, em relação à origem do objeto.
## Só existe para direções que têm desenho próprio; pixel art não é girada.

@export var region := Rect2()
@export var offset := Vector2.ZERO
@export var body := Rect2()
## Chão ocupado. Vazio, vale a colisão.
@export var footprint := Rect2()
@export_range(0.0, 64.0, 1.0) var surface_width := 0.0
@export_range(0.0, 64.0, 1.0) var surface_height := 12.0
