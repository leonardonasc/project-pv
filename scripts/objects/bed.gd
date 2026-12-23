extends StaticBody2D
class_name Bed
## Cama: pede confirmação e encerra o dia.


func _ready() -> void:
	($InteractionPoint as InteractionPoint).interacted.connect(_on_interacted)


func _on_interacted(_point: InteractionPoint, player: PlayerController) -> void:
	var session := get_node("/root/GameSession")
	(player.get_node("Hud") as PlayerHud).dialog.ask("Dormir até amanhã?", "Dormir", "Ficar acordado", session.end_day.bind(player))
