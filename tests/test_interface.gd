extends "res://tests/support.gd"
## Interface scale, clock panel, input icons, emotes and typography.

const WINDOWS := [Vector2i(1152, 648), Vector2i(1920, 1080), Vector2i(1366, 768), Vector2i(800, 600)]
const PERCENTS := [50, 80, 100, 125, 150]
const HUD := InterfaceSettings.Part.HUD
const MENU := InterfaceSettings.Part.MENU
const PORTUGUESE := "áàâãéêíóôõúüçÁÀÂÃÉÊÍÓÔÕÚÜÇ•%:,.!?+-<>"
## The letters are drawn on an 8 x 8 grid: other sizes would have uneven pixels.
const FONT_GRID := 8

var ui: UiRoot
var menus: UiRoot


func _play() -> void:
	await _open("res://scenes/levels/farm.tscn")
	ui = hud.get_node("Root")
	menus = hud.get_node("Menus")
	await _check_scales()
	await _check_saved()
	await _check_clock()
	await _check_icons()
	await _check_tooltip()
	await _check_emotes()
	_check_font()


func _check_scales() -> void:
	await _stand(_center(Vector2i(18, 18)), DOWN)
	var zoom := player.camera.zoom
	for window: Vector2i in WINDOWS:
		root.size = window
		var sizes := []
		for percent: int in PERCENTS:
			settings.interface.set_percent(HUD, percent)
			settings.interface.set_percent(MENU, percent)
			await _wait(3)
			sizes.append(ui.scale.x)
			_check(is_equal_approx(ui.scale.x, percent / 100.0) and is_equal_approx(menus.scale.x, percent / 100.0), "at %s the size is exactly %d%%" % [window, percent])
			_check(_inside([hud.get_node("%Hotbar"), hud.status, hud.settings_button]), "the HUD fits at %s and %d%%" % [window, percent])
			await _check_corner("%s and %d%%" % [window, percent])
			hud.set_open(true)
			hud.open_storage(Inventory.new(24))
			await _wait(3)
			_check_letters("%s and %d%%" % [window, percent])
			_check(_inside([hud.get_node("%InventoryWindow")]), "so does an open chest at %s and %d%%" % [window, percent])
			hud.set_open(false)
			hud.settings_menu.open()
			for button: Button in hud.settings_menu.get_node("%Categories").get_children():
				button.pressed.emit()
				await _wait(3)
				var panel := hud.settings_menu.get_node("Panel") as Control
				_check(panel.size.is_equal_approx(panel.get_combined_minimum_size()), "the settings window fits its content: %s %s" % [panel.size, panel.get_combined_minimum_size()])
				_check(_inside([panel]), "and the %s settings at %s and %d%%" % [button.name, window, percent])
			hud.settings_menu.close()
			hud.dialog.ask("Dormir até amanhã?", "Dormir", "Ficar acordado", func() -> void: pass)
			await _wait(3)
			_check(_inside(hud.dialog.find_children("*", "PanelContainer", true, false)), "and a question at %s and %d%%" % [window, percent])
			await _press(KEY_ESCAPE)
	root.size = WINDOWS[0]
	settings.interface.set_percent(HUD, 150)
	settings.interface.set_percent(MENU, 100)
	await _wait(3)
	_check(is_equal_approx(ui.scale.x, 1.5) and is_equal_approx(menus.scale.x, 1.0), "the game's interface and the menus have separate sizes")
	_check(player.camera.zoom == zoom and tools.get_node("Indicator").get_global_transform().get_scale() == Vector2.ONE, "the camera and the world keep their size: %s %s" % [player.camera.zoom, zoom])
	await _click_screen(hud.hotbar_slots[3].get_global_rect().get_center(), MOUSE_BUTTON_LEFT)
	_check(inventory.selected_index == 3 and not tools.is_using(), "clicks land on the enlarged slots")
	await _stand(Vector2(320, 440), DOWN)
	await _wait(3)
	var bar := (hud.get_node("%Hotbar") as Control).get_global_rect()
	_check(bar.position.y < 40.0 and not bar.intersects(hud.settings_button.get_global_rect()) and not bar.intersects(hud.status.get_global_rect()), "at the top, the hotbar stays clear of the clock: %s %s" % [bar, hud.status.get_global_rect()])
	await _stand(_center(Vector2i(18, 18)), DOWN)


