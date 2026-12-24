extends RefCounted
class_name InputIcons
## Desenhos de teclas e botões do mouse. Para uma ação, usa o que está configurado no
## Input Map no momento da chamada.

## Um desenho por tecla.
const KEY_FOLDER := "res://assets/ui/input/simple_keys/classic_light/%s.png"
## Tecla -> arquivo em KEY_FOLDER. Letras e números são calculados.
const KEY_FILES := {
	KEY_TAB: "tab", KEY_CAPSLOCK: "caps", KEY_SHIFT: "shift", KEY_CTRL: "ctrl", KEY_ALT: "alt", KEY_META: "windows",
	KEY_SPACE: "space", KEY_BACKSPACE: "backspace", KEY_ENTER: "enter", KEY_KP_ENTER: "enter",
	KEY_UP: "arrow_up", KEY_LEFT: "arrow_left", KEY_DOWN: "arrow_down", KEY_RIGHT: "arrow_right",
	KEY_EQUAL: "plus", KEY_PLUS: "plus", KEY_SEMICOLON: "colon", KEY_COLON: "colon", KEY_APOSTROPHE: "quote", KEY_QUOTEDBL: "quote",
	KEY_COMMA: "less_than", KEY_LESS: "less_than", KEY_PERIOD: "greater_than", KEY_GREATER: "greater_than",
	KEY_SLASH: "question_mark", KEY_QUESTION: "question_mark", KEY_BACKSLASH: "pipe", KEY_BAR: "pipe",
	KEY_QUOTELEFT: "tilde", KEY_ASCIITILDE: "tilde",
}
## Teclas que o pacote principal não tem, como Esc e F1 a F12.
const OTHER_KEYS := preload("res://assets/ui/input/vryell/kb_light_all.png")
const MOUSE := preload("res://assets/ui/input/vryell/mouse.png")
const CELL := 16
## Tecla -> coluna e linha em OTHER_KEYS. F1 a F12 são calculados.
const OTHER_KEY_CELLS := {
	KEY_ESCAPE: Vector2i(8, 0), KEY_MINUS: Vector2i(12, 0), KEY_INSERT: Vector2i(12, 6), KEY_DELETE: Vector2i(12, 7),
	KEY_HOME: Vector2i(12, 8), KEY_END: Vector2i(12, 9),
}
const MOUSE_CELLS := {
	MOUSE_BUTTON_LEFT: Vector2i(1, 1), MOUSE_BUTTON_RIGHT: Vector2i(2, 1), MOUSE_BUTTON_MIDDLE: Vector2i(3, 1),
	MOUSE_BUTTON_WHEEL_UP: Vector2i(3, 1), MOUSE_BUTTON_WHEEL_DOWN: Vector2i(3, 1),
}

static var _cache: Dictionary[String, Texture2D] = {}


## Desenhos do primeiro comando de uma ação que tenha um; uma combinação como Ctrl +
## roda devolve dois. Vazio se nenhum tiver.
static func for_action(action: StringName) -> Array[Texture2D]:
	if InputMap.has_action(action):
		for event in InputMap.action_get_events(action):
			var icons := for_event(event)
			if not icons.is_empty():
				return icons
	return []


static func for_event(event: InputEvent) -> Array[Texture2D]:
	var icons: Array[Texture2D] = []
	var main: Texture2D
	if event is InputEventMouseButton:
		main = mouse(event.button_index)
	elif event is InputEventKey:
		main = key(key_of(event))
	if main == null:
		return icons
	if event.ctrl_pressed:
		icons.append(key(KEY_CTRL))
	if event.shift_pressed:
		icons.append(key(KEY_SHIFT))
	if event.alt_pressed:
		icons.append(key(KEY_ALT))
	icons.append(main)
	return icons


## Tecla de um evento, como está gravada no teclado do jogador.
static func key_of(event: InputEventKey) -> Key:
	if event.physical_keycode == KEY_NONE:
		return event.keycode
	# Sem janela, como nos testes, não há teclado para consultar.
	if DisplayServer.get_name() == "headless":
		return event.physical_keycode
	var printed := DisplayServer.keyboard_get_keycode_from_physical(event.physical_keycode)
	return printed if printed != KEY_NONE else event.physical_keycode


## Dígito da tecla de uma ação, ou -1 se a tecla não for um número.
static func digit_for_action(action: StringName) -> int:
	if InputMap.has_action(action):
		for event in InputMap.action_get_events(action):
			if event is InputEventKey and key_of(event) >= KEY_0 and key_of(event) <= KEY_9:
				return key_of(event) - KEY_0
	return -1


static func key(code: Key) -> Texture2D:
	var is_character := (code >= KEY_A and code <= KEY_Z) or (code >= KEY_0 and code <= KEY_9)
	var file: String = String.chr(code).to_lower() if is_character else KEY_FILES.get(code, "")
	if not file.is_empty():
		var sheet := load(KEY_FOLDER % file) as Texture2D
		return _icon(sheet, Rect2i(Vector2i.ZERO, sheet.get_size()))
	if code >= KEY_F1 and code <= KEY_F12:
		return _icon(OTHER_KEYS, _cell(Vector2i(4, code - KEY_F1)))
	return _icon(OTHER_KEYS, _cell(OTHER_KEY_CELLS[code])) if OTHER_KEY_CELLS.has(code) else null


static func mouse(button: MouseButton) -> Texture2D:
	return _icon(MOUSE, _cell(MOUSE_CELLS[button])) if MOUSE_CELLS.has(button) else null


static func _cell(at: Vector2i) -> Rect2i:
	return Rect2i(at * CELL, Vector2i.ONE * CELL)


# Recorta a margem vazia, para o ícone encostar no texto.
static func _icon(sheet: Texture2D, area: Rect2i) -> Texture2D:
	var id := "%s %s" % [sheet.resource_path, area]
	if not _cache.has(id):
		var used := sheet.get_image().get_region(area).get_used_rect()
		var icon := AtlasTexture.new()
		icon.atlas = sheet
		icon.region = Rect2(used.position + area.position, used.size)
		_cache[id] = icon
	return _cache[id]
