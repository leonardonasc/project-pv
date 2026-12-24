extends ModalWindow
class_name MapWindow
## Mapa do mundo com a posição do jogador.

## Moldura de cada região, de fora para dentro.
const BORDERS := [[6.0, Color("905e5d")], [3.0, Color("f3e5c2")]]
const HERE := Color("d8302f")
const TITLE_HEIGHT := 33.0

@export var atlas: WorldAtlas

var _here: Variant
var _time := 0.0
var _tile_pixels := 1.0

@onready var _board: Control = %MapBoard
@onready var _where: Label = %MapWhere


func _ready() -> void:
	super._ready()
	atlas = atlas.without(get_node("/root/WorldManager").closed_maps)
	_tile_pixels = atlas.tile_pixels()
	_board.custom_minimum_size = Vector2(atlas.bounds().size) * _tile_pixels + Vector2(0, TITLE_HEIGHT)
	_board.draw.connect(_draw_board)
	(%MapClose as Button).pressed.connect(close)
	for region in atlas.regions:
		_add_label(region.title, to_board(Vector2(region.area.position)) - Vector2(0, TITLE_HEIGHT), &"")
	for place in atlas.places:
		var at := to_board(Vector2(atlas.region(place.region).area.position) + place.tile)
		var label := _add_label(place.title, at, &"MapLabel")
		label.set_meta(&"centered", at)


func _input(event: InputEvent) -> void:
	super._input(event)
	if visible and event.is_action_pressed("open_map") and not event.is_echo():
		close()
		get_viewport().set_input_as_handled()


func open() -> void:
	var map := get_tree().current_scene as WorldMap
	_here = atlas.locate(map.map_id, _player.position) if map != null else null
	_where.text = "Você está aqui: %s" % _name_of(map.map_id) if _here != null else "Este lugar não está no mapa"
	_set_open(true)
	for label: Label in _board.get_children():
		if label.has_meta(&"centered"):
			label.position = (label.get_meta(&"centered") as Vector2) - Vector2(label.get_combined_minimum_size().x * 0.5, 0)
	(%MapClose as Button).grab_focus()


## Do mapa do mundo, em tiles, para o desenho.
func to_board(tile: Vector2) -> Vector2:
	return (tile - Vector2(atlas.bounds().position)) * _tile_pixels + Vector2(0, TITLE_HEIGHT)


func marker() -> Variant:
	return to_board(_here) if _here != null else null


func _process(delta: float) -> void:
	if visible:
		_time += delta
		_board.queue_redraw()


func _name_of(map_id: StringName) -> String:
	if atlas.region(map_id) != null:
		return atlas.region(map_id).title
	for place in atlas.places:
		if place.interior_id == map_id:
			return place.title
	return ""


func _add_label(text: String, at: Vector2, variation: StringName) -> Label:
	var label := Label.new()
	label.text = text
	label.position = at
	label.theme_type_variation = variation
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_board.add_child(label)
	return label


func _draw_board() -> void:
	for region in atlas.regions:
		var area := Rect2(to_board(Vector2(region.area.position)), Vector2(region.area.size) * _tile_pixels)
		for border: Array in BORDERS:
			_board.draw_rect(area.grow(border[0]), border[1])
		_board.draw_texture_rect(region.picture, area, false)
	if _here != null:
		var at := to_board(_here)
		var size := 7.0 + sin(_time * 5.0) * 1.5
		_board.draw_rect(Rect2(at - Vector2.ONE * (size + 3.0), Vector2.ONE * (size + 3.0) * 2.0), Color.WHITE)
		_board.draw_rect(Rect2(at - Vector2.ONE * size, Vector2.ONE * size * 2.0), HERE)
