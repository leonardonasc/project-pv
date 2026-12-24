extends Control
class_name SettingsMenu
## Menu de pausa com as configurações: o jogo inteiro para enquanto está aberto, menos
## este menu e o som de fundo, para ajustar o volume ouvindo. Cada filho de Pages é uma categoria (SettingsPage) e
## ganha um botão sozinho.

signal save_failed

const LOCK := &"settings"

@onready var _player: PlayerController = owner.get_parent()
@onready var _settings: Node = get_node("/root/GameSettings")
@onready var _categories: HBoxContainer = %Categories
@onready var _pages: Control = %Pages
@onready var _close_button: Button = %Close


func _ready() -> void:
	var group := ButtonGroup.new()
	for page: SettingsPage in _pages.get_children():
		if not page.is_available():
			page.hide()
			continue
		var button := Button.new()
		button.name = page.name
		button.text = page.title
		button.toggle_mode = true
		button.button_group = group
		button.pressed.connect(_show_page.bind(page))
		_categories.add_child(button)
	(_categories.get_child(0) as Button).button_pressed = true
	_show_page(_pages.get_child(0) as SettingsPage)
	(%Restore as Button).pressed.connect(func() -> void: current_page().restore_defaults())
	_close_button.pressed.connect(close)
	(%Title as Button).pressed.connect(_ask_title)
	hide()


func _exit_tree() -> void:
	if visible:
		get_tree().paused = false


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


func open() -> void:
	if visible:
		return
	current_page().refresh()
	_set_open(true)
	_close_button.grab_focus()


func close() -> void:
	if not visible:
		return
	_set_open(false)
	if _settings.save() != OK:
		save_failed.emit()


func current_page() -> SettingsPage:
	for page: SettingsPage in _pages.get_children():
		if page.visible:
			return page
	return null


func _show_page(shown: SettingsPage) -> void:
	for page: SettingsPage in _pages.get_children():
		page.visible = page == shown
	(%Restore as Button).visible = shown.has_defaults()
	shown.refresh()


func _ask_title() -> void:
	close()
	(owner as PlayerHud).dialog.ask("Voltar ao menu? O que foi feito desde\na última noite dormida será perdido.", "Voltar ao menu", "Continuar jogando", get_node("/root/GameSession").return_to_title)


func _set_open(value: bool) -> void:
	visible = value
	_player.set_lock(LOCK, value)
	(get_node("/root/GameSession").clock as GameClock).set_paused(LOCK, value)
	get_tree().paused = value
