extends Node2D
class_name TargetIndicator
## Cantos em volta do que o mouse aponta: claros se dá para agir, apagados se a
## ação não serve ali, e vermelhos com um X se o alvo está fora de alcance.

@export var valid_color := Color(1.0, 0.96, 0.82, 0.9)
@export var invalid_color := Color(0.16, 0.06, 0.12, 0.3)
@export var unreachable_color := Color(0.8, 0.12, 0.16, 0.95)
## Pisca por um instante quando a ação é recusada.
@export var refusal_color := Color(1.0, 0.55, 0.2, 1.0)
@export_range(1, 8, 1) var corner_length := 3

var _rect := Rect2()
var _color := Color.TRANSPARENT
var _crossed := false
var _refused_until := 0


func _ready() -> void:
	top_level = true
	hide()


func show_aim(aim: TargetAim) -> void:
	visible = aim != null
	if aim == null:
		return
	var color := valid_color if aim.valid else (invalid_color if aim.is_reachable() else unreachable_color)
	if Time.get_ticks_msec() < _refused_until:
		color = refusal_color
	var crossed := not aim.is_reachable()
	if _rect != aim.rect or _color != color or _crossed != crossed:
		_rect = aim.rect
		_color = color
		_crossed = crossed
		queue_redraw()


func is_crossed() -> bool:
	return _crossed


func flash_refusal() -> void:
	_refused_until = Time.get_ticks_msec() + 300


func _draw() -> void:
	var size := _rect.size.round()
	var start := _rect.position.round()
	for corner: Vector2 in [Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN, Vector2.ONE]:
		var inward := Vector2.ONE - corner * 2.0
		var at := start + corner * (size - Vector2.ONE)
		for step in corner_length:
			draw_rect(Rect2(at + Vector2(inward.x * step, 0), Vector2.ONE), _color)
			if step > 0:
				draw_rect(Rect2(at + Vector2(0, inward.y * step), Vector2.ONE), _color)
	if _crossed:
		var center := (start + size * 0.5).floor()
		for step in range(-2, 3):
			draw_rect(Rect2(center + Vector2(step, step), Vector2.ONE), _color)
			if step != 0:
				draw_rect(Rect2(center + Vector2(step, -step), Vector2.ONE), _color)
