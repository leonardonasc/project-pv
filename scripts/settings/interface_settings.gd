extends RefCounted
class_name InterfaceSettings
## Tamanhos da interface: um para o que fica na tela durante o jogo e outro para os
## menus. Quem aplica é UiRoot; a câmera e o mundo não mudam.

signal changed

enum Part { HUD, MENU }

const SECTION := "interface"
const KEYS := { Part.HUD: "hud", Part.MENU: "menu" }
## Intervalo, passo e valores padrão dos controles, em porcentagem. Mude aqui.
const MIN_PERCENT := 50
const MAX_PERCENT := 150
const STEP_PERCENT := 1
const DEFAULTS := { Part.HUD: 80, Part.MENU: 100 }

var _percents: Dictionary = DEFAULTS.duplicate()


func percent(part: Part) -> int:
	return _percents[part]


func set_percent(part: Part, value: int) -> void:
	value = clampi(value, MIN_PERCENT, MAX_PERCENT)
	if _percents[part] != value:
		_percents[part] = value
		changed.emit()


## O mesmo tamanho como fator: 1.0 = 100%.
func scale(part: Part) -> float:
	return _percents[part] / 100.0


func restore_defaults() -> void:
	for part: Part in DEFAULTS:
		set_percent(part, DEFAULTS[part])


func write(file: ConfigFile) -> void:
	for part: Part in KEYS:
		file.set_value(SECTION, KEYS[part], _percents[part])


## Um valor ausente ou inválido volta ao padrão; fora do intervalo, vale o limite.
func read(file: ConfigFile) -> void:
	for part: Part in KEYS:
		var value: Variant = file.get_value(SECTION, KEYS[part], DEFAULTS[part])
		var valid: bool = (value is float or value is int) and is_finite(value)
		set_percent(part, roundi(clampf(value, MIN_PERCENT, MAX_PERCENT)) if valid else DEFAULTS[part])
