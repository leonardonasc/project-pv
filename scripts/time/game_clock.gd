extends Node
class_name GameClock
## Hora, dia e estação. Só conta o tempo: quem encerra o dia é GameSession.

## Emitido a cada minuto do jogo.
signal time_changed(minutes: int)
signal day_changed(day: int)
signal season_changed(season: SeasonData)
## A hora de encerramento chegou. Emitido uma vez por dia.
signal day_time_over

@export var settings: CalendarSettings

## Dias desde o começo do jogo, a partir de 1.
var day := 1
## Minutos desde a meia-noite.
var minutes := 0.0

var _pauses: Dictionary = {}


func _ready() -> void:
	minutes = settings.day_start()


func _process(delta: float) -> void:
	advance(delta * settings.minutes_per_second())


## Avança o relógio em minutos do jogo, parando no fim do dia.
func advance(amount: float) -> void:
	if is_paused() or is_day_over():
		return
	var before := int(minutes)
	minutes = minf(minutes + amount, settings.day_end())
	if int(minutes) != before:
		time_changed.emit(int(minutes))
	if is_day_over():
		day_time_over.emit()


func is_day_over() -> bool:
	return minutes >= settings.day_end()


## Pausa em nome de um sistema. O tempo só volta quando todos soltarem a sua.
func set_paused(source: StringName, paused: bool) -> void:
	if paused:
		_pauses[source] = true
	else:
		_pauses.erase(source)


func is_paused() -> bool:
	return not _pauses.is_empty()


func start_next_day() -> void:
	var previous := season()
	day += 1
	minutes = settings.day_start()
	day_changed.emit(day)
	time_changed.emit(int(minutes))
	if season() != previous:
		season_changed.emit(season())


## Põe o relógio em uma hora do dia de hoje, sem encerrá-lo.
func set_time(value: float) -> void:
	minutes = clampf(value, settings.day_start(), settings.day_end() - 1.0)
	time_changed.emit(int(minutes))


## Vai para o mesmo dia de outra estação deste ano.
func set_season(index: int) -> void:
	var year := settings.days_per_season * settings.seasons.size()
	@warning_ignore("integer_division")
	day = (day - 1) / year * year + index * settings.days_per_season + day_of_season()
	day_changed.emit(day)
	time_changed.emit(int(minutes))
	season_changed.emit(season())


func season() -> SeasonData:
	@warning_ignore("integer_division")
	return settings.seasons[((day - 1) / settings.days_per_season) % settings.seasons.size()]


func day_of_season() -> int:
	return (day - 1) % settings.days_per_season + 1


func save_state() -> Dictionary:
	return {"day": day, "minutes": minutes}


func load_state(state: Dictionary) -> void:
	day = maxi(int(state.get("day", 1)), 1)
	minutes = clampf(float(state.get("minutes", settings.day_start())), settings.day_start(), settings.day_end())
	time_changed.emit(int(minutes))
