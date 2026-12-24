class_name PlayerController
extends CharacterBody2D

const CARRY := "carry_"
const DIRECTION_ACTIONS := {
	&"move_left": Vector2.LEFT,
	&"move_right": Vector2.RIGHT,
	&"move_up": Vector2.UP,
	&"move_down": Vector2.DOWN,
}

@export_range(1.0, 500.0, 1.0) var walk_speed: float = 48.0
@export_range(1.0, 700.0, 1.0) var run_speed: float = 72.0
## Quantas vezes mais rápido se anda com o cheat de velocidade no máximo.
@export_range(1.0, 40.0, 1.0) var top_speed_cheat: float = 15.0
@export_range(0.5, 4.0, 0.25) var default_camera_zoom: float = 2.0
@export_range(0.5, 4.0, 0.25) var minimum_camera_zoom: float = 1.0
@export_range(0.5, 8.0, 0.25) var maximum_camera_zoom: float = 4.0
@export_range(0.05, 1.0, 0.05) var camera_zoom_step: float = 0.25

@export var visual_profile: PlayerVisualProfile

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var camera: Camera2D = $Camera2D

## Nome escolhido pelo jogador ao criar a partida.
var display_name := ""
## De 0 (normal) a 100. Só para testes: ver CheatsPage.
var speed_cheat := 0.0

var facing_index: int = 0
var animation_state: String = "idle"
## Braços erguidos, segurando algo acima da cabeça.
var carrying := false:
	set(value):
		carrying = value and visual_profile.can_carry()
# Teclas direcionais seguradas, da mais antiga para a mais recente. Cada item
# guarda {"key": int, "direction": Vector2}.
var held_directions: Array[Dictionary] = []
## Direção pedida neste passo de física; zero quando parado ou travado.
var move_direction := Vector2.ZERO
## Verdadeiro enquanto algum sistema travar movimento, zoom e ferramentas. As teclas
## seguem registradas, então soltar uma tecla durante a trava não deixa o
## personagem andando depois.
var controls_locked: bool:
	get:
		return not _locks.is_empty()
var _locks: Dictionary = {}
var _map_minimum_zoom := 0.0
var _chosen_zoom := 0.0


func _ready() -> void:
	default_camera_zoom = clampf(default_camera_zoom, minimum_camera_zoom, maximum_camera_zoom)
	_chosen_zoom = default_camera_zoom
	camera.zoom = Vector2(default_camera_zoom, default_camera_zoom)
	assert(visual_profile != null, "PlayerVisualProfile is required")
	sprite.position = visual_profile.sprite_offset
	camera.offset = sprite.position
	sprite.sprite_frames = _build_sprite_frames()
	sprite.animation = &"idle_down"
	_update_animation(Vector2.ZERO, false)


func _physics_process(_delta: float) -> void:
	var input_direction := Vector2.ZERO if controls_locked else _get_input_direction()
	move_direction = input_direction
	if not input_direction.is_zero_approx():
		set_facing_from_direction(input_direction)
	var is_running := Input.is_action_pressed("run") and not input_direction.is_zero_approx()
	velocity = calculate_velocity(input_direction, is_running) * lerpf(1.0, top_speed_cheat, speed_cheat / 100.0)
	_update_animation(input_direction, is_running)
	move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
	if controls_locked:
		return
	if event.is_action_pressed("zoom_in"):
		adjust_camera_zoom(1)
	elif event.is_action_pressed("zoom_out"):
		adjust_camera_zoom(-1)


func _input(event: InputEvent) -> void:
	var key_event := event as InputEventKey
	if key_event == null or key_event.echo:
		return
	var key := key_event.physical_keycode if key_event.physical_keycode != KEY_NONE else key_event.keycode
	if not key_event.pressed:
		_release_key(key)
		return
	var direction := _direction_for_event(key_event)
	if not direction.is_zero_approx():
		_release_key(key)
		held_directions.append({"key": key, "direction": direction})


func _notification(what: int) -> void:
	# Sem foco a janela não recebe o evento de soltar a tecla; sem esta limpeza o
	# personagem continuaria andando sozinho.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		held_directions.clear()


func _release_key(key: int) -> void:
	for index in range(held_directions.size() - 1, -1, -1):
		if held_directions[index].key == key:
			held_directions.remove_at(index)


func _get_input_direction() -> Vector2:
	return Vector2.ZERO if held_directions.is_empty() else held_directions.back().direction


func _direction_for_event(event: InputEvent) -> Vector2:
	for action: StringName in DIRECTION_ACTIONS:
		if event.is_action(action):
			return DIRECTION_ACTIONS[action]
	return Vector2.ZERO


