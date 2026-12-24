extends Control
class_name NoticeFeed
## Mensagens curtas: avisos acima da hotbar, itens recebidos no canto e a ação
## disponível no botão de interação.

const NOTICE_TIME := 2.5
const PICKUP_TIME := 3.0
const MAX_PICKUPS := 4
## Distância dos avisos até a borda de baixo, com e sem a hotbar.
const HOTBAR_ROOM := 110.0
const LOW_MARGIN := 12.0
## Dos itens recebidos até a borda e até o que estiver ao lado ou abaixo deles.
const PICKUP_MARGIN := 16.0
const PICKUP_GAP := 6.0
const PICKUP_ICON := 48.0
const POP_TIME := 0.18
## Parte da altura da tela que os itens recebidos podem ocupar.
const PICKUP_SHARE := 0.55
const COINS := &"coins"

@onready var _notice: Label = %Notice
@onready var _prompt: Control = %Prompt
@onready var _center: Control = $Center
@onready var _hint_line: HBoxContainer = %Hints
@onready var _pickups: VBoxContainer = %Pickups
@onready var _hotbar: Control = %Hotbar
@onready var _status: Control = %Status

var _notice_tween: Tween
# Quem oferece -> { ação do Input Map: texto }.
var _hints: Dictionary[StringName, Dictionary] = {}


func _ready() -> void:
	_notice.modulate.a = 0.0
	_prompt.hide()
	resized.connect(_place_pickups)


func notify(text: String) -> void:
	_notice.text = text
	_notice_tween = _fade(_notice, NOTICE_TIME, _notice_tween)
	_place_pickups()


## Ações disponíveis agora segundo um sistema: ação do Input Map -> texto. As de
## sistemas diferentes aparecem lado a lado; um dicionário vazio retira as suas.
func set_hints(source: StringName, hints: Dictionary) -> void:
	_hints[source] = hints
	for old in _hint_line.get_children():
		_hint_line.remove_child(old)
		old.queue_free()
	for offered: Dictionary in _hints.values():
		for action: StringName in offered:
			_hint_line.add_child(InputHint.create(action, offered[action]))
	_prompt.visible = _hint_line.get_child_count() > 0
	_prompt.reset_size()
	_place_pickups()


## Desce avisos e ações para a borda, no lugar da hotbar escondida.
func set_low(low: bool) -> void:
	var at := -LOW_MARGIN if low else -HOTBAR_ROOM
	_center.offset_top = at
	_center.offset_bottom = at
	_place_pickups()


## Texto oferecido para uma ação, ou vazio.
func hint_for(action: StringName) -> String:
	for offered: Dictionary in _hints.values():
		if offered.has(action):
			return offered[action]
	return ""


func show_pickup(item: ItemData, quantity: int) -> void:
	var icon := TextureRect.new()
	icon.texture = item.icon
	_announce(item.id, icon, quantity, func(_total: int) -> String: return item.display_name)


func show_coins(amount: int) -> void:
	var currency := (get_node("/root/GameSession").wallet as Wallet).currency
	var icon := CoinIcon.new()
	icon.show_currency(currency)
	_announce(COINS, icon, amount, func(total: int) -> String: return currency.singular if total == 1 else currency.plural)


# Um cartão com o símbolo, a quantidade e o nome. O mesmo item em sequência soma no cartão
# que já está na tela.
func _announce(id: StringName, icon: TextureRect, quantity: int, name_for: Callable) -> void:
	for card in _pickups.get_children():
		if card.get_meta("item") == id and not card.is_queued_for_deletion():
			quantity += card.get_meta("quantity")
			_drop_card(card)
			break
	var card := PanelContainer.new()
	card.theme_type_variation = &"TipPanel"
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	card.set_meta("item", id)
	card.set_meta("quantity", quantity)
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override("separation", 12)
	card.add_child(line)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.custom_minimum_size = Vector2.ONE * PICKUP_ICON
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	line.add_child(icon)
	var amount := Label.new()
	amount.text = "+%d" % quantity
	amount.theme_type_variation = &"HeaderLabel"
	line.add_child(amount)
	var text := Label.new()
	text.text = name_for.call(quantity)
	line.add_child(text)
	_pickups.add_child(card)
	# Na interface ampliada um nome comprido quebra a linha antes de chegar ao relógio.
	var excess := card.get_combined_minimum_size().x - (size.x - _status.size.x - PICKUP_MARGIN * 3.0)
	if excess > 0.0:
		text.custom_minimum_size.x = maxf(text.get_combined_minimum_size().x - excess, PICKUP_ICON)
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	while _pickups.get_child_count() > 1 and (_pickups.get_child_count() > MAX_PICKUPS or _pickups.get_combined_minimum_size().y > size.y * PICKUP_SHARE):
		_drop_card(_pickups.get_child(0))
	_place_pickups()
	card.pivot_offset = Vector2(0, card.get_combined_minimum_size().y)
	card.create_tween().tween_property(card, "scale", Vector2.ONE, POP_TIME).from(Vector2.ONE * 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_fade(card, PICKUP_TIME).tween_callback(card.queue_free)


func _drop_card(card: Node) -> void:
	_pickups.remove_child(card)
	card.queue_free()


# No canto, ao lado da hotbar e dos avisos; acima deles quando a largura não basta.
func _place_pickups() -> void:
	var wanted := _pickups.get_combined_minimum_size()
	var beside := 0.0
	if _hotbar.anchor_top == 1.0:
		beside = _hotbar.get_combined_minimum_size().x
	var center_height := -_center.offset_bottom
	for shown: Control in [_prompt, _notice]:
		if not shown.visible or shown.modulate.a == 0.0:
			continue
		if PICKUP_MARGIN + wanted.y > center_height:
			beside = maxf(beside, shown.get_combined_minimum_size().x)
		center_height += shown.get_combined_minimum_size().y + PICKUP_GAP
	var fits := PICKUP_MARGIN + wanted.x + PICKUP_GAP <= (size.x - beside) * 0.5
	var bottom := -PICKUP_MARGIN if fits else -(center_height + PICKUP_GAP)
	_pickups.offset_top = bottom
	_pickups.offset_bottom = bottom


func _fade(target: Control, time: float, previous: Tween = null) -> Tween:
	if previous != null:
		previous.kill()
	target.modulate.a = 1.0
	var tween := target.create_tween()
	tween.tween_interval(time)
	tween.tween_property(target, "modulate:a", 0.0, 0.4)
	return tween
