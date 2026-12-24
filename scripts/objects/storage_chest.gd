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
	var piece := get_node_or_null("Movable") as Movable
	if piece != null and piece.is_collectible():
		contents.refused_items = [piece.item.id]
	for item: ItemData in starting_items:
		contents.add(item, starting_items[item])
	($InteractionPoint as InteractionPoint).interacted.connect(_on_interacted)


## Onde o mapa guarda o conteúdo. Um baú que não veio com a cena usa a própria identidade.
func storage_key() -> String:
	var piece := get_node_or_null("Movable") as Movable
	return String(storage_id) if piece == null or ObjectIds.is_of_scene(piece.uid) or piece.uid.is_empty() else piece.uid


## O que vai junto para a mochila.
func pack_state() -> Dictionary:
	return {"contents": contents.to_data()}


func load_state(state: Dictionary) -> void:
	if state.get("contents") is Array:
		restore(state.contents)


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
