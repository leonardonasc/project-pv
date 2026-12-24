@tool
extends Node2D
class_name TallGrass
## Faixa de mato alto pela qual se anda. Só avisa quem entra e quem sai: é o lugar
## reservado para encontros futuros, que ainda não existem.

signal player_entered(zone: TallGrass)
signal player_left(zone: TallGrass)

const TILE := 16
const PLAYER_LAYER := 1 << 1

## Identificador estável da zona no mapa.
@export var zone_id: StringName
@export var size_tiles := Vector2i(6, 4):
	set(value):
		size_tiles = value.max(Vector2i.ONE)
		_plant()
## Desenhos sorteados para as touceiras.
@export var tufts: Array[Texture2D]:
	set(value):
		tufts = value
		_plant()
## Muda a posição das touceiras sem mudar a zona.
@export var pattern_seed := 1:
	set(value):
		pattern_seed = value
		_plant()

var _area: Area2D


func _ready() -> void:
	y_sort_enabled = true
	_plant()
	if Engine.is_editor_hint():
		return
	var shape := RectangleShape2D.new()
	shape.size = size_tiles * TILE
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = shape.size * 0.5
	_area = Area2D.new()
	_area.collision_layer = 0
	_area.collision_mask = PLAYER_LAYER
	_area.add_child(collision)
	add_child(_area)
	_area.body_entered.connect(func(body: Node2D) -> void: if body is PlayerController: player_entered.emit(self))
	_area.body_exited.connect(func(body: Node2D) -> void: if body is PlayerController: player_left.emit(self))


func area() -> Rect2:
	return Rect2(global_position, size_tiles * TILE)


# As touceiras são recriadas a partir dos dados; nada delas é gravado na cena.
func _plant() -> void:
	if not is_node_ready() and not is_inside_tree():
		return
	for old in get_children():
		if old is Sprite2D:
			remove_child(old)
			old.queue_free()
	if tufts.is_empty():
		return
	var random := RandomNumberGenerator.new()
	random.seed = pattern_seed
	for y in size_tiles.y:
		for x in size_tiles.x:
			var tuft := Sprite2D.new()
			tuft.texture = tufts[random.randi_range(0, tufts.size() - 1)]
			tuft.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			tuft.centered = false
			tuft.offset = Vector2(-tuft.texture.get_width() * 0.5, -tuft.texture.get_height())
			tuft.position = Vector2(x * TILE + 8 + random.randi_range(-3, 3), y * TILE + 16 - random.randi_range(0, 7))
			tuft.flip_h = random.randi() % 2 == 0
			add_child(tuft)
