extends CanvasLayer
class_name WeatherView
## Chuva, neve e relâmpagos sobre os mapas ao ar livre. As gotas ficam presas ao mundo,
## não à tela, e têm o tamanho dos pixels do cenário.

## Um relâmpago caiu; o trovão vem depois de `delay` segundos.
signal lightning(delay: float)

const RAIN_COLOR := Color(0.72, 0.84, 1.0, 0.55)
const SNOW_COLOR := Color(1.0, 1.0, 1.0, 0.9)
const RAIN_SPEED := Vector2(-60, 340)
const SNOW_SPEED := Vector2(-10, 32)
## Partículas por 10 mil pixels do mundo visíveis.
const RAIN_DENSITY := 14.0
const SNOW_DENSITY := 9.0
const MAX_DROPS := 900
const FLASH := 0.3

@export var weather: Weather
@export_range(1.0, 60.0, 0.5, "suffix:s") var shortest_wait := 7.0
@export_range(1.0, 60.0, 0.5, "suffix:s") var longest_wait := 20.0

var _time := 0.0
var _next_flash := 5.0
var _fraction: PackedVector2Array = []

@onready var _canvas: Control = $Drops
@onready var _flash: ColorRect = $Flash


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for _i in MAX_DROPS:
		_fraction.append(Vector2(rng.randf(), rng.randf()))
	_canvas.draw.connect(_draw_drops)
	_flash.color.a = 0.0


## Chove ou neva à vista do jogador.
func is_outside() -> bool:
	var map := get_tree().current_scene as WorldMap
	return map != null and map.daylight_strength >= 1.0


func _process(delta: float) -> void:
	_time += delta
	visible = weather.kind != Weather.Kind.CLEAR and is_outside()
	_flash.color.a = move_toward(_flash.color.a, 0.0, delta * 1.2)
	if visible:
		_canvas.queue_redraw()
	if weather.kind == Weather.Kind.STORM:
		_next_flash -= delta
		if _next_flash <= 0.0:
			_next_flash = randf_range(shortest_wait, longest_wait)
			_flash.color.a = FLASH
			lightning.emit(randf_range(0.3, 1.6))


func _draw_drops() -> void:
	var to_screen := _canvas.get_viewport().get_canvas_transform()
	var zoom := to_screen.get_scale().x
	var view := _canvas.size / zoom
	var corner := -to_screen.origin / zoom
	var snowing := weather.kind == Weather.Kind.SNOW
	var strength := 1.5 if weather.kind == Weather.Kind.STORM else 1.0
	var amount := mini(int(view.x * view.y / 10000.0 * (SNOW_DENSITY if snowing else RAIN_DENSITY * strength)), MAX_DROPS)
	var speed := SNOW_SPEED if snowing else RAIN_SPEED * strength
	for index in amount:
		var place := _fraction[index]
		var pace := 0.7 + 0.6 * place.x
		var at := place * view + speed * pace * _time - corner
		if snowing:
			at.x += sin(_time * 1.3 + index) * 6.0
		at = at.posmodv(view).floor() * zoom
		if snowing:
			_canvas.draw_rect(Rect2(at, Vector2.ONE * zoom * (2.0 if index % 5 == 0 else 1.0)), SNOW_COLOR)
		else:
			for step in 4:
				_canvas.draw_rect(Rect2(at + Vector2(-floorf(step / 2.0), step * 2.0) * zoom, Vector2(zoom, zoom * 2.0)), RAIN_COLOR)