func calculate_velocity(input_direction: Vector2, is_running: bool) -> Vector2:
	var direction := input_direction.limit_length(1.0)
	var speed := run_speed if is_running else walk_speed
	return direction * speed


func set_facing_from_direction(direction: Vector2) -> void:
	if direction.is_zero_approx():
		return
	if absf(direction.y) > 0.001:
		facing_index = 3 if direction.y < 0.0 else 0
	else:
		facing_index = 1 if direction.x < 0.0 else 2


## Trava ou destrava os controles em nome de um sistema. Eles só voltam quando
## todos os sistemas soltarem a própria trava.
func set_lock(source: StringName, locked: bool) -> void:
	if locked:
		_locks[source] = true
	else:
		_locks.erase(source)


## Vira o personagem parado para uma direção (mesmos índices de facing_index).
func face(index: int) -> void:
	facing_index = index
	_update_animation(Vector2.ZERO, false)


## Verdadeiro só quando o corpo saiu do lugar no último passo de física. Empurrar
## uma parede não conta.
func is_effectively_moving() -> bool:
	return not move_direction.is_zero_approx() and get_position_delta().length() > _minimum_step()


func _minimum_step() -> float:
	return walk_speed * get_physics_process_delta_time() * 0.25


func adjust_camera_zoom(direction: int) -> void:
	_set_camera_zoom(camera.zoom.x + camera_zoom_step * signi(direction))
	_chosen_zoom = camera.zoom.x


## Menor zoom permitido pelo mapa atual; 0 deixa valer só o limite do jogador. O
## zoom escolhido pelo jogador volta ao sair de um mapa que exigia mais.
func set_map_minimum_zoom(value: float) -> void:
	_map_minimum_zoom = value
	_set_camera_zoom(_chosen_zoom)


func _set_camera_zoom(value: float) -> void:
	var lowest := maxf(minimum_camera_zoom, _map_minimum_zoom)
	var bounded_zoom := clampf(value, lowest, maxf(maximum_camera_zoom, lowest))
	camera.zoom = Vector2(bounded_zoom, bounded_zoom)


func _update_animation(input_direction: Vector2, is_running: bool) -> void:
	var direction_name := _facing_name()
	var next_state := "idle" if input_direction.is_zero_approx() else ("run" if is_running else "walk")
	var next_animation := (CARRY if carrying else "") + next_state + "_" + direction_name
	sprite.flip_h = facing_index == 1
	if sprite.animation != next_animation:
		# Erguer ou baixar os braços não interrompe o passo.
		var same_step := String(sprite.animation).trim_prefix(CARRY) == next_animation.trim_prefix(CARRY)
		var frame := sprite.frame
		var progress := sprite.frame_progress
		sprite.play(next_animation)
		if same_step:
			sprite.set_frame_and_progress(frame, progress)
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
	_add_motions(frames, "", visual_profile.idle_sheet, visual_profile.walk_sheet)
	if visual_profile.can_carry():
		_add_motions(frames, CARRY, visual_profile.carry_idle_sheet, visual_profile.carry_walk_sheet)
	for animation_name in frames.get_animation_names():
		frames.set_animation_loop(animation_name, true)
	return frames


func _add_motions(frames: SpriteFrames, prefix: String, idle_sheet: Texture2D, walk_sheet: Texture2D) -> void:
	var rows := {"down": visual_profile.down_row, "up": visual_profile.up_row, "left": visual_profile.side_row, "right": visual_profile.side_row}
	for direction: String in rows:
		_add_directional_animation(frames, prefix + "idle_" + direction, idle_sheet, rows[direction], visual_profile.idle_frame_count, visual_profile.idle_fps)
		for motion: String in ["walk_", "run_"]:
			_add_directional_animation(frames, prefix + motion + direction, walk_sheet, rows[direction], visual_profile.walk_frame_count, visual_profile.walk_fps)


## Altura das mãos erguidas no quadro atual, em relação aos pés.
func raised_hands_height() -> float:
	var hands := visual_profile.carry_idle_hands if animation_state == "idle" else visual_profile.carry_walk_hands
	var line := hands[sprite.frame] if sprite.frame < hands.size() else 0
	return sprite.position.y - visual_profile.frame_size.y * 0.5 + line


func _add_directional_animation(frames: SpriteFrames, animation_name: StringName, sheet: Texture2D, row: int, frame_count: int, fps: float) -> void:
	frames.add_animation(animation_name)
	frames.set_animation_speed(animation_name, fps)
	for column in range(frame_count):
		var atlas_frame := AtlasTexture.new()
		atlas_frame.atlas = sheet
		atlas_frame.region = Rect2(column * visual_profile.frame_size.x, row * visual_profile.frame_size.y, visual_profile.frame_size.x, visual_profile.frame_size.y)
		frames.add_frame(animation_name, atlas_frame)
