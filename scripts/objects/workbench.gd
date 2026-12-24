extends StaticBody2D
## Bancada de trabalho. A fabricação ainda não existe: por enquanto, ela só avisa.

const UNAVAILABLE := "A fabricação ainda não está disponível"


func _ready() -> void:
	($InteractionPoint as InteractionPoint).interacted.connect(_on_interacted)


func _on_interacted(_point: InteractionPoint, player: PlayerController) -> void:
	(player.get_node("Hud") as PlayerHud).feed.notify(UNAVAILABLE)
