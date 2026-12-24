extends Node
class_name Weather
## O tempo que faz agora. Cada dia sorteia, pelas chances da estação, no máximo um
## período de chuva, tempestade ou neve. O sorteio depende só da partida e do dia, então
## não muda ao reabrir o jogo. Não afeta plantas nem personagens.

signal changed(kind: Kind)

enum Kind { CLEAR, RAIN, STORM, SNOW }

const NAMES := { Kind.CLEAR: "Limpo", Kind.RAIN: "Chuva", Kind.STORM: "Tempestade", Kind.SNOW: "Neve" }
const AUTOMATIC := -1

@export var clock: GameClock
## Duração de um período, em horas.
@export var shortest_hours := 3.0
@export var longest_hours := 9.0
## Cor que cada tempo soma à luz do dia.
@export var tints: Dictionary[Kind, Color] = { Kind.CLEAR: Color.WHITE, Kind.RAIN: Color(0.78, 0.82, 0.92), Kind.STORM: Color(0.6, 0.64, 0.8), Kind.SNOW: Color(0.92, 0.95, 1.0) }

var kind := Kind.CLEAR
## Tempo escolhido nos cheats, ou AUTOMATIC.
var forced := AUTOMATIC

var _seed := 0


func _ready() -> void:
	clock.time_changed.connect(_update.unbind(1))


func force(value: int) -> void:
	forced = value
	_update()


func save_state() -> int:
	return _seed


## Sem valor salvo, a partida ganha um sorteio novo.
func load_state(state: Variant) -> void:
	_seed = int(state) if state is float or state is int else randi_range(1, 0x7fffffff)
	forced = AUTOMATIC
	_update()


## O período do dia: {"kind", "from", "to"} em minutos, ou vazio com o dia todo limpo.
## O primeiro dia da partida é sempre limpo.
func spell_of(day: int, season: SeasonData) -> Dictionary:
	if day <= 1:
		return {}
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([_seed, day])
	var roll := rng.randf()
	for option: Array in [[Kind.RAIN, season.rain_chance], [Kind.STORM, season.storm_chance], [Kind.SNOW, season.snow_chance]]:
		if roll < option[1]:
			var length := rng.randf_range(shortest_hours, longest_hours) * 60.0
			var from := rng.randf_range(clock.settings.day_start(), clock.settings.day_end() - length)
			return {"kind": option[0], "from": from, "to": from + length}
		roll -= option[1]
	return {}


func tint() -> Color:
	return tints.get(kind, Color.WHITE)


func _update() -> void:
	var spell := spell_of(clock.day, clock.season())
	var now := Kind.CLEAR
	if forced != AUTOMATIC:
		now = forced as Kind
	elif not spell.is_empty() and clock.minutes >= spell.from and clock.minutes < spell.to:
		now = spell.kind
	if now != kind:
		kind = now
		changed.emit(kind)
