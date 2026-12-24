extends Node
## A partida: começo, encerramento do dia e salvamento. É o único lugar que passa
## de um dia para o outro.

const WINDOW_PAUSE := &"window"
const TITLE_SCENE := "res://scenes/main.tscn"
const DEFAULT_APPEARANCE := "res://resources/player/tiny_farm_visual_profile.tres"
const CHANGE_PAUSE := &"map_change"
## Cópia do save feita antes de dar identidade aos objetos.
const OLD_COPY := ".antes_das_identidades.json"

@export_file("*.tscn") var home_scene := "res://scenes/levels/farmhouse_interior.tscn"
@export var wake_entry := &"wake_up"
@export var item_catalog: ItemCatalog
## Dado uma vez a cada partida, no baú de casa.
@export var map_item: ItemData
@export var save_path := "user://save_1.json"

## Falso ao abrir um mapa direto pelo editor ou nos testes: assim um teste nunca
## escreve por cima do save do jogador.
var saving_enabled := false

## Um arquivo por espaço do menu principal. Os testes usam outro.
var slot_pattern := "user://save_%d.json"

var _ending_day := false

@onready var clock: GameClock = $Clock
@onready var wallet: Wallet = $Wallet
@onready var shops: ShopLedger = $Shops
@onready var weather: Weather = $Weather
@onready var season_look: SeasonLook = $SeasonLook
@onready var _worlds: Node = get_node("/root/WorldManager")


func _ready() -> void:
	clock.day_time_over.connect(_on_day_time_over)
	_worlds.map_change_started.connect(clock.set_paused.bind(CHANGE_PAUSE, true))
	_worlds.map_change_finished.connect(clock.set_paused.bind(CHANGE_PAUSE, false))


func slot_path(slot: int) -> String:
	return slot_pattern % slot


## O que mostrar de um espaço de save, ou vazio se não houver partida nele.
func summary_of(slot: int) -> Dictionary:
	var data := SaveFile.new(slot_path(slot)).peek()
	if data.is_empty():
		return {}
	var saved_player: Dictionary = data.get("player", {})
	var calendar := clock.settings
	var day := maxi(int(data.get("clock", {}).get("day", 1)), 1) - 1
	@warning_ignore("integer_division")
	var season := calendar.seasons[day / calendar.days_per_season % calendar.seasons.size()]
	var saved_name := str(saved_player.get("name", ""))
	var money := int(data.get("money", wallet.currency.initial_balance))
	return {
		"name": saved_name if not saved_name.is_empty() else "Partida %d" % slot,
		"date": "%s, dia %d" % [season.display_name, day % calendar.days_per_season + 1],
		"money": "%d %s" % [money, wallet.currency.singular if money == 1 else wallet.currency.plural],
		"profile": load(DEFAULT_APPEARANCE),
	}


## Abre um espaço de save. Uma partida nova recebe um nome e já é gravada.
func begin_slot(slot: int, new_name := "") -> void:
	save_path = slot_path(slot)
	begin()
	if new_name.is_empty():
		return
	var player := (get_tree().current_scene as WorldMap).find_player()
	player.display_name = new_name
	if SaveFile.new(save_path).write(_capture(player)) != OK:
		_notify(player, "Não foi possível salvar o progresso.")


func delete_slot(slot: int) -> void:
	SaveFile.new(slot_path(slot)).delete()


## Volta ao menu principal sem salvar: o progresso é gravado ao dormir.
func return_to_title() -> void:
	saving_enabled = false
	weather.force(Weather.AUTOMATIC)
	get_tree().change_scene_to_file(TITLE_SCENE)


## Começa a partida em casa, com o progresso salvo ou do início.
func begin() -> void:
	var saved := SaveFile.new(save_path).read()
	var data: Dictionary = saved.data
	saving_enabled = true
	clock.set_paused(TitleMenu.PAUSE, false)
	clock.load_state(data.get("clock", {"day": 1}))
	wallet.load_state(data.get("money"))
	shops.load_state(data.get("shops", {}))
	weather.load_state(data.get("weather"))
	_worlds.map_states = data.get("maps", {})
	_settle_objects(_worlds.map_states, data.get("player", {}).get("bag", []))
	var player: PlayerController = _worlds.open_first_map(home_scene, wake_entry, _appearance(data.get("player", {})))
	if data.has("player"):
		_restore_player(player, data.player)
	_give_test_items(player)
	_give_map(player)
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
	elif saving_enabled:
		_notify(player, "Progresso salvo")