# The three bars keep their corner, clear of the hotbar, the clock and the pickups.
func _check_corner(at: String) -> void:
	hud.feed.show_pickup(load("res://resources/items/seeds/strawberry_seeds.tres"), 99)
	hud.feed.show_coins(12)
	await create_timer(0.25).timeout
	var corner := hud.vitals.get_global_rect()
	_check(_inside([hud.vitals]), "the bars fit at " + at)
	for other: Control in [hud.get_node("%Hotbar"), hud.status, hud.settings_button, hud.feed.get_node("%Pickups")]:
		_check(not corner.intersects(other.get_global_rect()), "the bars stay clear of %s at %s: %s %s" % [other.name, at, corner, other.get_global_rect()])
	_check(_inside([hud.feed.get_node("%Pickups")]) and not (hud.feed.get_node("%Pickups") as Control).get_global_rect().intersects(hud.status.get_global_rect()), "and what was picked up fits at %s: %s" % [at, (hud.feed.get_node("%Pickups") as Control).get_global_rect()])
	for card in hud.feed.get_node("%Pickups").get_children():
		card.free()


func _check_saved() -> void:
	hud.settings_menu.open()
	for _i in 3:
		await process_frame
	await _click_screen((hud.settings_menu.get_node("%Categories/Interface") as Control).get_global_rect().get_center(), MOUSE_BUTTON_LEFT)
	var page := hud.settings_menu.current_page() as InterfacePage
	for _i in 3:
		await process_frame
	_check(page != null and page.sliders[HUD].value == 150.0 and page.values[HUD].text == "150%" and page.sliders[MENU].value == 100.0, "the Interface page shows both sizes")
	await _check_drag(page, MENU)
	await _check_drag(page, HUD)
	settings.interface.set_percent(MENU, 125)
	_check(page.sliders[MENU].value == 125.0 and page.values[MENU].text == "125%", "the slider follows the setting")
	page.sliders[MENU].grab_focus()
	await _press(KEY_LEFT)
	_check(settings.interface.percent(MENU) == 125 - InterfaceSettings.STEP_PERCENT, "the arrow keys change it by a step")
	await _wait(2)
	hud.settings_menu.close()
	settings.interface.restore_defaults()
	settings.load_settings()
	_check(settings.interface.percent(MENU) == 124 and settings.interface.percent(HUD) == 100, "it comes back in the next session")
	hud.settings_menu.open()
	for _i in 3:
		await process_frame
	await _click_screen((hud.settings_menu.get_node("%Restore") as Control).get_global_rect().get_center(), MOUSE_BUTTON_LEFT)
	_check(settings.interface.percent(MENU) == 100 and settings.interface.percent(HUD) == 80 and page.sliders[HUD].value == 80.0 and page.values[MENU].text == "100%", "the defaults can be restored")
	hud.settings_menu.close()
	var file := ConfigFile.new()
	for spec: Array in [["big", 100], [NAN, 100], [INF, 100], [-4, 50], [900, 150], [73, 73], [112.6, 113]]:
		file.set_value("interface", "menu", spec[0])
		settings.interface.read(file)
		_check(settings.interface.percent(MENU) == spec[1], "a saved size of %s is read as %d%%" % spec)
	settings.interface.restore_defaults()


# The track grows and shrinks under the mouse: the value must still follow it steadily.
func _check_drag(page: InterfacePage, part: InterfaceSettings.Part) -> void:
	settings.interface.set_percent(part, 100)
	for _i in 3:
		await process_frame
	var slider := page.sliders[part]
	var changed_root := menus if part == MENU else ui
	var other_root := ui if part == MENU else menus
	var other := other_root.scale.x
	var track := slider.get_global_rect()
	var knob := slider.get_theme_icon(&"grabber").get_size().x * slider.get_global_transform().get_scale().x
	var length := track.size.x - knob
	var from := Vector2(track.position.x + knob * 0.5 + length * slider.ratio, track.get_center().y)
	await _button(from, true)
	_check(settings.interface.percent(part) == 100, "pressing the knob does not move it")
	for direction: int in [1, -1]:
		var last: int = settings.interface.percent(part)
		var steady := true
		var sizes := {}
		for step in 61:
			var share := step / 60.0 if direction == 1 else 1.0 - step / 60.0
			var at := from + Vector2(length * 0.4 * share, 0)
			await _drag_to(at)
			var now: int = settings.interface.percent(part)
			var wanted := 100.0 + 100.0 * 0.4 * share
			steady = steady and (now - last) * direction >= 0 and absi(now - last) <= 2 and absf(now - wanted) <= 1.0
			sizes[changed_root.scale.x] = true
			last = now
			await _drag_to(at)
			steady = steady and settings.interface.percent(part) == now
		_check(steady, "dragging %s follows the mouse without jumping, ending at %d%%" % ["right" if direction == 1 else "left", last])
		_check(sizes.size() >= 35, "and the size changes little by little: %d sizes" % sizes.size())
	_check(is_equal_approx(other_root.scale.x, other), "the other size stays the same")
	await _button(from, false)
	await _drag_to(from + Vector2(60, 0))
	_check(settings.interface.percent(part) == 100, "after letting go the mouse changes nothing")


