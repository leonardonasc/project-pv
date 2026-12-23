extends Node
class_name PlayerEnergy
## Integração preparada para o sistema de energia. Desligada por padrão: ainda
## não há como recuperar energia, e os valores aguardam aprovação.

signal changed(current: float, maximum: float)

## Desligado, as ações são gratuitas.
@export var enabled := false
@export_range(1.0, 1000.0, 1.0) var maximum := 100.0

var current := 0.0


func _ready() -> void:
	current = maximum


func can_spend(amount: float) -> bool:
	return not enabled or current >= amount


func spend(amount: float) -> bool:
	if not can_spend(amount):
		return false
	if enabled and amount > 0.0:
		current -= amount
		changed.emit(current, maximum)
	return true
