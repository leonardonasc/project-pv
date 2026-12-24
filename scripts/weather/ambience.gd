extends Node
class_name Ambience
## Som de fundo: dia ou noite, e o do tempo que faz. Cada som é um arquivo em FOLDER com
## o nome de SOUNDS, em ogg, mp3 ou wav; um que não exista fica em silêncio.

const FOLDER := "res://assets/audio/ambience/"
const SOUNDS := { &"day": &"Music", &"night": &"Music", &"rain": &"Weather", &"snow": &"Weather", &"thunder": &"Weather" }
## Os arquivos têm volumes bem diferentes; estes decibéis os aproximam.
const GAINS := { &"day": 8.0, &"night": 14.0, &"rain": -4.0, &"snow": 10.0, &"thunder": -8.0 }
const SILENCE := -60.0
## Decibéis a menos para o que vem de fora, dentro de uma construção.
const INDOORS := -12.0
const FADE := 24.0

@export var clock: GameClock
@export var weather: Weather
@export var view: WeatherView

var players: Dictionary[StringName, AudioStreamPlayer] = {}


func _ready() -> void:
	for id: StringName in SOUNDS:
		var stream := find_stream(id)
		if stream == null:
			continue
		if id != &"thunder":
			if stream is AudioStreamWAV:
				(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
				(stream as AudioStreamWAV).loop_end = int(stream.get_length() * (stream as AudioStreamWAV).mix_rate)
			else:
				stream.set("loop", true)
		var player := AudioStreamPlayer.new()
		player.name = String(id).capitalize()
		player.stream = stream
		player.bus = SOUNDS[id]
		player.volume_db = SILENCE
		add_child(player)
		players[id] = player
	view.lightning.connect(_on_lightning)


static func find_stream(id: StringName) -> AudioStream:
	for extension: String in ["ogg", "mp3", "wav"]:
		var path := "%s%s.%s" % [FOLDER, id, extension]
		if ResourceLoader.exists(path):
			return load(path) as AudioStream
	return null


## Quais sons se ouvem agora. Fora de uma partida, nenhum.
func audible() -> Array[StringName]:
	var heard: Array[StringName] = []
	if get_tree().current_scene is WorldMap:
		var period := clock.settings.period_at(int(clock.minutes))
		heard.append(&"night" if period == CalendarSettings.Period.NIGHT else &"day")
		match weather.kind:
			Weather.Kind.RAIN, Weather.Kind.STORM:
				heard.append(&"rain")
			Weather.Kind.SNOW:
				heard.append(&"snow")
	return heard


func _process(delta: float) -> void:
	var heard := audible()
	for id in players:
		var player := players[id]
		var wanted := SILENCE
		if id == &"thunder":
			# Um trovão termina sozinho, mas não continua depois da tempestade.
			if weather.kind == Weather.Kind.STORM and not heard.is_empty():
				continue
		elif id in heard:
			wanted = GAINS[id] + (0.0 if SOUNDS[id] == &"Music" or view.is_outside() else INDOORS)
			if not player.playing:
				player.play()
		player.volume_db = move_toward(player.volume_db, wanted, FADE * delta)
		if player.playing and player.volume_db <= SILENCE:
			player.stop()


func _on_lightning(delay: float) -> void:
	if not players.has(&"thunder"):
		return
	await get_tree().create_timer(delay).timeout
	if weather.kind == Weather.Kind.STORM and get_tree().current_scene is WorldMap:
		players[&"thunder"].volume_db = GAINS[&"thunder"] + (0.0 if view.is_outside() else INDOORS)
		players[&"thunder"].play()
