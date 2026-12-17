class_name PlayerController
extends CharacterBody2D

@export_range(1.0, 500.0, 1.0) var walk_speed: float = 48.0
@export_range(1.0, 700.0, 1.0) var run_speed: float = 72.0
@export_range(0.5, 4.0, 0.25) var default_camera_zoom: float = 2.0
@export_range(0.5, 4.0, 0.25) var minimum_camera_zoom: float = 1.0
@export_range(0.5, 8.0, 0.25) var maximum_camera_zoom: float = 4.0
@export_range(0.05, 1.0, 0.05) var camera_zoom_step: float = 0.25

@export var visual_profile: PlayerVisualProfile

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var camera: Camera2D = $Camera2D

var facing_index: int = 0
var animation_state: String = "idle"
var held_direction_keys: Array[int] = []


func _ready() -> void:
	default_camera_zoom = clampf(default_camera_zoom, minimum_camera_zoom, maximum_camera_zoom)
	camera.zoom = Vector2(default_camera_zoom, default_camera_zoom)
	assert(visual_profile != null, "PlayerVisualProfile is required")
	sprite.position = visual_profile.sprite_offset
	camera.offset = sprite.position
	sprite.sprite_frames = _build_sprite_frames()
	_update_animation(Vector2.ZERO, false)


func _physics_process(_delta: float) -> void:
	var input_direction := _get_input_direction()
	if not input_direction.is_zero_approx():
		set_facing_from_direction(input_direction)
	var is_running := Input.is_action_pressed("run") and not input_direction.is_zero_approx()
	velocity = calculate_velocity(input_direction, is_running)
	_update_animation(input_direction, is_running)
	move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			adjust_camera_zoom(1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			adjust_camera_zoom(-1)


func _input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if key_event.echo or _direction_for_key(key_event.physical_keycode).is_zero_approx():
		return
	if key_event.pressed:
		held_direction_keys.erase(key_event.physical_keycode)
		held_direction_keys.append(key_event.physical_keycode)
	else:
		held_direction_keys.erase(key_event.physical_keycode)


func _get_input_direction() -> Vector2:
	for index in range(held_direction_keys.size() - 1, -1, -1):
		var direction := _direction_for_key(held_direction_keys[index])
		if not direction.is_zero_approx():
			return direction
	return Vector2.ZERO


func _direction_for_key(physical_keycode: int) -> Vector2:
	match physical_keycode:
		65, 4194319:
			return Vector2.LEFT
		68, 4194321:
			return Vector2.RIGHT
		87, 4194320:
			return Vector2.UP
		83, 4194322:
			return Vector2.DOWN
		_:
			return Vector2.ZERO


func calculate_velocity(input_direction: Vector2, is_running: bool) -> Vector2:
	var direction := input_direction.limit_length(1.0)
	var speed := run_speed if is_running else walk_speed
	return direction * speed


func set_facing_from_direction(direction: Vector2) -> void:
	if direction.is_zero_approx():
		return
	# Diagonals use the vertical-facing art; only pure horizontal input uses side frames.
	if absf(direction.y) > 0.001:
		facing_index = 3 if direction.y < 0.0 else 0
	else:
		facing_index = 1 if direction.x < 0.0 else 2


func adjust_camera_zoom(direction: int) -> void:
	var next_zoom := camera.zoom.x + camera_zoom_step * signi(direction)
	var bounded_zoom := clampf(next_zoom, minimum_camera_zoom, maximum_camera_zoom)
	camera.zoom = Vector2(bounded_zoom, bounded_zoom)


func _update_animation(input_direction: Vector2, is_running: bool) -> void:
	var direction_name := _facing_name()
	var next_state := "idle" if input_direction.is_zero_approx() else ("run" if is_running else "walk")
	var next_animation := next_state + "_" + direction_name
	sprite.flip_h = facing_index == 1
	if sprite.animation != next_animation:
		sprite.play(next_animation)
	sprite.speed_scale = 1.5 if next_state == "run" else 1.0
	animation_state = next_state


func _facing_name() -> String:
	match facing_index:
		1:
			return "left"
		2:
			return "right"
		3:
			return "up"
		_:
			return "down"


func _build_sprite_frames() -> SpriteFrames:
	var frame_size := visual_profile.frame_size
	assert(visual_profile.idle_sheet.get_size() == Vector2(frame_size.x * visual_profile.idle_frame_count, frame_size.y * 3), "Idle sheet regions do not match PlayerVisualProfile")
	assert(visual_profile.walk_sheet.get_size() == Vector2(frame_size.x * visual_profile.walk_frame_count, frame_size.y * 3), "Walk sheet regions do not match PlayerVisualProfile")
	var frames := SpriteFrames.new()
	for animation_name in frames.get_animation_names():
		frames.remove_animation(animation_name)
	_add_directional_animation(frames, "idle_down", visual_profile.idle_sheet, visual_profile.down_row, visual_profile.idle_frame_count, visual_profile.idle_fps)
	_add_directional_animation(frames, "idle_up", visual_profile.idle_sheet, visual_profile.up_row, visual_profile.idle_frame_count, visual_profile.idle_fps)
	_add_directional_animation(frames, "idle_right", visual_profile.idle_sheet, visual_profile.side_row, visual_profile.idle_frame_count, visual_profile.idle_fps)
	_add_directional_animation(frames, "idle_left", visual_profile.idle_sheet, visual_profile.side_row, visual_profile.idle_frame_count, visual_profile.idle_fps)
	_add_directional_animation(frames, "walk_down", visual_profile.walk_sheet, visual_profile.down_row, visual_profile.walk_frame_count, visual_profile.walk_fps)
	_add_directional_animation(frames, "walk_up", visual_profile.walk_sheet, visual_profile.up_row, visual_profile.walk_frame_count, visual_profile.walk_fps)
	_add_directional_animation(frames, "walk_right", visual_profile.walk_sheet, visual_profile.side_row, visual_profile.walk_frame_count, visual_profile.walk_fps)
	_add_directional_animation(frames, "walk_left", visual_profile.walk_sheet, visual_profile.side_row, visual_profile.walk_frame_count, visual_profile.walk_fps)
	_add_directional_animation(frames, "run_down", visual_profile.walk_sheet, visual_profile.down_row, visual_profile.walk_frame_count, visual_profile.walk_fps)
	_add_directional_animation(frames, "run_up", visual_profile.walk_sheet, visual_profile.up_row, visual_profile.walk_frame_count, visual_profile.walk_fps)
	_add_directional_animation(frames, "run_right", visual_profile.walk_sheet, visual_profile.side_row, visual_profile.walk_frame_count, visual_profile.walk_fps)
	_add_directional_animation(frames, "run_left", visual_profile.walk_sheet, visual_profile.side_row, visual_profile.walk_frame_count, visual_profile.walk_fps)
	for animation_name in frames.get_animation_names():
		frames.set_animation_loop(animation_name, true)
	return frames


func _add_directional_animation(frames: SpriteFrames, animation_name: StringName, sheet: Texture2D, row: int, frame_count: int, fps: float) -> void:
	frames.add_animation(animation_name)
	frames.set_animation_speed(animation_name, fps)
	for column in range(frame_count):
		var atlas_frame := AtlasTexture.new()
		atlas_frame.atlas = sheet
		atlas_frame.region = Rect2(column * visual_profile.frame_size.x, row * visual_profile.frame_size.y, visual_profile.frame_size.x, visual_profile.frame_size.y)
		frames.add_frame(animation_name, atlas_frame)
