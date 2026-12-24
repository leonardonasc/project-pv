extends Resource
class_name PlayerVisualProfile

@export var idle_sheet: Texture2D
@export var walk_sheet: Texture2D
@export var frame_size := Vector2i(32, 32)
@export var down_row := 0
@export var up_row := 1
@export var side_row := 2
@export_range(1, 12, 1) var idle_frame_count := 4
@export_range(1, 12, 1) var walk_frame_count := 6
@export_range(1.0, 24.0, 1.0) var idle_fps := 3.0
@export_range(1.0, 24.0, 1.0) var walk_fps := 8.0
@export var sprite_offset := Vector2(0, -10)

@export_group("Com algo nas mãos")
## Mesmos quadros com os braços erguidos. Sem eles, o personagem não muda de pose.
@export var carry_idle_sheet: Texture2D
@export var carry_walk_sheet: Texture2D
## Linha das mãos em cada quadro, em pixels a partir do topo dele.
@export var carry_idle_hands: PackedInt32Array
@export var carry_walk_hands: PackedInt32Array


func can_carry() -> bool:
	return carry_idle_sheet != null and carry_walk_sheet != null
