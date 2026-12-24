extends SettingsPage
class_name CheatsPage
## Categoria Cheats, para testar o jogo. Só existe em builds de debug. Nada daqui é
## preferência: a velocidade e o clima voltam ao normal ao abrir outra partida. A
## estação e a hora mudam o calendário da partida.

const AUTOMATIC := "Automático"

var speed: SteadySlider
var hour: SteadySlider
var health: SteadySlider

var _labels: Dictionary[SteadySlider, Label] = {}
var weathers: ChoicePicker
var seasons: ChoicePicker

@onready var _rows: GridContainer = %CheatRows
@onready var _player: PlayerController = owner.owner.get_parent()
@onready var _session: Node = get_node("/root/GameSession")


func _ready() -> void:
	var calendar := _clock().settings
	speed = _slider("Velocidade", 0, 100, func(value: float) -> void: _player.speed_cheat = value)
	hour = _slider("Hora", calendar.day_start() / 60.0, calendar.day_end() / 60.0 - 0.5, _set_hour, 0.5)
	health = _slider("Vida", 0, 100, func(value: float) -> void: _vital("Health").set_current(value))
	seasons = _choices("Estação", calendar.seasons.map(func(season: SeasonData) -> String: return season.display_name), func(index: int) -> void: _clock().set_season(index))
	weathers = _choices("Clima", [AUTOMATIC] + Weather.NAMES.values(), func(index: int) -> void: (_session.weather as Weather).force(index - 1))


func is_available() -> bool:
	return OS.is_debug_build()


func refresh() -> void:
	speed.set_value_no_signal(_player.speed_cheat)
	hour.set_value_no_signal(_clock().minutes / 60.0)
	health.set_value_no_signal(_vital("Health").current)
	seasons.select(_clock().settings.seasons.find(_clock().season()))
	weathers.select((_session.weather as Weather).forced + 1)
	_show_values()


func restore_defaults() -> void:
	_player.speed_cheat = 0.0
	_vital("Health").restore()
	(_session.weather as Weather).force(Weather.AUTOMATIC)
	refresh()


func _set_hour(value: float) -> void:
	_clock().set_time(value * 60.0)


func _clock() -> GameClock:
	return _session.clock


func _vital(id: String) -> PlayerVital:
	return _player.get_node(id)


func _slider(text: String, lowest: float, highest: float, chosen: Callable, step := 1.0) -> SteadySlider:
	var row := add_slider_row(_rows, text, lowest, highest, step)
	_labels[row.slider] = row.value
	(row.slider as SteadySlider).value_changed.connect(func(value: float) -> void:
		chosen.call(value)
		_show_values())
	return row.slider


func _show_values() -> void:
	_labels[speed].text = "%d" % roundi(speed.value)
	_labels[hour].text = "%02d:%02d" % [int(hour.value), int(fmod(hour.value, 1.0) * 60.0)]
	_labels[health].text = "%d" % roundi(health.value)


func _choices(text: String, names: Array, chosen: Callable) -> ChoicePicker:
	var label := Label.new()
	label.text = text
	_rows.add_child(label)
	var picker := ChoicePicker.new(176.0)
	picker.setup(names)
	picker.chosen.connect(chosen)
	_rows.add_child(picker)
	_rows.add_child(Control.new())
	return picker
