extends StaticBody2D
class_name DungeonGate
## Portão de grades. Fechado, barra a passagem; aberto, só a viga de cima continua no
## lugar. Os filhos de Panels são as partes, cada uma com a largura de um tile.

## Onde fica, na folha, cada desenho das partes.
const CLOSED_X := 80.0
const OPEN_X := 64.0

var is_open := false

@onready var _shape: CollisionShape2D = $CollisionShape2D
@onready var _sound: AudioStreamPlayer = $Sound


func open(with_sound := true) -> void:
	is_open = true
	_shape.disabled = true
	for panel: Sprite2D in $Panels.get_children():
		panel.region_rect.position.x = OPEN_X
	if with_sound:
		_sound.play()


func close() -> void:
	is_open = false
	_shape.disabled = false
	for panel: Sprite2D in $Panels.get_children():
		panel.region_rect.position.x = CLOSED_X
