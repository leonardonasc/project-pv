extends Marker2D
class_name EntryPoint
## Ponto de chegada de um mapa. O nome do nó é o identificador usado pelas
## passagens ("from_house" -> FromHouse).

enum Facing { KEEP = -1, DOWN = 0, LEFT = 1, RIGHT = 2, UP = 3 }

## Móvel ao lado do qual o jogador chega. Se ele mudar de lugar, este ponto vai junto.
@export var beside: Node2D
## Grupo de beside. Guardado o móvel, o ponto passa a acompanhar o próximo do grupo que
## for colocado no mapa; até lá, quem chegaria aqui chega no ponto padrão.
@export var beside_group: StringName
## Direção para onde o personagem olha ao chegar.
@export var facing := Facing.KEEP


func waits_for(object: Node) -> bool:
	return beside == null and not beside_group.is_empty() and object.is_in_group(beside_group)


func is_waiting() -> bool:
	return beside == null and not beside_group.is_empty()
