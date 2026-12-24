extends Node2D
class_name HeldItemView
## O item do slot ativo erguido acima da cabeça, com o personagem de braços para cima.
## Só desenha: o item continua na mochila. Ferramentas, móveis grandes, tapetes e objetos
## de parede não são erguidos.

## Quanto o objeto desce entre as mãos, em pixels.
@export_range(0, 8, 1) var grip := 2

var _shown: Texture2D

@onready var _player: PlayerController = get_parent()
@onready var _inventory: PlayerInventory = $"../Inventory"


func _process(_delta: float) -> void:
	var item := _inventory.selected_item()
	var texture := item.icon if item != null and item.is_held_up() else null
	if texture != _shown:
		_shown = texture
		_player.carrying = texture != null
		visible = texture != null
		queue_redraw()
	if texture != null:
		position = Vector2(0, _player.raised_hands_height() + grip).round()


func is_showing() -> bool:
	return _shown != null


func _draw() -> void:
	if _shown != null:
		draw_texture(_shown, Vector2(-floorf(_shown.get_width() * 0.5), -_shown.get_height()))
