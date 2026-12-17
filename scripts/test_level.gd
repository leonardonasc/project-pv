extends Node2D

const TILE_SIZE: int = 16
const MAP_SIZE := Vector2i(640, 384)
const WALL_THICKNESS: int = TILE_SIZE
const FLOOR_COLOR_A := Color("64775f")
const FLOOR_COLOR_B := Color("6b8066")
const GRID_COLOR := Color("53674f")
const OBSTACLE_COLOR := Color("465b49")


func _ready() -> void:
	_create_obstacle(Rect2(0, 0, MAP_SIZE.x, WALL_THICKNESS))
	_create_obstacle(Rect2(0, MAP_SIZE.y - WALL_THICKNESS, MAP_SIZE.x, WALL_THICKNESS))
	_create_obstacle(Rect2(0, WALL_THICKNESS, WALL_THICKNESS, MAP_SIZE.y - 2 * WALL_THICKNESS))
	_create_obstacle(Rect2(MAP_SIZE.x - WALL_THICKNESS, WALL_THICKNESS, WALL_THICKNESS, MAP_SIZE.y - 2 * WALL_THICKNESS))
	_create_obstacle(Rect2(160, 112, 64, 16))
	_create_obstacle(Rect2(320, 160, 16, 64))
	_create_obstacle(Rect2(432, 256, 80, 16))


func _draw() -> void:
	for y in range(0, MAP_SIZE.y, TILE_SIZE):
		for x in range(0, MAP_SIZE.x, TILE_SIZE):
			var tile_color := FLOOR_COLOR_A if (x / TILE_SIZE + y / TILE_SIZE) % 2 == 0 else FLOOR_COLOR_B
			draw_rect(Rect2(x, y, TILE_SIZE, TILE_SIZE), tile_color)
	for x in range(0, MAP_SIZE.x + 1, TILE_SIZE):
		draw_line(Vector2(x, 0), Vector2(x, MAP_SIZE.y), GRID_COLOR, 1.0)
	for y in range(0, MAP_SIZE.y + 1, TILE_SIZE):
		draw_line(Vector2(0, y), Vector2(MAP_SIZE.x, y), GRID_COLOR, 1.0)


func _create_obstacle(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.position + rect.size * 0.5
	body.collision_layer = 1
	body.collision_mask = 1
	add_child(body)

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	body.add_child(collision)

	var visual := Polygon2D.new()
	visual.polygon = PackedVector2Array([
		Vector2(-rect.size.x * 0.5, -rect.size.y * 0.5),
		Vector2(rect.size.x * 0.5, -rect.size.y * 0.5),
		Vector2(rect.size.x * 0.5, rect.size.y * 0.5),
		Vector2(-rect.size.x * 0.5, rect.size.y * 0.5),
	])
	visual.color = OBSTACLE_COLOR
	body.add_child(visual)
	queue_redraw()
