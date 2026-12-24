extends Resource
class_name NpcService
## Algo que um personagem oferece no fim da conversa. Cada tipo de serviço estende esta
## classe.

## Texto do botão na conversa.
@export var label := ""


func open(_player: PlayerController) -> void:
	pass
