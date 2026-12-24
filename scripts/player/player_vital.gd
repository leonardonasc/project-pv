extends Node
class_name PlayerVital
## Uma reserva do personagem que vai de 0 ao máximo, como a vida.

signal changed(current: float, maximum: float)

@export_range(1.0, 1000.0, 1.0) var maximum := 100.0

var current := 0.0


func _ready() -> void:
	current = maximum


func restore() -> void:
	set_current(maximum)


func set_current(value: float) -> void:
	value = clampf(value, 0.0, maximum)
	if value != current:
		current = value
		changed.emit(current, maximum)
