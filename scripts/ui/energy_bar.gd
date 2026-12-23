extends Control
class_name EnergyBar
## Barra de energia em pixel art.

const PIXEL := 3.0
const BORDER := Color("3b1725")
const EMPTY := Color("73172d")
const FULL := Color("8fde5d")
const LOW := Color("f9a31b")
const REFUSED := Color("fa6a0a")
const LOW_RATIO := 0.25

var ratio := 1.0
var _flashing := false


func show_energy(current: float, maximum: float) -> void:
	ratio = clampf(current / maxf(maximum, 1.0), 0.0, 1.0)
	tooltip_text = "Energia: %d de %d" % [ceili(current), ceili(maximum)]
	queue_redraw()


func flash() -> void:
	if _flashing:
		return
	_flashing = true
	for _i in 3:
		modulate = REFUSED
		await get_tree().create_timer(0.08).timeout
		modulate = Color.WHITE
		await get_tree().create_timer(0.08).timeout
	_flashing = false


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), BORDER)
	var inner := Rect2(Vector2.ONE * PIXEL, size - Vector2.ONE * PIXEL * 2.0)
	draw_rect(inner, EMPTY)
	var width := snappedf(inner.size.x * ratio, PIXEL)
	if ratio > 0.0:
		width = maxf(width, PIXEL)
	var color := LOW if ratio <= LOW_RATIO else FULL
	draw_rect(Rect2(inner.position, Vector2(width, inner.size.y)), color)
	draw_rect(Rect2(inner.position, Vector2(width, PIXEL)), color.lightened(0.35))
