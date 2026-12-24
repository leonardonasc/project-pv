extends StaticBody2D
class_name Npc
## Personagem com quem se conversa. A cena só cuida de corpo e animação; quem ele é vem
## de NpcData.

@export var data: NpcData
@export var facing := EntryPoint.Facing.DOWN
## Profundidade do balcão à frente, em pixels: dá para conversar por cima dele.
@export_range(0, 48, 1) var counter_depth := 0

var _time := 0.0

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _point: InteractionPoint = $InteractionPoint


func _ready() -> void:
	_sprite.texture = data.idle_sheet
	_sprite.hframes = data.frame_count
	_sprite.vframes = 3
	if counter_depth > 0:
		_extend_over_counter()
	_point.prompt = "Falar com " + data.display_name
	_point.interacted.connect(_on_interacted)
	face(facing)


func _process(delta: float) -> void:
	_time += delta * data.fps
	_sprite.frame_coords.x = int(_time) % data.frame_count


func face(direction: int) -> void:
	_sprite.frame_coords.y = {EntryPoint.Facing.UP: 1, EntryPoint.Facing.LEFT: 2, EntryPoint.Facing.RIGHT: 2}.get(direction, 0)
	_sprite.flip_h = direction == EntryPoint.Facing.LEFT


func _extend_over_counter() -> void:
	var talk := _point.get_node("CollisionShape2D") as CollisionShape2D
	var shape := talk.shape.duplicate() as RectangleShape2D
	shape.size.y += counter_depth
	talk.shape = shape
	talk.position.y += counter_depth * 0.5


func _on_interacted(_from: InteractionPoint, player: PlayerController) -> void:
	var offset := player.global_position - global_position
	if absf(offset.x) > absf(offset.y):
		face(EntryPoint.Facing.LEFT if offset.x < 0.0 else EntryPoint.Facing.RIGHT)
	else:
		face(EntryPoint.Facing.UP if offset.y < 0.0 else EntryPoint.Facing.DOWN)
	(player.get_node("Hud") as PlayerHud).talk(data, face.bind(facing))
