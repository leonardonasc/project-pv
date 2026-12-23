extends Node2D
class_name Interactor
## Tecla de interação do jogador: usa o objeto mais próximo ou colhe a planta
## madura à frente ou sob os pés.

## Texto da ação disponível agora; vazio quando não há nenhuma.
signal prompt_changed(text: String)
signal refused(reason: String)

const INTERACTION_LAYER := 1 << 2

var prompt := ""

var _point: InteractionPoint
var _crop_cell := Vector2i.ZERO

@onready var _player: PlayerController = get_parent()
@onready var _inventory: PlayerInventory = $"../Inventory"
@onready var _tools: ToolUser = $"../ToolUser"
@onready var _harvest_sound: AudioStreamPlayer = $HarvestSound


func _physics_process(_delta: float) -> void:
	var next := _find() if not _player.controls_locked else ""
	if next != prompt:
		prompt = next
		prompt_changed.emit(prompt)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not event.is_echo() and try_interact():
		get_viewport().set_input_as_handled()


func try_interact() -> bool:
	# Procura de novo: o alvo do último quadro pode já ter saído do mapa.
	if _player.controls_locked or _find().is_empty():
		return false
	if _point != null:
		_point.interact(_player)
	elif _tools.field().harvest(_crop_cell, _inventory.bag):
		_harvest_sound.play()
	else:
		refused.emit("Inventário cheio")
	return true


func _find() -> String:
	_point = _nearest_point()
	if _point != null:
		return _point.prompt
	var field := _tools.field() if _tools.map() != null else null
	if field != null:
		for reach: int in [1, 0]:
			_crop_cell = _tools.facing_cell(reach)
			var plant := field.plant_at(_crop_cell)
			if plant != null and plant.is_mature():
				return "Colher " + plant.crop.display_name.to_lower()
	return ""


func _nearest_point() -> InteractionPoint:
	var query := PhysicsPointQueryParameters2D.new()
	query.position = global_position + ToolUser.FEET
	query.collision_mask = INTERACTION_LAYER
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var nearest: InteractionPoint
	for hit in get_world_2d().direct_space_state.intersect_point(query):
		var found := hit.collider as InteractionPoint
		if found != null and (nearest == null or global_position.distance_squared_to(found.global_position) < global_position.distance_squared_to(nearest.global_position)):
			nearest = found
	return nearest
