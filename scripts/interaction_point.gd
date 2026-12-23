extends Area2D
class_name InteractionPoint
## Ponto de interação preparado para sistemas futuros (dormir, armazenar...).
## Hoje nada o aciona: falta definir a tecla e o sistema que responde ao sinal.

signal interacted(point: InteractionPoint, player: PlayerController)

## Identificador estável do objeto, como "bed" ou "storage_chest".
@export var interaction_id: StringName


func interact(player: PlayerController) -> void:
	interacted.emit(self, player)
