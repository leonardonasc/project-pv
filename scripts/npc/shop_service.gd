extends NpcService
class_name ShopService
## Abre uma loja.

@export var shop: ShopData


func open(player: PlayerController) -> void:
	(player.get_node("Hud") as PlayerHud).open_shop(shop)
