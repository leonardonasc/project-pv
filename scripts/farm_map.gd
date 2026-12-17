extends WorldMap
class_name FarmMap

const WATER_CELL := Vector2i(3, 3)
const DIRT_CELL := Vector2i(3, 10)
const DIRT_VARIATION := Vector2i(3, 13)
const DIRT_CELLS := [DIRT_CELL, DIRT_VARIATION]
const MAP_SIZE := Vector2i(40, 30)
const GRASS_VARIATIONS := [Vector2i(8, 2), Vector2i(10, 2)]


func _ready() -> void:
	# All visual and physical map content is authored in farm.tscn. This script
	# only places the player and applies per-map camera limits at runtime.
	var player := find_child("Player", true, false) as PlayerController
	if player == null:
		return
	var spawn := get_node_or_null("EntryPoints/PlayerSpawn") as Marker2D
	player.position = to_local(spawn.global_position) if spawn != null else world_spawn(&"start")
	_apply_camera_limits(player)


func world_spawn(point: StringName) -> Vector2:
	var marker_name := "PlayerSpawn"
	if point == &"from_village":
		marker_name = "FromVillage"
	elif point == &"from_wilderness":
		marker_name = "FromWilderness"
	var marker := get_node_or_null("EntryPoints/" + marker_name) as Marker2D
	if marker != null:
		return to_local(marker.global_position)
	return super.world_spawn(point)
