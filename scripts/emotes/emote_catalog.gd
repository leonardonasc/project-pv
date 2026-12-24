extends Resource
class_name EmoteCatalog
## Emotes de uma folha. Cada um é uma sequência de quadros com o balão já desenhado;
## outro conjunto, de personagens ou criaturas, é só outro recurso.

@export var sheet: Texture2D
@export var frame_size := Vector2i(16, 16)
@export_range(1, 16, 1) var frame_count := 3
## Nome do emote -> coluna e linha do primeiro quadro na folha.
@export var emotes: Dictionary[StringName, Vector2i]


func has(id: StringName) -> bool:
	return emotes.has(id)


func region(id: StringName, frame: int) -> Rect2:
	return Rect2((emotes[id] + Vector2i(frame % frame_count, 0)) * frame_size, frame_size)
