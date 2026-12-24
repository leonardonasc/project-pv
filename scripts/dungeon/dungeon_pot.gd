extends LootBarrel
class_name DungeonPot
## Pote que solta recursos ao quebrar, como um barril de loot, mas fixo: não vai para a
## mochila e volta depois de alguns dias, como as pedras.
##
## O conteúdo depende do lugar e do dia, então recarregar o jogo não o muda.


func _ready() -> void:
	var session := get_node("/root/GameSession")
	loot_seed = maxi(absi(hash([String(get_path()).get_file(), position, session.clock.day])), 1)
	super._ready()
