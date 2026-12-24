extends "res://tests/support.gd"

const MASTER := AudioSettings.MASTER
const EFFECTS := AudioSettings.EFFECTS
const STEPS := AudioSettings.STEPS


func _play() -> void:
	var farm := await _open("res://scenes/levels/farm.tscn")
	var audio: AudioSettings = settings.audio
	_check(audio.channels() == [MASTER, AudioSettings.MUSIC, AudioSettings.WEATHER, EFFECTS, STEPS], "one channel per bus: %s" % [audio.channels()])
	for bus in audio.channels():
		_check(is_equal_approx(_db(bus), linear_to_db(AudioSettings.DEFAULTS[bus])) and _db(bus) < 0.0, "%s starts below full volume" % bus)
	_check((player.get_node("ToolUser/ImpactSound") as AudioStreamPlayer).bus == EFFECTS and (player.get_node("Footsteps") as AudioStreamPlayer).bus == STEPS, "effects and steps have separate buses")
	await _check_menu(farm, audio)
	_check_storage(audio)


func _check_menu(farm: WorldMap, audio: AudioSettings) -> void:
	var menu := hud.settings_menu
	await _equip(&"hoe")
	await _stand(_center(Vector2i(18, 18)), DOWN)
	var slot := inventory.selected_index
	await _click_screen(hud.settings_button.get_global_rect().get_center(), MOUSE_BUTTON_LEFT)
	_check(menu.visible and player.controls_locked and clock.is_paused() and not tools.is_using(), "the gear opens the menu and stops the game")
	await process_frame
	await process_frame
	_check(root.get_visible_rect().encloses((menu.get_node("Panel") as Control).get_global_rect()), "the menu fits the screen")
	var page := menu.current_page() as AudioPage
	_check(page != null and page.sliders.size() == 5 and page.sliders.values().all(func(slider: HSlider) -> bool: return slider.min_value == 0.0 and slider.max_value == 100.0), "sliders go from 0 to 100")
	var track := page.sliders[EFFECTS].get_global_rect()
	await _click_screen(track.position + track.size * Vector2(0.25, 0.5), MOUSE_BUTTON_LEFT)
	_check(absf(audio.volume(EFFECTS) - 0.25) < 0.05 and is_equal_approx(_db(EFFECTS), linear_to_db(audio.volume(EFFECTS))), "clicking a slider changes the bus at once")
	page.sliders[STEPS].value = 0
	_check(AudioServer.is_bus_mute(AudioServer.get_bus_index(STEPS)) and not AudioServer.is_bus_mute(AudioServer.get_bus_index(EFFECTS)), "zero silences only its channel")
	await _click_screen(page.mute.get_global_rect().position + Vector2(12, 18), MOUSE_BUTTON_LEFT)
	_check(audio.muted and AudioServer.is_bus_mute(0), "mute silences everything")
	await _press(KEY_E)
	await _press(KEY_4)
	_check(menu.visible and not hud.is_open() and inventory.selected_index == slot, "other shortcuts wait for the menu")
	await _press(KEY_ESCAPE)
	_check(not menu.visible and not player.controls_locked and not clock.is_paused(), "Esc closes it and the game goes on")
	_check(FileAccess.file_exists(settings.path), "closing saves the preferences")

	audio.restore_defaults()
	settings.load_settings()
	_check(audio.muted and is_zero_approx(audio.volume(STEPS)) and absf(audio.volume(EFFECTS) - 0.25) < 0.05 and AudioServer.is_bus_mute(0), "they come back in the next session")
	await _click_screen(hud.settings_button.get_global_rect().get_center(), MOUSE_BUTTON_LEFT)
	_check(page.mute.button_pressed and page.sliders[STEPS].value == 0.0, "and the menu shows them")
	await _click_screen((menu.get_node("%Restore") as Control).get_global_rect().get_center(), MOUSE_BUTTON_LEFT)
	_check(not audio.muted and audio.volume(EFFECTS) == AudioSettings.DEFAULTS[EFFECTS] and page.sliders[STEPS].value == 40.0 and not AudioServer.is_bus_mute(0), "defaults can be restored")
	await _click_screen((menu.get_node("%Close") as Control).get_global_rect().get_center(), MOUSE_BUTTON_LEFT)
	_check(not menu.visible and farm.find_field().save_state().tilled.is_empty(), "no click in the menu reached the world")
	hud.set_open(true)
	await process_frame
	await _click_screen(hud.settings_button.get_global_rect().get_center(), MOUSE_BUTTON_LEFT)
	_check(not menu.visible, "the gear is out of reach behind the inventory")
	hud.set_open(false)


func _check_storage(audio: AudioSettings) -> void:
	var file := FileAccess.open(settings.path, FileAccess.WRITE)
	file.store_string("[audio]\nMaster=7.5\nSFX=\"loud\"\nFootsteps=nan\nmuted=3\n")
	file.close()
	settings.load_settings()
	_check(audio.volume(MASTER) == 1.0 and audio.volume(EFFECTS) == AudioSettings.DEFAULTS[EFFECTS] and audio.volume(STEPS) == AudioSettings.DEFAULTS[STEPS] and not audio.muted, "invalid values are bounded or replaced")
	DirAccess.remove_absolute(settings.path)
	settings.load_settings()
	_check(audio.volume(MASTER) == AudioSettings.DEFAULTS[MASTER], "without a file the defaults are used")
	settings.save()
	_check(not FileAccess.file_exists(settings.path), "nothing is written when nothing changed")


func _db(bus: StringName) -> float:
	return AudioServer.get_bus_volume_db(AudioServer.get_bus_index(bus))
