extends Node
class_name PlayerEnergy
## Energia gasta pelas ferramentas e recuperada ao dormir. Valores provisórios.

signal changed(current: float, maximum: float)

## Desligado, as ações são gratuitas.
@export var enabled := true
@export_range(1.0, 1000.0, 1.0) var maximum := 100.0

var current := 0.0


func _ready() -> void:
	current = maximum


func restore() -> void:
	set_current(maximum)


func set_current(value: float) -> void:
	current = clampf(value, 0.0, maximum)
	changed.emit(current, maximum)


func can_spend(amount: float) -> bool:
	return not enabled or current >= amount


func spend(amount: float) -> bool:
	if not can_spend(amount):
		return false
	if enabled and amount > 0.0:
		set_current(current - amount)
	return true
