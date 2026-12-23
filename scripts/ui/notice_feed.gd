extends Control
class_name NoticeFeed
## Mensagens curtas: avisos acima da hotbar, itens recebidos no canto e a ação
## disponível na tecla de interação.

const NOTICE_TIME := 2.5
const PICKUP_TIME := 2.0
const MAX_PICKUPS := 4

@onready var _notice: Label = %Notice
@onready var _prompt: Control = %Prompt
@onready var _prompt_text: Label = %PromptText
@onready var _pickups: VBoxContainer = %Pickups

var _notice_tween: Tween


func _ready() -> void:
	_notice.modulate.a = 0.0
	show_prompt("")


func notify(text: String) -> void:
	_notice.text = text
	_notice_tween = _fade(_notice, NOTICE_TIME, _notice_tween)


func show_prompt(text: String) -> void:
	_prompt.visible = not text.is_empty()
	_prompt_text.text = text


func show_pickup(item: ItemData, quantity: int) -> void:
	# O mesmo item em sequência soma na linha que já está na tela.
	for line in _pickups.get_children():
		if line.get_meta("item") == item.id and not line.is_queued_for_deletion():
			quantity += line.get_meta("quantity")
			_pickups.remove_child(line)
			line.queue_free()
			break
	while _pickups.get_child_count() >= MAX_PICKUPS:
		var oldest := _pickups.get_child(0)
		_pickups.remove_child(oldest)
		oldest.queue_free()
	var line := HBoxContainer.new()
	line.set_meta("item", item.id)
	line.set_meta("quantity", quantity)
	var icon := TextureRect.new()
	icon.texture = item.icon
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.custom_minimum_size = Vector2.ONE * 32
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	line.add_child(icon)
	var text := Label.new()
	text.text = "+%d %s" % [quantity, item.display_name]
	text.theme_type_variation = &"NoticeLabel"
	line.add_child(text)
	_pickups.add_child(line)
	_fade(line, PICKUP_TIME).tween_callback(line.queue_free)


func _fade(target: Control, time: float, previous: Tween = null) -> Tween:
	if previous != null:
		previous.kill()
	target.modulate.a = 1.0
	var tween := target.create_tween()
	tween.tween_interval(time)
	tween.tween_property(target, "modulate:a", 0.0, 0.4)
	return tween
