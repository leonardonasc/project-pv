extends RefCounted
class_name AudioSettings
## Volumes do jogo. Cada canal é um bus de áudio do Godot; um canal cujo bus não
## existe fica de fora.

signal changed

const SECTION := "audio"
const MUTED_KEY := "muted"
const MASTER := &"Master"
const MUSIC := &"Music"
const EFFECTS := &"SFX"
const STEPS := &"Footsteps"
const WEATHER := &"Weather"
const LABELS := { MASTER: "Volume geral", MUSIC: "Som de fundo", WEATHER: "Clima", EFFECTS: "Efeitos sonoros", STEPS: "Passos" }
## De 0 a 1. Efeitos e passos em 100% são o volume original das gravações, alto
## demais para uso contínuo.
const DEFAULTS := { MASTER: 0.8, MUSIC: 0.6, WEATHER: 0.6, EFFECTS: 0.5, STEPS: 0.4 }

var muted := false:
	set(value):
		if muted != value:
			muted = value
			_update()

var _volumes: Dictionary = DEFAULTS.duplicate()


func channels() -> Array:
	return DEFAULTS.keys().filter(func(bus: StringName) -> bool: return AudioServer.get_bus_index(bus) != -1)


func volume(bus: StringName) -> float:
	return _volumes[bus]


func set_volume(bus: StringName, value: float) -> void:
	value = clampf(value, 0.0, 1.0)
	if _volumes[bus] != value:
		_volumes[bus] = value
		_update()


func restore_defaults() -> void:
	_volumes = DEFAULTS.duplicate()
	muted = false
	_update()


func apply() -> void:
	for bus: StringName in channels():
		var index := AudioServer.get_bus_index(bus)
		var value: float = _volumes[bus]
		AudioServer.set_bus_mute(index, value <= 0.0 or (bus == MASTER and muted))
		if value > 0.0:
			AudioServer.set_bus_volume_db(index, linear_to_db(value))


func write(file: ConfigFile) -> void:
	for bus: StringName in _volumes:
		file.set_value(SECTION, bus, _volumes[bus])
	file.set_value(SECTION, MUTED_KEY, muted)


## Valores ausentes ou inválidos voltam ao padrão.
func read(file: ConfigFile) -> void:
	for bus: StringName in DEFAULTS:
		var value: Variant = file.get_value(SECTION, bus, DEFAULTS[bus])
		var valid: bool = (value is float or value is int) and is_finite(value)
		_volumes[bus] = clampf(value, 0.0, 1.0) if valid else DEFAULTS[bus]
	var saved_mute: Variant = file.get_value(SECTION, MUTED_KEY, false)
	muted = saved_mute if saved_mute is bool else false
	apply()


func _update() -> void:
	apply()
	changed.emit()
