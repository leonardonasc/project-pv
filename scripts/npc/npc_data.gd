extends Resource
class_name NpcData
## Quem é um personagem do vilarejo: nome, aparência, falas e serviços.

## Único e definitivo.
@export var id: StringName
@export var display_name: String
## Folha com uma linha por direção: baixo, cima e lado (virado para a direita).
@export var idle_sheet: Texture2D
@export var frame_size := Vector2i(32, 32)
@export_range(1, 12, 1) var frame_count := 4
@export_range(1.0, 24.0, 0.5) var fps := 3.0
## Uma página de conversa por linha.
@export_multiline var lines: Array[String]
@export var services: Array[NpcService]
