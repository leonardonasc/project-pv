extends SettingsPage
class_name AudioPage
## Categoria Áudio: um controle por canal existente e a opção de silenciar.

var sliders: Dictionary[StringName, SteadySlider] = {}

var _values: Dictionary[StringName, Label] = {}

@onready var mute: CheckBox = %Mute
@onready var _rows: GridContainer = %Rows
@onready var _effect_preview: AudioStreamPlayer = %EffectPreview
@onready var _step_preview: AudioStreamPlayer = %StepPreview
@onready var _audio: AudioSettings = get_node("/root/GameSettings").audio


func _ready() -> void:
	for bus: StringName in _audio.channels():
		_add_row(bus)
	mute.toggled.connect(func(pressed: bool) -> void: _audio.muted = pressed)
	refresh()


func refresh() -> void:
	for bus in sliders:
		sliders[bus].set_value_no_signal(roundf(_audio.volume(bus) * 100.0))
		_show_value(bus)
	mute.set_pressed_no_signal(_audio.muted)


func restore_defaults() -> void:
	_audio.restore_defaults()
	refresh()


func _add_row(bus: StringName) -> void:
	var text := Label.new()
	text.name = bus + "Label"
	text.text = AudioSettings.LABELS[bus]
	_rows.add_child(text)
	var slider := SteadySlider.new()
	slider.name = bus
	slider.max_value = 100.0
	slider.step = 1.0
	slider.value_changed.connect(_on_value_changed.bind(bus))
	_rows.add_child(slider)
	sliders[bus] = slider
	var value := Label.new()
	value.name = bus + "Value"
	value.custom_minimum_size.x = 54
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_rows.add_child(value)
	_values[bus] = value


func _on_value_changed(value: float, bus: StringName) -> void:
	_audio.set_volume(bus, value / 100.0)
	_show_value(bus)
	# O jogo está parado: uma amostra deixa ouvir o novo volume.
	var preview := _step_preview if bus == AudioSettings.STEPS else _effect_preview
	if bus not in [AudioSettings.MUSIC, AudioSettings.WEATHER] and not preview.playing:
		preview.play()


func _show_value(bus: StringName) -> void:
	_values[bus].text = "%d%%" % roundi(sliders[bus].value)
