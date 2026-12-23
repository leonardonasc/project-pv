extends Marker2D
class_name EntryPoint
## Ponto de chegada de um mapa. O nome do nó é o identificador usado pelas
## passagens ("from_house" -> FromHouse).

enum Facing { KEEP = -1, DOWN = 0, LEFT = 1, RIGHT = 2, UP = 3 }

## Direção para onde o personagem olha ao chegar.
@export var facing := Facing.KEEP
