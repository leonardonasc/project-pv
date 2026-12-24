extends Node2D
class_name FurnitureMover
## Pega um objeto do mapa. O clique o leva direto para um slot da hotbar, que passa a ser
## o ativo, e DecorationPlacer cuida do resto. Se não couber tudo, nada muda.

signal hints_changed(hints: Dictionary)
signal refused(reason: String)

## Objeto sob o mouse que responde ao clique, ou null.
var current_aim: TargetAim

var _hints := {}

@onready var _player: PlayerController = get_parent()
@onready var _targeting: PlayerTargeting = $"../Targeting"
@onready var _inventory: PlayerInventory = $"../Inventory"
@onready var _tools: ToolUser = $"../ToolUser"
@onready var _placer: DecorationPlacer = $"../DecorationPlacer"
@onready var _sound: AudioStreamPlayer = $PlaceSound


func _physics_process(_delta: float) -> void:
	current_aim = _find()
	var hints := {&"use_item": "Pegar"} if current_aim != null else {}
	if hints != _hints:
		_hints = hints
		hints_changed.emit(hints)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("use_item") and not event.is_echo() and try_pick_up():
		get_viewport().set_input_as_handled()


## Verdadeiro se um clique agora pegaria alguma coisa.
func has_target() -> bool:
	return _find() != null


## Pega o objeto sob o mouse. Uma ferramenta que sirva no mesmo ponto tem prioridade.
## Verdadeiro se o clique foi usado, mesmo que não haja espaço.
func try_pick_up() -> bool:
	var aim := _find()
	if aim == null:
		return false
	current_aim = null
	var piece := aim.source as Movable
	var group := HeldGroup.of(piece)
	var reason := FurnitureState.collect(_player.get_parent(), piece, _inventory.bag)
	if not reason.is_empty():
		refused.emit(reason)
		return true
	_inventory.bring_to_hand(group.uid)
	_placer.hold(group)
	_sound.play()
	return true


# O que está em cima vence o que está no chão, e tudo vence os tapetes.
func _find() -> TargetAim:
	var map := _player.get_parent() as WorldMap
	if map == null or not map.furniture_editable or _player.controls_locked or _targeting.is_over_interface():
		return null
	if _placer.can_place() or _placer.is_settling() or _is_for_tool(_tools.current_aim):
		return null
	var point := _targeting.pointer()
	var best: Movable
	for found: Movable in get_tree().get_nodes_in_group(Movable.GROUP):
		if map.is_ancestor_of(found) and found.can_be_taken() and found.is_pointed_at(point) and (best == null or _depth(found) > _depth(best)):
			best = found
	if best == null or not map.is_within_furniture_reach(_targeting.feet(), best.base()):
		return null
	var aim := TargetAim.new()
	aim.source = best
	aim.rect = Selection.visual(best.object())
	aim.base = best.base()
	aim.valid = true
	return aim


# Apontada para o que ela quebra, a ferramenta responde mesmo quando não pode agir, e
# assim diz por quê em vez de o objeto ser pego.
func _is_for_tool(aim: TargetAim) -> bool:
	return aim != null and (aim.valid or (aim.harvestable != null and aim.is_reachable()))


func _depth(found: Movable) -> float:
	return found.object().global_position.y - (100000.0 if found.kind == Movable.Kind.RUG else 0.0)
