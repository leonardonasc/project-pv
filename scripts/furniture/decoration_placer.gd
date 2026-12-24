extends FurniturePreview
class_name DecorationPlacer
## Coloca no mapa o objeto do slot ativo. A prévia acompanha o mouse enquanto o item
## estiver na mão; o clique coloca uma unidade e R gira. O item só sai da mochila no
## instante em que o objeto entra no mapa. Onde ele não cabe, o clique continua valendo
## para o objeto apontado.
##
## O que acabou de ser pego volta com o que estava em cima dele, e Esc o devolve ao lugar.
## Trocar de slot só o deixa na mochila.

const WRONG_MAP := "Não pode ser colocado aqui"
const ORIGIN_TAKEN := "Não dá para devolver ao lugar de origem"

# Objeto da prévia, fora do mapa. É ele mesmo que entra no mapa ao ser colocado.
var _piece: Movable
var _piece_map: WorldMap
var _settling := 0
var _version := -1
# Última orientação escolhida: vale para os próximos do mesmo item.
var _facing := 0
var _facing_item: DecorationData
var _group: HeldGroup
# Objetos da prévia que vão em cima de _piece: [{"piece", "uid"}].
var _riders: Array[Dictionary] = []

@onready var _mover: FurnitureMover = $"../FurnitureMover"
@onready var _sound: AudioStreamPlayer = $"../FurnitureMover/PlaceSound"


func _exit_tree() -> void:
	_let_go()


func _physics_process(_delta: float) -> void:
	_hold_selected()
	_settling = maxi(_settling - 1, 0)
	_aim()
	var hints := {&"use_item": "Colocar"} if can_place() else {}
	if spot != null and _piece.facing_count() > 1:
		hints[ROTATE] = "Girar"
	if can_put_back():
		hints[&"ui_cancel"] = "Devolver"
	_set_hints(hints)


func _input(event: InputEvent) -> void:
	if can_put_back() and event.is_action_pressed("ui_cancel"):
		put_back()
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed(ROTATE) and spot != null:
		_rotate(_piece)
		_facing = _piece.facing
		_facing_item = _piece.item
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("use_item") and try_place():
		get_viewport().set_input_as_handled()


## Objeto na mão, ou null.
func held_item() -> DecorationData:
	return _inventory.selected_item() as DecorationData


## Passa a segurar o que acabou de ser pego.
func hold(group: HeldGroup) -> void:
	_let_go()
	_group = group
	_settling = SETTLE_FRAMES


## Verdadeiro enquanto a prévia ainda está sendo montada: um clique não faz nada.
func is_settling() -> bool:
	return _group != null and _settling > 0


func can_put_back() -> bool:
	return _group != null and _piece != null and not _player.controls_locked


## Devolve ao lugar de origem o que acabou de ser pego. Se algo o ocupou, continua na mão.
func put_back() -> void:
	if not can_put_back():
		return
	_piece.set_facing(_group.facing)
	_layout = FurnitureLayout.new(_map(), _piece, _player, _group)
	var target := _layout.spot_of(_group.origin, FurnitureState.find(_map(), _group.support_uid))
	if target.valid:
		_put(target)
	else:
		refused.emit(ORIGIN_TAKEN)


func can_place() -> bool:
	return spot != null and spot.valid


## Coloca o objeto sob o mouse. Verdadeiro se o clique foi usado.
func try_place() -> bool:
	var item := held_item()
	if item == null or _player.controls_locked or _targeting.is_over_interface():
		return false
	_hold_selected()
	_aim()
	if spot == null:
		if not item.fits_map(_map()) and not _mover.has_target():
			refused.emit(WRONG_MAP)
			return true
		return false
	if not spot.valid:
		if _mover.has_target():
			return false
		refused.emit(spot.reason)
		return true
	_put(spot)
	return true


func _put(target: FurnitureSpot) -> void:
	var uid: String = _group.uid if _group != null else _inventory.bag.stack_at(_inventory.selected_index).ids.back()
	var riders := _riders.map(func(rider: Dictionary) -> Dictionary: return {"piece": rider.piece, "uid": rider.uid, "offset": rider.piece.place - _piece.place})
	if not FurnitureState.put(_map(), _piece, uid, target.place, target.support, _inventory.bag, riders):
		return
	for entry in target.entries:
		entry.global_position = target.entries[entry]
	_piece = null
	_riders.clear()
	_group = null
	_let_go()
	_sound.play()


func _aim() -> void:
	if _piece != null and _version != _piece_map.furniture_version:
		_version = _piece_map.furniture_version
		_layout = null
		_settling = SETTLE_FRAMES
	var active := _piece != null and _settling == 0 and not _player.controls_locked and not _targeting.is_over_interface()
	if not active:
		_show_spot(null)
		return
	if _layout == null:
		_layout = FurnitureLayout.new(_map(), _piece, _player, _group)
	else:
		_layout.follow(_player)
	_show_spot(_layout.spot_at(_targeting.pointer(), -_piece.footprint_at(Vector2.ZERO).get_center()))


func _hold_selected() -> void:
	var map := _map()
	var item := held_item()
	if item != null and (map == null or not item.fits_map(map)):
		item = null
	if _group != null and (map != _group.map or _group.uid not in _held_ids()):
		_let_go()
		_group = null
	if _piece != null and (_piece.item != item or _piece_map != map):
		_let_go()
	if _piece == null and item != null:
		_piece = item.create()
		_piece_map = map
		if _group != null:
			_take_group()
		elif item == _facing_item:
			_piece.set_facing(_facing)


func _held_ids() -> Array:
	var stack := _inventory.bag.stack_at(_inventory.selected_index)
	return stack.ids if stack != null else []


# Monta a prévia com o que estava em cima, se ainda estiver tudo na mochila.
func _take_group() -> void:
	_piece.set_facing(_group.facing)
	_facing = _group.facing
	_facing_item = _piece.item
	for data in _group.riders:
		if _inventory.bag.slot_of(data.uid) == -1:
			continue
		var rider: Movable = data.item.create()
		rider.set_facing(data.facing)
		rider.set_place(_piece.place + data.offset, _piece)
		_riders.append({"piece": rider, "uid": data.uid})


func _let_go() -> void:
	for rider in _riders:
		rider.piece.object().free()
	_riders.clear()
	if _piece != null:
		_piece.object().free()
	_piece = null
	_piece_map = null
	_layout = null
	_show_spot(null)
