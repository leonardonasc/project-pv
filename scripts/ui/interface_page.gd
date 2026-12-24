extends SettingsPage
class_name InterfacePage
## Categoria Interface: o tamanho do que fica na tela durante o jogo e o dos menus,
## aplicados enquanto se arrasta.

const NAMES := { InterfaceSettings.Part.HUD: "Interface do jogo", InterfaceSettings.Part.MENU: "Menus e janelas" }

var sliders: Dictionary[int, SteadySlider] = {}
var values: Dictionary[int, Label] = {}

@onready var _rows: GridContainer = %ScaleRows
@onready var _interface: InterfaceSettings = get_node("/root/GameSettings").interface


func _ready() -> void:
	for part: int in NAMES:
		var row := add_slider_row(_rows, NAMES[part], InterfaceSettings.MIN_PERCENT, InterfaceSettings.MAX_PERCENT, InterfaceSettings.STEP_PERCENT)
		sliders[part] = row.slider
		values[part] = row.value
		sliders[part].value_changed.connect(func(value: float) -> void: _interface.set_percent(part, roundi(value)))
	_interface.changed.connect(refresh)
	refresh()


func refresh() -> void:
	for part in sliders:
		sliders[part].set_value_no_signal(_interface.percent(part))
		values[part].text = "%d%%" % _interface.percent(part)


func restore_defaults() -> void:
	_interface.restore_defaults()
