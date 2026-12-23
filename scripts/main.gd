extends Node
## Ponto de partida do jogo: entrega a tela à partida salva ou a uma nova.


func _ready() -> void:
	get_node("/root/GameSession").begin.call_deferred()
