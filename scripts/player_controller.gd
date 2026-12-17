class_name PlayerController
extends CharacterBody2D

const SPRITE_FRAME_SIZE := Vector2(32.0, 32.0)

@export_range(1.0, 500.0, 1.0) var walk_speed: float = 48.0
@export_range(1.0, 700.0, 1.0) var run_speed: float = 72.0
@export_range(0.5, 4.0, 0.25) var default_camera_zoom: float = 2.0
@export_range(0.5, 4.0, 0.25) var minimum_camera_zoom: float = 1.0
@export_range(0.5, 8.0, 0.25) var maximum_camera_zoom: float = 4.0
@export_range(0.05, 1.0, 0.05) var camera_zoom_step: float = 0.25

@onready var sprite: Sprite2D = $Sprite2D
@onready var camera: Camera2D = $Camera2D

var facing_index: int = 0


func _ready() -> void:
	default_camera_zoom = clampf(default_camera_zoom, minimum_camera_zoom, maximum_camera_zoom)
	camera.zoom = Vector2(default_camera_zoom, default_camera_zoom)
	_update_sprite_region()


func _physics_process(_delta: float) -> void:
	var input_direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if not input_direction.is_zero_approx():
		set_facing_from_direction(input_direction)
	velocity = calculate_velocity(input_direction, Input.is_action_pressed("run"))
	move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			adjust_camera_zoom(1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			adjust_camera_zoom(-1)


func calculate_velocity(input_direction: Vector2, is_running: bool) -> Vector2:
	var direction := input_direction.limit_length(1.0)
	var speed := run_speed if is_running else walk_speed
	return direction * speed


func set_facing_from_direction(direction: Vector2) -> void:
	if direction.is_zero_approx():
		return
	if absf(direction.x) > absf(direction.y):
		facing_index = 1 if direction.x < 0.0 else 2
	else:
		facing_index = 3 if direction.y < 0.0 else 0
	_update_sprite_region()


func adjust_camera_zoom(direction: int) -> void:
	var next_zoom := camera.zoom.x + camera_zoom_step * signi(direction)
	var bounded_zoom := clampf(next_zoom, minimum_camera_zoom, maximum_camera_zoom)
	camera.zoom = Vector2(bounded_zoom, bounded_zoom)


func _update_sprite_region() -> void:
	sprite.region_rect = Rect2(SPRITE_FRAME_SIZE.x * facing_index, 0.0, SPRITE_FRAME_SIZE.x, SPRITE_FRAME_SIZE.y)
