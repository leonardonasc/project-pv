extends Control
class_name SkyClock
## O céu da hora atual em uma janela de madeira, com um ponteiro entre o sol e a lua. Só
## mostra o que GameClock e Weather informam; não conta tempo.

## Pixels da interface por pixel da arte.
const PIXEL := 3.0
## Moldura na folha `frame`, e o canto dela em relação ao Control.
const FRAME := Rect2(7, 7, 64, 34)
## Onde a pintura do céu e a faixa do sol e da lua ficam, na mesma folha.
const WINDOW := Vector2(15, 15)
const DIAL := Rect2(17, 71, 13, 17)
const DIAL_AT := Vector2(42, 15)
## Centro do botão em que o ponteiro gira.
const KNOB := Vector2(43, 23.5)
## Ponteiro para o sol, no meio e para a lua.
const HANDS := [Rect2(4, 68, 9, 9), Rect2(4, 85, 10, 8), Rect2(4, 100, 9, 9)]
const PICTURE_SIZE := Vector2(18, 17)
## Pinturas de `pictures`: dia, noite e sol baixo; a segunda de cada par é nublada.
const PICTURES := { &"day": [Vector2(7, 7), Vector2(39, 7)], &"night": [Vector2(7, 39), Vector2(39, 39)], &"low_sun": [Vector2(7, 71), Vector2(39, 71)] }
const MINUTES_PER_DAY := 1440.0
## Parte do dia, ou da noite, em que a pintura muda.
const EARLY := 0.2
const LATE := 0.7

@export var pictures: Texture2D
@export var frame: Texture2D

## Mostra as pinturas com nuvens.
var overcast := false:
	set(value):
		overcast = value
		queue_redraw()
var minutes := 0
var _calendar: CalendarSettings


func _ready() -> void:
	custom_minimum_size = FRAME.size * PIXEL
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func show_time(now: int, calendar: CalendarSettings) -> void:
	minutes = now
	_calendar = calendar
	queue_redraw()


func is_sun_up() -> bool:
	return _travel(_calendar.dawn_hour, _calendar.night_hour) >= 0.0


## Posição do astro visível no arco: 0 ao nascer, 1 ao se pôr.
func progress() -> float:
	return _travel(_calendar.dawn_hour, _calendar.night_hour) if is_sun_up() else _travel(_calendar.night_hour, _calendar.dawn_hour + 24)


func _travel(from_hour: int, to_hour: int) -> float:
	var length := (to_hour - from_hour) * 60.0
	var passed := fposmod(minutes - from_hour * 60.0, MINUTES_PER_DAY)
	return passed / length if passed < length else -1.0


func _draw() -> void:
	if _calendar == null:
		return
	_put(pictures, Rect2(PICTURES[picture()][int(overcast)], PICTURE_SIZE), WINDOW)
	_put(frame, DIAL, DIAL_AT)
	_put(frame, FRAME, FRAME.position)
	var hand: Rect2 = HANDS[hand_position()]
	_put(frame, hand, (KNOB - hand.size * 0.5).round())


## Pintura do céu: &"low_sun" ao nascer e ao se pôr do sol, &"day" ou &"night".
func picture() -> StringName:
	if not is_sun_up():
		return &"night"
	return &"day" if progress() >= EARLY and progress() < LATE else &"low_sun"


## Ponteiro: 0 no sol, 1 na passagem entre os dois, 2 na lua.
func hand_position() -> int:
	return 2 if not is_sun_up() else (0 if picture() == &"day" else 1)


# `at` é o lugar na folha da moldura, em pixels da arte.
func _put(sheet: Texture2D, part: Rect2, at: Vector2) -> void:
	draw_texture_rect_region(sheet, Rect2((at - FRAME.position) * PIXEL, part.size * PIXEL), part)
