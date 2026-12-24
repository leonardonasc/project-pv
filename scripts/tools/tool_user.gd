extends Node2D
class_name ToolUser
## Usa a ferramenta do slot ativo no alvo apontado pelo mouse. Um uso por vez: o
## personagem vira para o alvo e fica parado até terminar.

signal use_started(tool: ToolData)
## applied é falso quando o golpe não encontrou alvo válido.
signal use_finished(tool: ToolData, applied: bool)
## A ação não pôde ser feita, com o motivo para mostrar ao jogador.
signal use_refused(reason: String)

const LOCK := &"tool"
const NO_ENERGY := "Sem stamina. Durma para recuperar."

## Alvo atual da ferramenta equipada, ou null sem ferramenta.
var current_aim: TargetAim

var _tool: ToolData
# Ponto clicado: mover o mouse durante o golpe não muda o alvo.
var _point := Vector2.ZERO
var _elapsed := 0.0
var _impact_done := false
var _applied := false

@onready var _player: PlayerController = get_parent()
@onready var _inventory: PlayerInventory = $"../Inventory"
@onready var _energy: PlayerEnergy = $"../Energy"
@onready var _targeting: PlayerTargeting = $"../Targeting"
@onready var _interactor: Interactor = $"../Interactor"
@onready var _mover: FurnitureMover = $"../FurnitureMover"
@onready var _sprite: Sprite2D = $ToolSprite
@onready var _indicator: TargetIndicator = $Indicator
@onready var _sound: AudioStreamPlayer = $ImpactSound


func _ready() -> void:
	_sprite.hide()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("use_item") and not event.is_echo() and try_use():
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if is_using():
		_advance(delta)
	var tool := _tool if is_using() else equipped_tool()
	var aiming := tool != null and map() != null and (is_using() or not _targeting.is_over_interface())
	current_aim = tool.action.aim(self, tool, _point if is_using() else _targeting.pointer()) if aiming else null
	_indicator.show_aim(_shown_aim())


func is_using() -> bool:
	return _tool != null


func equipped_tool() -> ToolData:
	return _inventory.selected_item() as ToolData


## Começa a usar a ferramenta equipada no alvo sob o mouse. Falso se já houver um
## uso em andamento, se os controles estiverem travados, se o alvo estiver fora de
## alcance ou se faltar energia.
func try_use() -> bool:
	var tool := equipped_tool()
	if tool == null or tool.action == null or is_using() or _player.controls_locked:
		return false
	if map() == null or _targeting.is_over_interface():
		return false
	var point := _targeting.pointer()
	var aim := tool.action.aim(self, tool, point)
	if not aim.is_reachable():
		_refuse(aim.reason)
		return false
	if not _energy.can_spend(tool.energy_cost):
		_refuse(NO_ENERGY)
		return false
	_tool = tool
	_point = point
	_player.face(_targeting.facing_towards(aim))
	_elapsed = 0.0
	_impact_done = false
	_applied = false
	_player.set_lock(LOCK, true)
	_update_sprite()
	use_started.emit(tool)
	return true


func map() -> WorldMap:
	return _player.get_parent() as WorldMap


func field() -> FarmField:
	return map().find_field()


func season_id() -> StringName:
	return (get_node("/root/GameSession").clock as GameClock).season().id


func bag() -> Inventory:
	return _inventory.bag


func targeting() -> PlayerTargeting:
	return _targeting


func _advance(delta: float) -> void:
	_elapsed += delta
	if not _impact_done and _elapsed >= _tool.use_time * _tool.impact_moment:
		_impact_done = true
		_impact()
	if _elapsed < _tool.use_time:
		_update_sprite()
		return
	var finished := _tool
	_tool = null
	_sprite.hide()
	_player.set_lock(LOCK, false)
	use_finished.emit(finished, _applied)


func _impact() -> void:
	var aim := _tool.action.aim(self, _tool, _point)
	# Só um golpe com efeito gasta energia e faz som.
	if not aim.valid:
		_refuse(aim.reason)
		return
	if not _energy.spend(_tool.energy_cost):
		_refuse(NO_ENERGY)
		return
	_tool.action.apply(self, _tool, aim)
	_applied = true
	if _tool.impact_sound != null:
		_sound.stream = _tool.impact_sound
		_sound.play()


# Um móvel ou objeto interativo aparece quando a ferramenta não serve no mesmo ponto.
func _shown_aim() -> TargetAim:
	if is_using():
		return current_aim
	if _player.controls_locked:
		return null
	if current_aim != null and current_aim.valid:
		return current_aim
	if _mover.current_aim != null:
		return _mover.current_aim
	if _interactor.current_aim != null:
		return _interactor.current_aim
	return current_aim


func _refuse(reason: String) -> void:
	if not reason.is_empty():
		_indicator.flash_refusal()
		use_refused.emit(reason)


func _update_sprite() -> void:
	var facing := _player.facing_index
	_sprite.texture = _tool.sheet_for(facing)
	_sprite.visible = _sprite.texture != null
	_sprite.hframes = _tool.sheet_frames
	_sprite.offset = _tool.offset_up if facing == 3 else Vector2.ZERO
	# As folhas laterais das ferramentas apontam para a esquerda, ao contrário das
	# do personagem.
	_sprite.flip_h = facing == 2
	# De costas, a ferramenta fica atrás do corpo.
	_sprite.z_index = -1 if facing == 3 else 0
	# O primeiro quadro é a preparação; os demais, o golpe.
	var impact_time := _tool.use_time * _tool.impact_moment
	var after := clampf((_elapsed - impact_time) / maxf(_tool.use_time - impact_time, 0.01), 0.0, 0.99)
	_sprite.frame = 0 if _elapsed < impact_time else mini(1 + int(after * (_tool.sheet_frames - 1)), _tool.sheet_frames - 1)
