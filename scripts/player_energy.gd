extends PlayerVital
class_name PlayerEnergy
## A stamina: só o trabalho com ferramentas a gasta, e dormir a recupera. Correr é livre.
## Valores provisórios.

## Desligado, as ações são gratuitas.
@export var enabled := true


func can_spend(amount: float) -> bool:
	return not enabled or current >= amount


func spend(amount: float) -> bool:
	if not can_spend(amount):
		return false
	if enabled and amount > 0.0:
		set_current(current - amount)
	return true
