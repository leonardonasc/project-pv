extends Node
## A partida: começo, encerramento do dia e salvamento. É o único lugar que passa
## de um dia para o outro.

const WINDOW_PAUSE := &"window"
const CHANGE_PAUSE := &"map_change"

@export_file("*.tscn") var home_scene := "res://scenes/levels/farmhouse_interior.tscn"
@export var wake_entry := &"wake_up"
@export var item_catalog: ItemCatalog
@export var save_path := "user://save_1.json"

## Falso ao abrir um mapa direto pelo editor ou nos testes: assim um teste nunca
## escreve por cima do save do jogador.
var saving_enabled := false

var _ending_day := false

@onready var clock: GameClock = $Clock
@onready var _worlds: Node = get_node("/root/WorldManager")


func _ready() -> void:
	clock.day_time_over.connect(_on_day_time_over)
	_worlds.map_change_started.connect(clock.set_paused.bind(CHANGE_PAUSE, true))
	_worlds.map_change_finished.connect(clock.set_paused.bind(CHANGE_PAUSE, false))


## Começa a partida em casa, com o progresso salvo ou do início.
func begin() -> void:
	var saved := SaveFile.new(save_path).read()
	var data: Dictionary = saved.data
	saving_enabled = true
	clock.load_state(data.get("clock", {"day": 1}))
	_worlds.map_states = data.get("maps", {})
	var player: PlayerController = _worlds.open_first_map(home_scene, wake_entry, _appearance(data.get("player", {})))
	if data.has("player"):
		_restore_player(player, data.player)
	match saved.result:
		SaveFile.Result.RECOVERED:
			_notify(player, "O save estava danificado. A cópia anterior foi carregada.")
		SaveFile.Result.INVALID:
			_notify(player, "O save não pôde ser lido e foi guardado à parte. Novo jogo iniciado.")


func is_ending_day() -> bool:
	return _ending_day


## Dorme e acorda em casa no dia seguinte. Pedidos repetidos são ignorados.
func end_day(player: PlayerController) -> void:
	if _ending_day or player == null or _worlds.is_changing_map():
		return
	_ending_day = true
	var outcome := {"saved": OK}
	await _worlds.request_map_change(home_scene, wake_entry, player, func() -> void: outcome.saved = _turn_day(player))
	_ending_day = false
	if outcome.saved != OK:
		_notify(player, "Não foi possível salvar o progresso (erro %d)." % outcome.saved)
	else:
		_notify(player, "%s, dia %d%s" % [clock.season().display_name, clock.day_of_season(), " • Progresso salvo" if saving_enabled else ""])


# Roda com a tela coberta, depois que o mapa atual guardou seu estado e antes de
# o próximo ser montado: todos os mapas são só dados neste momento.
func _turn_day(player: PlayerController) -> Error:
	var season := clock.season().id
	for state: Dictionary in _worlds.map_states.values():
		FarmField.pass_day(state.get("field", {}), season)
	(player.get_node("Energy") as PlayerEnergy).restore()
	clock.start_next_day()
	return SaveFile.new(save_path).write(_capture(player)) if saving_enabled else OK


func _capture(player: PlayerController) -> Dictionary:
	var inventory := player.get_node("Inventory") as PlayerInventory
	return {
		"clock": clock.save_state(),
		"player": {
			"appearance": player.visual_profile.resource_path,
			"bag": inventory.bag.to_data(),
			"selected": inventory.selected_index,
			"energy": (player.get_node("Energy") as PlayerEnergy).current,
		},
		"maps": _worlds.map_states,
	}


func _restore_player(player: PlayerController, data: Dictionary) -> void:
	var inventory := player.get_node("Inventory") as PlayerInventory
	inventory.bag.load_data(data.get("bag", []), item_catalog)
	inventory.select(int(data.get("selected", 0)))
	var energy := player.get_node("Energy") as PlayerEnergy
	energy.set_current(float(data.get("energy", energy.maximum)))


func _appearance(data: Dictionary) -> PlayerVisualProfile:
	var path := String(data.get("appearance", ""))
	if not path.begins_with("res://resources/player/") or not ResourceLoader.exists(path):
		return null
	return load(path) as PlayerVisualProfile


func _notify(player: PlayerController, text: String) -> void:
	(player.get_node("Hud") as PlayerHud).feed.notify(text)


func _on_day_time_over() -> void:
	var map := get_tree().current_scene as WorldMap
	if map != null:
		end_day(map.find_player())
