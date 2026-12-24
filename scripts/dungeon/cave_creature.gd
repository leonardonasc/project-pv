extends CharacterBody2D
class_name CaveCreature
## Criatura de ambiente: anda um pouco, para, e anda de novo. Não ataca, não é alvo de nada
## e não barra o jogador.
##
## As que andam desviam do cenário pela física. As que voam passam por cima dos objetos.
## Nenhuma sai do piso do mapa nem se afasta demais de onde a cena a colocou.

const IDLE := &"idle"
const MOVE := &"move"
const MOVE_SIDE := &"move_side"
const SHADOW := Color(0.18, 0.1, 0.2, 0.35)

## Passa por cima dos objetos e projeta uma sombra no chão.
@export var flies := false
@export_range(4.0, 80.0, 1.0) var speed := 16.0
## Distância máxima do lugar de origem, em pixels.
@export_range(16.0, 200.0, 1.0) var roam_radius := 56.0
@export_range(0.0, 10.0, 0.1) var rest_minimum := 0.8
@export_range(0.0, 10.0, 0.1) var rest_maximum := 2.6
## Folga até a parede, em pixels.
@export_range(0.0, 16.0, 1.0) var wall_margin := 6.0

var _home := Vector2.ZERO
var _target := Vector2.ZERO
var _time_left := 0.0
var _is_moving := false
var _map: WorldMap

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	_home = position
	_map = _find_map()
	_rest()
	_sprite.frame = randi() % _sprite.sprite_frames.get_frame_count(_sprite.animation)


func _draw() -> void:
	if flies:
		draw_rect(Rect2(-3, -2, 6, 3), SHADOW)
		draw_rect(Rect2(-4, -1, 8, 1), SHADOW)


func _physics_process(delta: float) -> void:
	_time_left -= delta
	if not _is_moving:
		if _time_left <= 0.0:
			_choose_target()
		return
	var step := position.move_toward(_target, speed * delta)
	if _time_left <= 0.0 or step == position or not _is_floor(step):
		_rest()
	elif flies:
		position = step
	else:
		velocity = position.direction_to(_target) * speed
		if move_and_slide():
			_rest()


func _rest() -> void:
	_is_moving = false
	velocity = Vector2.ZERO
	_time_left = randf_range(rest_minimum, maxf(rest_minimum, rest_maximum))
	_sprite.play(IDLE)


func _choose_target() -> void:
	var wanted := _home + Vector2.from_angle(randf() * TAU) * randf_range(0.2, 1.0) * roam_radius
	if not _is_way_clear(wanted):
		# Sem caminho nesta direção, tenta outra daqui a pouco.
		_time_left = 0.15
		return
	_target = wanted
	_is_moving = true
	_time_left = position.distance_to(_target) / speed + 0.5
	var way := _target - position
	_sprite.flip_h = way.x < 0.0
	_sprite.play(MOVE_SIDE if absf(way.x) > absf(way.y) and _sprite.sprite_frames.has_animation(MOVE_SIDE) else MOVE)


func _is_way_clear(to: Vector2) -> bool:
	var steps := maxi(ceili(position.distance_to(to) / 8.0), 1)
	for index in range(1, steps + 1):
		if not _is_floor(position.lerp(to, float(index) / steps)):
			return false
	return true


# As paredes não têm superfície: só o piso conta.
func _is_floor(at: Vector2) -> bool:
	if _map == null:
		return false
	for side: Vector2 in [Vector2(-wall_margin, 0), Vector2(wall_margin, 0), Vector2(0, -wall_margin), Vector2(0, wall_margin * 0.5)]:
		if _map.surface_of_tile(at + side).is_empty():
			return false
	return true


func _find_map() -> WorldMap:
	var node := get_parent()
	while node != null and not node is WorldMap:
		node = node.get_parent()
	return node as WorldMap
