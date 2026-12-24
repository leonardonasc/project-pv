extends CanvasLayer
class_name ScreenTransition
## Quadrado que gira e cresce até cobrir a tela, e depois encolhe para revelá-la.

const FADE := 0.3

@export var color := Color.BLACK
@export_range(0.0, 3.0, 0.05, "suffix:s") var cover_duration := 0.5
@export_range(0.0, 3.0, 0.05, "suffix:s") var reveal_duration := 0.5
## Tempo com a tela coberta entre a troca de cena e a revelação.
@export_range(0.0, 1.0, 0.05, "suffix:s") var hold_duration := 0.1
## Voltas completas durante cada metade da animação.
@export_range(0.0, 4.0, 0.25) var turns := 0.5

## Tempo de um anúncio na tela coberta, sem contar o aparecer e o sumir.
@export_range(0.0, 5.0, 0.1, "suffix:s") var announcement_duration := 1.6

## 0 = invisível, 1 = tela coberta.
var progress := 0.0:
	set(value):
		progress = clampf(value, 0.0, 1.0)
		visible = progress > 0.0
		_update_square()

var _announced := false

@onready var _square: Polygon2D = $Square
@onready var _announcement: Control = $Announcement


func _ready() -> void:
	get_viewport().size_changed.connect(_update_square)
	progress = 0.0
	_announcement.hide()


func cover() -> void:
	await _animate(1.0, cover_duration, Tween.EASE_IN)


## Texto grande no meio da tela coberta, mostrado antes da próxima revelação.
func announce(title: String, subtitle := "") -> void:
	(%AnnouncementTitle as Label).text = title
	(%AnnouncementSubtitle as Label).text = subtitle
	_announced = true


func reveal() -> void:
	if _announced:
		_announced = false
		await _show_announcement()
	if hold_duration > 0.0 and reveal_duration > 0.0:
		await get_tree().create_timer(hold_duration).timeout
	await _animate(0.0, reveal_duration, Tween.EASE_OUT)


func _show_announcement() -> void:
	if announcement_duration <= 0.0:
		return
	_announcement.modulate.a = 0.0
	_announcement.show()
	var tween := create_tween()
	tween.tween_property(_announcement, "modulate:a", 1.0, FADE)
	tween.tween_interval(announcement_duration)
	tween.tween_property(_announcement, "modulate:a", 0.0, FADE)
	await tween.finished
	_announcement.hide()


func _animate(target: float, duration: float, easing: Tween.EaseType) -> void:
	if duration <= 0.0:
		progress = target
		return
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(easing)
	tween.tween_property(self, "progress", target, duration)
	await tween.finished


func _update_square() -> void:
	if not is_node_ready():
		return
	var view := get_viewport().get_visible_rect().size
	# Um quadrado com lado igual à diagonal da tela a cobre em qualquer ângulo.
	var half := (view.length() + 2.0) * 0.5 * progress
	_square.color = color
	_square.position = view * 0.5
	_square.rotation = progress * turns * TAU
	_square.polygon = PackedVector2Array([Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half)])