func _drag_to(at: Vector2) -> void:
	await _move_mouse(at)
	await process_frame


func _button(at: Vector2, pressed: bool) -> void:
	await _move_mouse(at)
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	event.position = root.get_final_transform() * at
	event.global_position = event.position
	Input.parse_input_event(event)
	await process_frame


func _check_clock() -> void:
	var sky := hud.status.get_node("%Sky") as SkyClock
	clock.set_paused(&"test", true)
	_check(not hud.status.has_node("%Period"), "the panel does not repeat the period in words")
	for spec in [[6, true], [12, true], [18, true], [21, false], [23, false]]:
		clock.load_state({"day": 1, "minutes": spec[0] * 60})
		_check(sky.is_sun_up() == spec[1] and sky.minutes == int(clock.minutes) and sky.progress() >= 0.0 and sky.progress() <= 1.0, "the sky follows the clock at %dh" % spec[0])
	for spec in [[6, &"low_sun", 1], [12, &"day", 0], [19, &"low_sun", 1], [23, &"night", 2]]:
		clock.load_state({"day": 1, "minutes": spec[0] * 60})
		_check(sky.picture() == spec[1] and sky.hand_position() == spec[2], "the window and the hand show the sky at %dh" % spec[0])
	session.weather.force(Weather.Kind.RAIN)
	_check(sky.overcast, "clouds come with the rain")
	session.weather.force(Weather.Kind.CLEAR)
	_check(not sky.overcast, "and leave with it")
	session.weather.force(Weather.AUTOMATIC)
	clock.load_state({"day": 1, "minutes": 9 * 60})
	var morning := sky.progress()
	clock.load_state({"day": 1, "minutes": 15 * 60})
	_check(sky.progress() > morning, "the sun crosses the sky")
	clock.load_state({"day": 15, "minutes": 1440})
	_check((hud.status.get_node("%Time") as Label).text == "00:00" and not sky.is_sun_up() and (hud.status.get_node("%Date") as Label).text == "Verão, dia 1", "midnight and seasons follow the calendar")
	clock.load_state({"day": 1})
	clock.set_paused(&"test", false)
	await process_frame


func _check_icons() -> void:
	for action in ["interact", "use_item", "inventory_toggle", "ui_cancel", "run", "move_left", "move_up", "zoom_in", "hotbar_next", "hotbar_1"]:
		_check(not InputIcons.for_action(action).is_empty(), "%s has an icon" % action)
	_check(InputIcons.for_action(&"zoom_in").size() == 2, "a combination shows both keys")
	_check(InputIcons.for_action(&"interact")[0] == InputIcons.mouse(MOUSE_BUTTON_RIGHT) and InputIcons.for_action(&"inventory_toggle")[0] == InputIcons.key(KEY_E), "icons are the configured ones")
	for code: Key in InputIcons.KEY_FILES.keys() + range(KEY_A, KEY_Z + 1) + range(KEY_0, KEY_9 + 1):
		var icon := InputIcons.key(code) as AtlasTexture
		_check(icon != null and icon.atlas.resource_path.contains("simple_keys") and icon.region.has_area(), "%s comes from the new pack" % OS.get_keycode_string(code))
	for code: Key in InputIcons.OTHER_KEY_CELLS.keys() + range(KEY_F1, KEY_F12 + 1):
		_check((InputIcons.key(code) as AtlasTexture).atlas == InputIcons.OTHER_KEYS, "%s, missing there, keeps its icon" % OS.get_keycode_string(code))
	_check((InputIcons.mouse(MOUSE_BUTTON_LEFT) as AtlasTexture).atlas == InputIcons.MOUSE, "the mouse icons are the same")
	var hint := InputHint.create(&"interact", "Usar")
	ui.add_child(hint)
	var original := InputMap.action_get_events(&"interact")
	InputMap.action_erase_events(&"interact")
	var other := InputEventKey.new()
	other.physical_keycode = KEY_F
	InputMap.action_add_event(&"interact", other)
	hint.hide()
	hint.show()
	await process_frame
	await process_frame
	_check(hint.icons == [InputIcons.key(KEY_F)], "they follow a change in the Input Map")
	InputMap.action_erase_events(&"interact")
	for event in original:
		InputMap.action_add_event(&"interact", event)
	hint.free()
	_check(range(8).all(func(index: int) -> bool: return hud.hotbar_slots[index].key_number == index + 1), "hotbar numbers come from the Input Map")


