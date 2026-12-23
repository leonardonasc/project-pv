extends Area2D
class_name InteractionPoint
## Área em que o jogador pode usar um objeto com a tecla de interação. O objeto
## responde ao sinal.

signal interacted(point: InteractionPoint, player: PlayerController)

## Identificador estável do objeto, como "bed" ou "storage_chest".
@export var interaction_id: StringName
## O que a interface mostra ao lado da tecla.
@export var prompt := "Usar"


func interact(player: PlayerController) -> void:
	interacted.emit(self, player)
