extends CanvasModulate
class_name Daylight
## Tinge o cenário conforme a hora. A interface fica em outra camada e não muda.

## Cor por hora do dia: posição 0 é 00:00 e posição 1 é 24:00.
@export var colors: Gradient
@export var clock: GameClock
@export var weather: Weather


func _process(_delta: float) -> void:
	var map := get_tree().current_scene as WorldMap
	var strength := map.daylight_strength if map != null else 0.0
	color = Color.WHITE.lerp(colors.sample(clock.minutes / 1440.0) * weather.tint(), strength)
