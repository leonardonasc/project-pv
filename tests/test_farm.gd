extends SceneTree

const FARM := preload("res://scenes/levels/farm.tscn")
const MAIN := preload("res://scenes/main.tscn")

var checks := 0
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var farm := FARM.instantiate() as FarmMap
	root.add_child(farm)
	current_scene = farm
	await process_frame
	var player := farm.get_node_or_null("Player") as PlayerController
	_check(player != null, "farm scene contains its Player instance")
	if player == null:
		_finish(farm)
		return

	var sprites := player.get_children().filter(func(node: Node): return node is AnimatedSprite2D)
	var collisions := player.get_children().filter(func(node: Node): return node is CollisionShape2D)
	var cameras := player.get_children().filter(func(node: Node): return node is Camera2D)
	_check(sprites.size() == 1 and sprites[0] == player.sprite and player.get_node_or_null("AnimatedSprite2D2") == null, "Player has one AnimatedSprite2D and the controller references it")
	_check(collisions.size() == 1 and collisions[0].name == "CollisionShape2D" and player.get_node_or_null("CollisionShape2D2") == null, "Player has one canonical CollisionShape2D")
	_check(cameras.size() == 1 and cameras[0] == player.camera and player.get_node_or_null("Camera2D2") == null, "Player has one Camera2D and the controller references it")
	var hitbox := collisions[0] as CollisionShape2D
	_check(hitbox.shape is RectangleShape2D and (hitbox.shape as RectangleShape2D).size == Vector2(12, 4) and hitbox.position == Vector2(0, -2), "approved player hitbox remains unchanged")
	_check(is_equal_approx(player.walk_speed, 48.0) and is_equal_approx(player.run_speed, 72.0), "approved player speeds remain unchanged")
	_check(player.camera.zoom == Vector2(2, 2) and player.camera.enabled, "approved player camera zoom and follow remain active")
	_check(player.camera.limit_left == 0 and player.camera.limit_top == 0 and player.camera.limit_right == 640 and player.camera.limit_bottom == 480, "farm camera limits remain applied to the referenced camera")

	var terrain := farm.get_node_or_null("Terrain") as TileMapLayer
	var paths := farm.get_node_or_null("Paths") as TileMapLayer
	var water := farm.get_node_or_null("Water") as TileMapLayer
	_check(terrain != null and paths != null and water != null and terrain.get_used_cells().size() >= 1200, "persisted map layers and terrain remain available")
	var terrain_cells := terrain.get_used_cells()
	var path_cells := paths.get_used_cells()
	var water_cells := water.get_used_cells()

	# Snapshot the user-authored house as found; startup must not mutate it.
	var house := farm.get_node_or_null("House") as StaticBody2D
	_check(house != null, "the manually added House remains in the farm scene")
	var house_transform := house.transform if house != null else Transform2D.IDENTITY
	var house_sprite := house.get_node_or_null("Sprite2D") as Sprite2D if house != null else null
	var sprite_transform := house_sprite.transform if house_sprite != null else Transform2D.IDENTITY
	var sprite_region := house_sprite.region_rect if house_sprite != null else Rect2()
	var house_collision := house.get_node_or_null("CollisionShape2D") as CollisionShape2D if house != null else null
	var collision_transform := house_collision.transform if house_collision != null else Transform2D.IDENTITY
	var collision_size := (house_collision.shape as RectangleShape2D).size if house_collision != null and house_collision.shape is RectangleShape2D else Vector2.ZERO
	if house != null and house_sprite != null and house_collision != null:
		_check(farm.y_sort_enabled and house.get_parent() == farm and player.get_parent() == farm and house.z_index == player.z_index, "house and player are sibling items under the shared Y Sort with matching Z Index")
		_check(_vector_approx(house.global_position, Vector2(308.5, 120.8104)), "house origin is at the visual bottom center")
		_check(_vector_approx(house_sprite.global_position, Vector2(309, 73)), "house visual global position is preserved")
		_check(_vector_approx(house_collision.global_position, Vector2(308.5, 96)) and collision_size == Vector2(59, 32), "house collision global position and dimensions are preserved")

	var spawn := farm.get_node_or_null("EntryPoints/PlayerSpawn") as Marker2D
	var village_entry := farm.get_node_or_null("EntryPoints/FromVillage") as Marker2D
	var wilderness_entry := farm.get_node_or_null("EntryPoints/FromWilderness") as Marker2D
	_check(spawn != null and player.global_position == spawn.global_position, "player spawn follows its editable marker")
	if village_entry != null:
		_check(farm.world_spawn(&"from_village") == village_entry.position, "village arrival uses its editable marker")
	if wilderness_entry != null:
		_check(farm.world_spawn(&"from_wilderness") == wilderness_entry.position, "wilderness arrival uses its editable marker")

	await process_frame
	await physics_frame
	_check(terrain.get_used_cells() == terrain_cells and paths.get_used_cells() == path_cells and water.get_used_cells() == water_cells, "runtime does not rebuild or overwrite the map layers")
	if house != null and house_sprite != null and house_collision != null:
		var current_size := (house_collision.shape as RectangleShape2D).size if house_collision.shape is RectangleShape2D else Vector2.ZERO
		_check(house.transform == house_transform and house_sprite.transform == sprite_transform and house_sprite.region_rect == sprite_region and house_collision.transform == collision_transform and current_size == collision_size, "runtime preserves all inspected manual house edits")

	var main := MAIN.instantiate()
	_check(main.get_script() == load("res://scripts/farm_map.gd"), "main scene still launches the editable farm")
	main.free()
	_finish(farm)

func _finish(farm: Node) -> void:
	current_scene = null
	farm.free()
	if failures.is_empty():
		print("PASS: farm regression tests (" + str(checks) + " checks)")
		quit(0)
	else:
		for failure in failures:
			push_error("FAIL: " + failure)
		quit(1)

func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)

func _vector_approx(actual: Vector2, expected: Vector2) -> bool:
	return is_equal_approx(actual.x, expected.x) and is_equal_approx(actual.y, expected.y)
