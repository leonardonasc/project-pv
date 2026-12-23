extends StaticBody2D
class_name StorageChest
## Baú de armazenamento. O conteúdo é guardado com o estado do mapa.

## Único em cada mapa e definitivo: é o que os saves guardam.
@export var storage_id: StringName = &"chest"
@export_range(1, 96, 1) var capacity := 24
## Conteúdo na primeira vez que o mapa é aberto.
@export var starting_items: Dictionary[ItemData, int]
@export var closed_region := Rect2(8, 3, 15, 13)
@export var open_region := Rect2(8, 18, 15, 14)

var contents: Inventory

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	contents = Inventory.new(capacity)
	for item: ItemData in starting_items:
		contents.add(item, starting_items[item])
	($InteractionPoint as InteractionPoint).interacted.connect(_on_interacted)


func restore(data: Array) -> void:
	contents.load_data(data, get_node("/root/GameSession").item_catalog)


func _on_interacted(_point: InteractionPoint, player: PlayerController) -> void:
	_show_open(true)
	(player.get_node("Hud") as PlayerHud).open_storage(contents, _show_open.bind(false))


func _show_open(open: bool) -> void:
	_sound.play()
	_sprite.region_rect = open_region if open else closed_region
	# A base do baú não sai do lugar.
	_sprite.offset.y = -_sprite.region_rect.size.y
