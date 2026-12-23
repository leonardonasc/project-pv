extends PanelContainer
class_name StatusPanel
## Estação, dia, hora e energia no canto da tela.

@onready var _date: Label = %Date
@onready var _time: Label = %Time
@onready var _energy_bar: EnergyBar = %EnergyBar
@onready var _clock: GameClock = get_node("/root/GameSession").clock


func _ready() -> void:
	_clock.time_changed.connect(_show_time)
	_clock.day_changed.connect(_show_date.unbind(1))
	var energy := owner.get_parent().get_node("Energy") as PlayerEnergy
	energy.changed.connect(_energy_bar.show_energy)
	_energy_bar.show_energy(energy.current, energy.maximum)
	_show_time(int(_clock.minutes))


func shake_energy() -> void:
	_energy_bar.flash()


func _show_date() -> void:
	_date.text = "%s, dia %d" % [_clock.season().display_name, _clock.day_of_season()]


# De dez em dez minutos, para o número não distrair.
func _show_time(minutes: int) -> void:
	_show_date()
	@warning_ignore("integer_division")
	_time.text = "%02d:%02d" % [minutes / 60 % 24, minutes % 60 / 10 * 10]
