extends Node2D
class_name Interactor
## Interação do jogador: usa o objeto sob o mouse ou colhe a planta madura
## apontada.

## Texto da ação disponível agora; vazio quando não há nenhuma.
signal prompt_changed(text: String)
signal refused(reason: String)
signal harvested

var prompt := ""
## O que o mouse aponta e responde à interação, ou null.
var current_aim: TargetAim

@onready var _player: PlayerController = get_parent()
@onready var _inventory: PlayerInventory = $"../Inventory"
@onready var _tools: ToolUser = $"../ToolUser"
@onready var _targeting: PlayerTargeting = $"../Targeting"
@onready var _harvest_sound: AudioStreamPlayer = $HarvestSound


func _physics_process(_delta: float) -> void:
	current_aim = _find() if _can_interact() else null
	var next := current_aim.prompt if current_aim != null and current_aim.valid else ""
	if next != prompt:
		prompt = next
		prompt_changed.emit(prompt)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not event.is_echo() and try_interact():
		get_viewport().set_input_as_handled()


func try_interact() -> bool:
	if not _can_interact():
		return false
	# Procura de novo: o alvo do último quadro pode já ter saído do mapa.
	var aim := _find()
	if aim == null:
		return false
	if not aim.valid:
		refused.emit(aim.reason)
		return false
	_player.face(_targeting.facing_towards(aim))
	if aim.interaction != null:
		aim.interaction.interact(_player)
	elif _tools.field().harvest(aim.cell, _inventory.bag):
		_harvest_sound.play()
		harvested.emit()
	else:
		refused.emit("Inventário cheio")
	return true


func _can_interact() -> bool:
	return not _player.controls_locked and _tools.map() != null and not _targeting.is_over_interface()


func _find() -> TargetAim:
	var point := _targeting.pointer()
	var aim := _targeting.aim_at_interaction(point)
	if aim != null:
		return aim
	var field := _tools.field()
	var plant := field.plant_at(PlayerTargeting.cell_at(point)) if field != null else null
	if plant == null or not plant.is_mature():
		return null
	aim = _targeting.aim_at_cell(point, PlayerTargeting.HAND_REACH)
	aim.prompt = "Colher " + plant.crop.display_name.to_lower()
	aim.valid = aim.is_reachable()
	return aim
