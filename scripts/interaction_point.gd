extends Area2D
class_name InteractionPoint
## Área de um objeto que o jogador usa com o botão de interação, apontando com o
## mouse e estando perto. O objeto responde ao sinal.

signal interacted(point: InteractionPoint, player: PlayerController)

const GROUP := &"interaction_point"

## Identificador estável do objeto, como "bed" ou "storage_chest".
@export var interaction_id: StringName
## O que a interface mostra ao lado do botão.
@export var prompt := "Usar"
## Desligado, o objeto não responde.
@export var enabled := true
## Impede que um móvel seja colocado de um jeito que o deixe sem acesso.
@export var keep_reachable := true


func _ready() -> void:
	add_to_group(GROUP)


## De onde se mede o alcance: a forma filha, do tamanho do objeto no chão. É
## separada da colisão que impede o jogador de passar.
func base() -> Rect2:
	return Selection.shape_rect(self)


func is_pointed_at(point: Vector2) -> bool:
	return enabled and Selection.is_over(get_parent(), point)


func interact(player: PlayerController) -> void:
	interacted.emit(self, player)
