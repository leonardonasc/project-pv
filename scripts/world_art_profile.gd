extends Resource
class_name WorldArtProfile

@export var grass_tileset: Texture2D
@export var road_tileset: Texture2D
@export var maple_tree_sheet: Texture2D
@export var grass_tile := Vector2i(9, 2)
@export var road_tiles: Array[Vector2i] = [
	Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0),
	Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1),
]
@export var tree_regions: Array[Rect2i] = [
	Rect2i(96, 0, 32, 48),
	Rect2i(64, 0, 32, 48),
]
