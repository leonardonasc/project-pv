extends Node2D
class_name EmoteBubble
## Balão de emote acima de um personagem ou criatura. A origem é a ponta do balão:
## coloque o nó no topo da cabeça e chame play().

const FRAME_TIME := 0.16

@export var catalog: EmoteCatalog

## Emote na tela, ou vazio.
var current: StringName

var _elapsed := 0.0
var _duration := 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false)


## Mostra um emote por um tempo. O mesmo emote em seguida só prolonga o atual.
func play(id: StringName, seconds := 1.4) -> void:
	if not catalog.has(id):
		push_warning("Emote desconhecido: %s" % id)
		return
	if current != id:
		_elapsed = 0.0
	current = id
	_duration = _elapsed + seconds
	set_process(true)
	queue_redraw()


func stop() -> void:
	current = &""
	set_process(false)
	queue_redraw()


func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= _duration:
		stop()
	queue_redraw()


func _draw() -> void:
	if current.is_empty():
		return
	var size := Vector2(catalog.frame_size)
	draw_texture_rect_region(catalog.sheet, Rect2(Vector2(-size.x * 0.5, -size.y), size), catalog.region(current, int(_elapsed / FRAME_TIME)))
