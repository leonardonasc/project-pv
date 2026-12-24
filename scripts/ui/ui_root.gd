extends Control
class_name UiRoot
## Raiz de uma parte da interface: aplica o tamanho escolhido nas configurações a tudo
## o que está dentro dela. O tamanho acompanha o controle sem saltos, então fora de
## 100% um pixel da arte pode ocupar um número quebrado de pixels da tela.

## Pixels da interface por pixel da arte.
const ART_PIXEL := 3.0
const MARGIN := 12.0
## Mouse ao arrastar um item; o normal está nas configurações do projeto.
const HOLDING := preload("res://assets/ui/gui/sprout_lands/derived/cursor_hold.png")

@export var part := InterfaceSettings.Part.HUD
## Janelas centralizadas que encolhem se não couberem na tela, como o baú aberto.
@export var fitted: Array[Control]

static var _themes: Dictionary[int, Theme] = {}

var _fitting := false

@onready var _settings: InterfaceSettings = get_node("/root/GameSettings").interface


func _ready() -> void:
	for shape: Input.CursorShape in [Input.CURSOR_DRAG, Input.CURSOR_CAN_DROP]:
		Input.set_custom_mouse_cursor(HOLDING, shape, HOLDING.get_size() * 0.5)
	_settings.changed.connect(apply)
	get_viewport().size_changed.connect(apply)
	for window in fitted:
		window.resized.connect(_fit.bind(window))
	apply()


func _enter_tree() -> void:
	if is_node_ready():
		apply()


func apply() -> void:
	if not is_inside_tree():
		return
	var factor := _settings.scale(part)
	scale = Vector2.ONE * factor
	position = Vector2.ZERO
	size = get_viewport_rect().size / factor
	theme = _theme_for(factor)
	for window in fitted:
		_fit(window)


# As letras são desenhadas já no tamanho em que aparecem, em vez de esticadas. Cada tamanho é criado uma vez e guardado: descartar uma fonte que um texto ainda usa
# faz o motor acusar erro.
func _theme_for(factor: float) -> Theme:
	var oversampling := snappedf(maxf(get_viewport().get_final_transform().get_scale().x * factor, 0.1), 0.002)
	var key := roundi(oversampling * 500.0)
	if not _themes.has(key):
		var sharp := Theme.new()
		var font := ThemeDB.get_project_theme().default_font.duplicate() as FontFile
		font.oversampling = oversampling
		sharp.default_font = font
		_themes[key] = sharp
	return _themes[key]


func _fit(window: Control) -> void:
	# Trocar as letras muda o tamanho da janela, que chamaria esta função de novo.
	if _fitting:
		return
	_fitting = true
	var room := size - Vector2.ONE * MARGIN * 2.0
	var wanted := window.get_combined_minimum_size().max(Vector2.ONE)
	var factor := minf(minf(room.x / wanted.x, room.y / wanted.y), 1.0)
	window.theme = _theme_for(_settings.scale(part) * factor) if factor < 1.0 else null
	window.pivot_offset = window.size * 0.5
	window.scale = Vector2.ONE * factor
	_fitting = false
