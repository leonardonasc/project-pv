extends Control
class_name EnergyBar
## Barra vertical de uma reserva do jogador (vida, stamina ou água), com o símbolo em cima.
## Só aparece enquanto importa: quando `needed`, logo depois de mudar, ou abaixo de
## `shows_below`. O lugar dela é fixo, então entrar e sair não mexe nas outras.

const PIXEL := 3.0
const REFUSED := Color("fa6a0a")
## Altura do símbolo e o vão até a barra, em pixels da arte.
const SYMBOL_ROOM := 10.0
## Pontas e moldura da barra, em pixels da arte. A de baixo tem a sombra.
const CAP := 4.0
const FRAME_SIDE := 2.0
const FRAME_BOTTOM := 3.0
## Quanto tempo fica na tela depois de uma mudança.
const LINGER := 3.0
const FADE_TIME := 0.25
const SLIDE := 9.0

@export var frame: Texture2D
@export var symbol: Texture2D
@export var color := Color.WHITE
@export var label := ""
## Aparece sempre que a reserva estiver abaixo desta parte do máximo.
@export_range(0.0, 1.0, 0.05) var shows_below := 1.0

var ratio := 1.0
## Pedido de quem sabe quando a reserva está em uso.
var needed := false

var _vital: PlayerVital
var _recent := 0.0
var _presence := 0.0
var _flashing := false

@onready var _rest := position


func _ready() -> void:
	hide()


func watch(vital: PlayerVital) -> void:
	_vital = vital
	vital.changed.connect(_on_changed)
	_show(vital.current, vital.maximum)


func is_relevant() -> bool:
	return _vital != null and (needed or _recent > 0.0 or ratio < shows_below)


func flash() -> void:
	_recent = LINGER
	if _flashing:
		return
	_flashing = true
	for _i in 3:
		self_modulate = REFUSED
		await get_tree().create_timer(0.08).timeout
		self_modulate = Color.WHITE
		await get_tree().create_timer(0.08).timeout
	_flashing = false


func _process(delta: float) -> void:
	_recent = maxf(_recent - delta, 0.0)
	_presence = move_toward(_presence, 1.0 if is_relevant() else 0.0, delta / FADE_TIME)
	visible = _presence > 0.0
	modulate.a = _presence
	position = _rest + Vector2(0, (1.0 - _presence) * SLIDE)


func _on_changed(current: float, maximum: float) -> void:
	_recent = LINGER
	_show(current, maximum)


func _show(current: float, maximum: float) -> void:
	ratio = clampf(current / maxf(maximum, 1.0), 0.0, 1.0)
	set_meta(HintTooltip.META, "%s: %d de %d" % [label, ceili(current), ceili(maximum)])
	queue_redraw()


func _draw() -> void:
	var icon := symbol.get_size() * PIXEL
	draw_texture_rect(symbol, Rect2(Vector2(_centered(icon.x), (SYMBOL_ROOM - 1.0) * PIXEL - icon.y), icon), false)
	var across := frame.get_size()
	var bar := Rect2(_centered(across.x * PIXEL), SYMBOL_ROOM * PIXEL, across.x * PIXEL, size.y - SYMBOL_ROOM * PIXEL)
	var cap := CAP * PIXEL
	# A moldura só estica no meio.
	for part: Array in [[0.0, cap, 0.0, CAP], [cap, bar.size.y - cap * 2.0, CAP, across.y - CAP * 2.0], [bar.size.y - cap, cap, across.y - CAP, CAP]]:
		draw_texture_rect_region(frame, Rect2(bar.position + Vector2(0, part[0]), Vector2(bar.size.x, part[1])), Rect2(0, part[2], across.x, part[3]))
	if ratio <= 0.0:
		return
	var room := bar.size.y - (FRAME_SIDE + FRAME_BOTTOM) * PIXEL
	var height := maxf(snappedf(room * ratio, PIXEL), PIXEL)
	var fill := Rect2(bar.position.x + FRAME_SIDE * PIXEL, bar.end.y - FRAME_BOTTOM * PIXEL - height, bar.size.x - FRAME_SIDE * 2.0 * PIXEL, height)
	draw_rect(fill, color)
	draw_rect(Rect2(fill.position, Vector2(PIXEL, height)), color.lightened(0.35))


# Alinhado aos pixels da arte.
func _centered(width: float) -> float:
	return floorf((size.x - width) * 0.5 / PIXEL) * PIXEL
