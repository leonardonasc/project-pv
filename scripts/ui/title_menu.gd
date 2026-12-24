extends Node
class_name TitleMenu
## Menu principal: três saves independentes e o nome de uma partida nova. Entrega a partida
## a GameSession.

const SLOTS := 3
const NAME_LIMIT := 16
## Largura do nome no cartão: a da data mais longa. Um nome maior ocupa duas linhas.
const NAME_WIDTH := 272.0
const PAUSE := &"title"

var _slot := 0

@onready var _session: Node = get_node("/root/GameSession")
@onready var _cards: HBoxContainer = %Cards
@onready var _slots_panel: Control = %SlotsPanel
@onready var _create_panel: Control = %CreatePanel
@onready var _confirm_panel: Control = %ConfirmPanel
@onready var _name: LineEdit = %NameEdit
@onready var _start: Button = %Start


func _ready() -> void:
	(_session.clock as GameClock).set_paused(PAUSE, true)
	_name.max_length = NAME_LIMIT
	_name.text_changed.connect(func(text: String) -> void: _start.disabled = text.strip_edges().is_empty())
	_name.text_submitted.connect(func(_text: String) -> void: _begin_new())
	_start.pressed.connect(_begin_new)
	(%Back as Button).pressed.connect(show_slots)
	(%KeepSave as Button).pressed.connect(show_slots)
	(%DeleteSave as Button).pressed.connect(_delete)
	(%Quit as Button).pressed.connect(get_tree().quit)
	show_slots()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not _slots_panel.visible:
		show_slots()
		get_viewport().set_input_as_handled()


func show_slots() -> void:
	_show(_slots_panel)
	for old in _cards.get_children():
		_cards.remove_child(old)
		old.queue_free()
	for slot in range(1, SLOTS + 1):
		_cards.add_child(_card(slot))
	(_cards.get_child(0).find_child("Play", true, false) as Button).grab_focus()


## Continua a partida salva ou pede o nome de uma nova.
func choose(slot: int) -> void:
	_slot = slot
	if _session.summary_of(slot).is_empty():
		_name.text = ""
		_start.disabled = true
		_show(_create_panel)
		_name.grab_focus()
	else:
		_session.begin_slot(slot)


func ask_delete(slot: int) -> void:
	_slot = slot
	(%ConfirmText as Label).text = "Apagar a partida do espaço %d?\nNão dá para desfazer." % slot
	_show(_confirm_panel)
	(%KeepSave as Button).grab_focus()


func _begin_new() -> void:
	var chosen := _name.text.strip_edges()
	if not chosen.is_empty():
		_session.begin_slot(_slot, chosen)


func _delete() -> void:
	_session.delete_slot(_slot)
	show_slots()


func _show(panel: Control) -> void:
	for each: Control in [_slots_panel, _create_panel, _confirm_panel]:
		each.visible = each == panel


func _card(slot: int) -> Control:
	var summary: Dictionary = _session.summary_of(slot)
	var card := PanelContainer.new()
	card.name = "Card%d" % slot
	card.theme_type_variation = &"CardPanel"
	card.custom_minimum_size = Vector2(230, 300)
	var lines := VBoxContainer.new()
	lines.alignment = BoxContainer.ALIGNMENT_CENTER
	lines.add_theme_constant_override("separation", 6)
	card.add_child(lines)
	_add_text(lines, "Espaço %d" % slot, &"HintLabel")
	var picture := TextureRect.new()
	picture.custom_minimum_size = Vector2(96, 96)
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var frame := PanelContainer.new()
	frame.theme_type_variation = &"PortraitFrame"
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	frame.add_child(picture)
	lines.add_child(frame)
	if summary.is_empty():
		_add_text(lines, "Vazio", &"HeaderLabel")
	else:
		picture.texture = _portrait(summary.profile)
		var name_text := _add_text(lines, summary.name, &"HeaderLabel")
		name_text.custom_minimum_size.x = NAME_WIDTH
		name_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_add_text(lines, summary.date)
		_add_text(lines, summary.money)
	_add_button(lines, "Play", "Novo jogo" if summary.is_empty() else "Continuar", choose.bind(slot))
	if not summary.is_empty():
		_add_button(lines, "Delete", "Apagar", ask_delete.bind(slot))
	return card


func _portrait(profile: PlayerVisualProfile) -> Texture2D:
	var part := AtlasTexture.new()
	part.atlas = profile.idle_sheet
	part.region = Rect2(Vector2(0, profile.down_row * profile.frame_size.y), profile.frame_size)
	return part


func _add_text(parent: Control, text: String, variation := &"") -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(label)
	return label


func _add_button(parent: Control, id: String, text: String, pressed: Callable) -> void:
	var button := Button.new()
	button.name = id
	button.text = text
	button.pressed.connect(pressed)
	parent.add_child(button)