func _check_tooltip() -> void:
	var tooltip := hud.get_node("%Tooltip") as HintTooltip
	await _move_mouse(hud.hotbar_slots[0].get_global_rect().get_center())
	await create_timer(HintTooltip.DELAY + 0.3).timeout
	var texts := tooltip.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	_check(tooltip.visible and texts.has(hud.hotbar_slots[0].stack().item.display_name) and _inside([tooltip]), "resting on a slot shows its item")
	await _move_mouse(hud.settings_button.get_global_rect().get_center())
	await process_frame
	_check(not tooltip.visible, "leaving hides it")
	await create_timer(HintTooltip.DELAY + 0.3).timeout
	_check(tooltip.visible and (tooltip.get_child(0) as Label).text == "Configurações", "buttons use the same tooltip")
	await _move_mouse(Vector2(500, 300))


func _check_emotes() -> void:
	var emotes := player.get_node("Emotes") as PlayerEmotes
	var sheet := emotes.catalog.sheet.get_size()
	_check(emotes.catalog.emotes.keys().all(func(id: StringName) -> bool: return Rect2(Vector2.ZERO, sheet).encloses(emotes.catalog.region(id, 2))), "every emote is inside the sheet")
	await _equip(&"hoe")
	energy.set_current(0.0)
	await _click(_center(Vector2i(18, 19)), MOUSE_BUTTON_LEFT)
	_check(emotes.current == PlayerEmotes.TIRED, "no energy shows a tired emote")
	emotes.stop()
	energy.restore()
	await _click(_center(Vector2i(24, 18)), MOUSE_BUTTON_LEFT)
	_check(emotes.current.is_empty(), "a target out of reach does not")
	emotes.play(&"heart", 0.2)
	await create_timer(0.4).timeout
	_check(emotes.current.is_empty(), "emotes go away by themselves")


# Every visible text is drawn at the size it is shown, not stretched.
func _check_letters(where: String) -> void:
	var blurred: Array[String] = []
	var texts := 0
	for label: Label in ui.find_children("*", "Label", true, false) + menus.find_children("*", "Label", true, false):
		if not label.is_visible_in_tree() or label.text.is_empty():
			continue
		texts += 1
		var shown := label.get_theme_font_size(&"font_size") * label.get_global_transform().get_scale().y * root.get_final_transform().get_scale().y
		var drawn := label.get_theme_font_size(&"font_size") * (label.get_theme_font(&"font") as FontFile).oversampling
		if absf(shown - drawn) > 0.1:
			blurred.append("%s %.2f" % [label.name, shown / 16.0])
	_check(texts > 8 and blurred.is_empty(), "text is sharp at %s: %s" % [where, blurred])


func _check_font() -> void:
	var theme := load("res://resources/ui/pokevalley_theme.tres") as Theme
	_check(ProjectSettings.get_setting("gui/theme/custom") == theme.resource_path, "one theme for the whole project")
	var font := (hud.status.get_node("%Date") as Label).get_theme_font(&"font")
	_check(theme.default_font.resource_path.get_file() == "super_mario_bros_nes.ttf", "the pixel font is the one of the theme")
	_check(theme.default_font_size % FONT_GRID == 0, "the default size is a multiple of %d" % FONT_GRID)
	for type in theme.get_font_size_type_list():
		for id in theme.get_font_size_list(type):
			_check(theme.get_font_size(id, type) % FONT_GRID == 0, "%s/%s is a multiple of %d" % [type, id, FONT_GRID])
	for used: FontFile in [theme.default_font, font]:
		_check(used.antialiasing == TextServer.FONT_ANTIALIASING_NONE and used.hinting == TextServer.HINTING_NONE and used.subpixel_positioning == TextServer.SUBPIXEL_POSITIONING_DISABLED and not used.generate_mipmaps and not used.multichannel_signed_distance_field, "letters are never smoothed")
	_check(Array(PORTUGUESE.split("")).all(func(letter: String) -> bool: return font.has_char(letter.unicode_at(0))), "the font has every Portuguese letter")
	for file in _files("res://scenes/ui") + _files("res://scripts/ui"):
		var text := FileAccess.get_file_as_string(file)
		_check(not text.contains("theme_override_font") and not text.contains("add_theme_font"), "%s takes its fonts from the theme" % file.get_file())


func _files(folder: String) -> Array:
	return Array(DirAccess.get_files_at(folder)).filter(func(file: String) -> bool: return file.ends_with(".tscn") or file.ends_with(".gd")).map(func(file: String) -> String: return folder + "/" + file)


func _inside(controls: Array) -> bool:
	return controls.all(func(control: Control) -> bool: return root.get_visible_rect().grow(0.5).encloses(control.get_global_rect()))
