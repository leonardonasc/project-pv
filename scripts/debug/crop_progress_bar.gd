extends Node2D
class_name CropProgressBar
## Debug: crescimento da planta pai até a próxima colheita, em dias, e, em azul, há
## quantos dias está sem água. Só desenha o que CropPlant informa; não conta tempo nem
## guarda estado.

const SIZE := Vector2(14, 4)
const BORDER := Color("3b1725")
const EMPTY := Color("73172d")
const GROWING := Color("f9a31b")
const READY := Color("8fde5d")
const DIGITS := preload("res://resources/ui/digits.png")
const DIGIT_SIZE := Vector2(5, 7)
const SLASH_WIDTH := 4.0
const DRY := Color("4d9be6")
const DEAD := Color("c7dcd0")

@onready var _plant: CropPlant = get_parent()


func _ready() -> void:
	z_index = 2
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	position = Vector2(0, -20)
	_plant.refreshed.connect(queue_redraw)


## Fração crescida, de 0 a 1.
func ratio() -> float:
	var days := _plant.progress()
	return float(days.x) / days.y


func _draw() -> void:
	var days := _plant.progress()
	var start := Vector2(-SIZE.x * 0.5, 0)
	draw_rect(Rect2(start, SIZE), BORDER)
	var inner := Rect2(start + Vector2.ONE, SIZE - Vector2.ONE * 2.0)
	draw_rect(inner, EMPTY)
	draw_rect(Rect2(inner.position, Vector2(roundf(inner.size.x * ratio()), inner.size.y)), READY if days.x >= days.y else GROWING)
	var done := str(days.x)
	var total := str(days.y)
	var at := Vector2(-roundf(((done.length() + total.length()) * (DIGIT_SIZE.x - 1) + SLASH_WIDTH) * 0.5), -DIGIT_SIZE.y)
	at = _draw_digits(done, at)
	for step in 3:
		draw_rect(Rect2(at + Vector2(3 - step, 1 + step * 2), Vector2(1, 2)), Color.WHITE)
	_draw_digits(total, at + Vector2(SLASH_WIDTH, 0))
	if not _plant.crop.needs_water:
		return
	# Gota e contagem dos dias sem água, abaixo da barra.
	var dry := str(_plant.dry_days)
	var tint := DEAD if _plant.dead else DRY
	at = Vector2(-roundf((dry.length() * (DIGIT_SIZE.x - 1) + SLASH_WIDTH) * 0.5), SIZE.y)
	draw_rect(Rect2(at + Vector2(1, 1), Vector2(1, 1)), tint)
	draw_rect(Rect2(at + Vector2(0, 2), Vector2(3, 3)), tint)
	_draw_digits(dry, at + Vector2(SLASH_WIDTH, 0), tint)


func _draw_digits(text: String, at: Vector2, tint := Color.WHITE) -> Vector2:
	for digit in text:
		draw_texture_rect_region(DIGITS, Rect2(at, DIGIT_SIZE), Rect2(Vector2(int(digit) * DIGIT_SIZE.x, 0), DIGIT_SIZE), tint)
		at.x += DIGIT_SIZE.x - 1
	return at
