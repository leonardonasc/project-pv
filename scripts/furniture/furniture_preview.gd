extends Node2D
class_name FurniturePreview
## Desenha a prévia de um objeto no lugar em que ele ficaria: verde se serve, vermelho
## se não.

## Ações disponíveis agora: ação do Input Map -> texto.
signal hints_changed(hints: Dictionary)
signal refused(reason: String)

const FREE := Color(0.56, 0.87, 0.36, 0.45)
const TAKEN := Color(0.86, 0.16, 0.2, 0.5)
const GHOST_FREE := Color(1.0, 1.0, 1.0, 0.6)
const GHOST_TAKEN := Color(1.0, 0.5, 0.5, 0.6)
const ROTATE := &"rotate_object"
const NO_FACINGS := "Este objeto só tem um lado desenhado"
# Quadros de física até as colisões refletirem uma mudança no mapa.
const SETTLE_FRAMES := 2

## Lugar mostrado pela prévia, ou null quando não há uma.
var spot: FurnitureSpot

var _layout: FurnitureLayout
var _hints := {}

@onready var _player: PlayerController = get_parent()
@onready var _targeting: PlayerTargeting = $"../Targeting"
@onready var _inventory: PlayerInventory = $"../Inventory"


func _ready() -> void:
	top_level = true
	z_index = 3


## Altura do mapa até onde o jogador pode querer clicar. O vão da porta não conta.
func lowest_floor() -> float:
	if _layout == null or _layout.area == null or _layout.piece.kind == Movable.Kind.WALL:
		return -INF
	return _layout.area.bounds.end.y - WorldMap.TILE


# Passa para a próxima orientação e mede de novo onde o objeto cabe.
func _rotate(piece: Movable) -> void:
	if piece.facing_count() < 2:
		refused.emit(NO_FACINGS)
		return
	piece.set_facing(piece.facing + 1)
	if _layout != null:
		_layout.refit()
	queue_redraw()


func _map() -> WorldMap:
	return _player.get_parent() as WorldMap


func _show_spot(next: FurnitureSpot) -> void:
	if spot == null or next == null or next.place != spot.place or next.support != spot.support or next.valid != spot.valid:
		queue_redraw()
	spot = next


func _set_hints(next: Dictionary) -> void:
	if next != _hints:
		_hints = next
		hints_changed.emit(next)


func _draw() -> void:
	if spot == null or _layout == null:
		return
	var piece := _layout.piece
	var area := piece.footprint_at(spot.place)
	var tint := FREE if spot.valid else TAKEN
	draw_rect(area, tint)
	draw_rect(area.grow(-0.5), Color(tint, 1.0), false, 1.0)
	for shown in piece.with_riders():
		var sprite := Selection.sprite_of(shown.object())
		var region := sprite.region_rect
		if shown.object() is Fence:
			region = (shown.object() as Fence).region_at(_map(), spot.place)
		var at := shown.place + spot.place - piece.place + sprite.offset
		draw_texture_rect_region(sprite.texture, Rect2(at, region.size), region, GHOST_FREE if spot.valid else GHOST_TAKEN)