# Roda com a tela coberta, depois que o mapa atual guardou seu estado e antes de
# o próximo ser montado: todos os mapas são só dados neste momento.
func _turn_day(player: PlayerController) -> Error:
	var season := clock.season().id
	for state: Dictionary in _worlds.map_states.values():
		WorldMap.pass_day(state, season)
	for vital: String in ["Health", "Energy"]:
		(player.get_node(vital) as PlayerVital).restore()
	clock.start_next_day()
	(_worlds.screen_transition as ScreenTransition).announce("Dia %d" % clock.day_of_season(), clock.season().display_name)
	return SaveFile.new(save_path).write(_capture(player)) if saving_enabled else OK


func _capture(player: PlayerController) -> Dictionary:
	var inventory := player.get_node("Inventory") as PlayerInventory
	return {
		"clock": clock.save_state(),
		"money": wallet.save_state(),
		"shops": shops.save_state(),
		"weather": weather.save_state(),
		"player": {
			"name": player.display_name,
			"appearance": player.visual_profile.resource_path,
			"bag": inventory.bag.to_data(),
			"selected": inventory.selected_index,
			"energy": (player.get_node("Energy") as PlayerEnergy).current,
			"health": (player.get_node("Health") as PlayerVital).current,
		},
		"maps": _worlds.map_states,
	}


func _restore_player(player: PlayerController, data: Dictionary) -> void:
	var inventory := player.get_node("Inventory") as PlayerInventory
	inventory.bag.load_data(data.get("bag", []), item_catalog)
	inventory.select(int(data.get("selected", 0)))
	var energy := player.get_node("Energy") as PlayerEnergy
	energy.set_current(float(data.get("energy", energy.maximum)))
	var health := player.get_node("Health") as PlayerVital
	health.set_current(float(data.get("health", health.maximum)))
	player.display_name = str(data.get("name", ""))


# Garante que cada objeto do save está em um só lugar. Um save de antes das identidades
# é copiado antes de ser corrigido.
func _settle_objects(maps: Dictionary, bag: Array) -> void:
	if ObjectIds.needs_adoption(maps, bag, item_catalog):
		var copy := save_path.get_basename() + OLD_COPY
		if FileAccess.file_exists(save_path) and not FileAccess.file_exists(copy):
			DirAccess.copy_absolute(save_path, copy)
		var home := (load(home_scene) as PackedScene).instantiate() as WorldMap
		var removed := ObjectIds.adopt(maps, bag, home, item_catalog)
		home.free()
		if removed > 0:
			push_warning("Save antigo: %d objetos duplicados retirados." % removed)
	ObjectIds.clean(maps, bag)


# Itens de teste, só em builds de debug: quem já os tem na mochila ou em um baú não
# recebe outro.
func _give_test_items(player: PlayerController) -> void:
	var bag := (player.get_node("Inventory") as PlayerInventory).bag
	for item in DebugSettings.current().test_items_to_give():
		if bag.count_of(item.id) == 0 and not _is_stored(item.id):
			bag.add(item, 1)


# Quem ainda não tem o mapa, em lugar nenhum, o encontra no baú de casa.
func _give_map(player: PlayerController) -> void:
	var home := get_tree().current_scene as WorldMap
	var everything := JSON.stringify([_capture(player), home.capture_state()])
	if map_item == null or everything.contains("\"%s\"" % map_item.id):
		return
	for chest: StorageChest in home.find_children("*", "StorageChest", true, false):
		if chest.contents.add(map_item, 1) == 0:
			return
	(player.get_node("Inventory") as PlayerInventory).bag.add(map_item, 1)


func _is_stored(id: StringName) -> bool:
	for state: Dictionary in _worlds.map_states.values():
		for chest: Array in state.get("chests", {}).values():
			if chest.any(func(entry: Variant) -> bool: return entry is Dictionary and entry.get("id") == String(id)):
				return true
	return false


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
