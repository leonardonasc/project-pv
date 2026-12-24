extends "res://tests/support.gd"
## Health, stamina and their bars, the Esc menu and the cheats.

const FARM := "res://scenes/levels/farm.tscn"


func _play() -> void:
	await _open(FARM)
	await _check_running()
	await _check_bars()
	await _check_escape()
	await _check_cheats()


func _check_running() -> void:
	_check(not player.has_node("Stamina"), "there is a single stamina")
	await _stand(_center(Vector2i(10, 12)), RIGHT)
	Input.action_press(&"run")
	_key(KEY_D, true)
	await _wait(3)
	var fast := player.velocity.length()
	await _wait(40)
	var later := player.velocity.length()
	_key(KEY_D, false)
	Input.action_release(&"run")
	_check(energy.current == energy.maximum and fast > 0.0 and is_equal_approx(fast, later), "running is free and does not tire: %.0f, then %.0f" % [fast, later])
	energy.set_current(0.0)
	Input.action_press(&"run")
	_key(KEY_A, true)
	await _wait(3)
	_check(is_equal_approx(player.velocity.length(), fast), "even without stamina")
	_key(KEY_A, false)
	Input.action_release(&"run")
	energy.restore()


func _check_bars() -> void:
	var health := player.get_node("Health") as PlayerVital
	var places := [hud.vitals.water, hud.vitals.health, hud.vitals.stamina].map(func(bar: EnergyBar) -> float: return bar.position.x)
	inventory.select(7)
	await create_timer(EnergyBar.LINGER + 1.0).timeout
	_check(inventory.selected_item() == null and not hud.vitals.health.visible and not hud.vitals.stamina.visible and not hud.vitals.water.visible, "with everything full and empty hands no bar is shown")
	inventory.select(0)
	await create_timer(0.1).timeout
	_check(hud.vitals.stamina.visible and hud.vitals.stamina.modulate.a < 1.0, "stamina fades in with a tool in hand")
	await create_timer(0.5).timeout
	_check(is_equal_approx(hud.vitals.stamina.modulate.a, 1.0) and not hud.vitals.health.visible, "and only stamina")
	health.set_current(health.maximum * 0.5)
	await create_timer(0.5).timeout
	_check(hud.vitals.health.is_visible_in_tree() and is_equal_approx(hud.vitals.health.ratio, 0.5), "a wound shows the health")
	_check(places == [hud.vitals.water, hud.vitals.health, hud.vitals.stamina].map(func(bar: EnergyBar) -> float: return bar.position.x), "no bar moves another")
	inventory.select(7)
	energy.set_current(10.0)
	await create_timer(EnergyBar.LINGER + 0.6).timeout
	_check(hud.vitals.stamina.visible and hud.vitals.health.visible, "what is low stays on screen")
	hud.set_open(true)
	await _wait(2)
	_check(not hud.vitals.visible, "the bag hides the bars")
	hud.set_open(false)
	for vital: PlayerVital in [health, energy]:
		vital.set_current(-20.0)
		_check(is_zero_approx(vital.current), "%s stops at zero" % vital.name)
		vital.restore()
		_check(vital.current == vital.maximum, "%s comes back whole" % vital.name)


func _check_escape() -> void:
	await _press(KEY_ESCAPE)
	_check(hud.settings_menu.visible and clock.is_paused() and paused, "Esc pauses the whole game")
	var at := player.position
	_key(KEY_D, true)
	await _wait(10)
	_key(KEY_D, false)
	_check(player.position == at, "nobody moves meanwhile")
	await _press(KEY_ESCAPE)
	_check(not hud.settings_menu.visible and not clock.is_paused() and not paused, "Esc goes back to it")
	hud.set_open(true)
	await _press(KEY_ESCAPE)
	_check(not hud.is_open() and not hud.settings_menu.visible, "with the bag open, Esc only closes the bag")


func _check_cheats() -> void:
	hud.settings_menu.open()
	(hud.settings_menu.get_node("%Categories/Cheats") as Button).pressed.emit()
	await process_frame
	var page := hud.settings_menu.current_page() as CheatsPage
	_check(page != null and page.speed.value == 0.0, "there is a cheats page and speed starts at 0")
	if page == null:
		return
	page.seasons.step(1)
	_check(clock.season().id == &"summer", "the season can be chosen: %s" % clock.season().id)
	page.seasons.step(-1)
	_check(clock.season().id == &"spring", "and changed back")
	page.weathers.step(1 + Weather.Kind.SNOW)
	_check(session.weather.kind == Weather.Kind.SNOW, "the weather can be chosen")
	page.hour.value = 15.0
	_check(int(clock.minutes) == 900, "and the hour")
	page.health.value = 30.0
	_check((player.get_node("Health") as PlayerVital).current == 30.0, "and the health")
	page.speed.value = 100.0
	hud.settings_menu.close()
	await _stand(_center(Vector2i(12, 12)), RIGHT)
	_key(KEY_D, true)
	await _wait(4)
	var speed := player.velocity.length()
	_key(KEY_D, false)
	player.speed_cheat = 0.0
	await _stand(_center(Vector2i(12, 12)), RIGHT)
	_key(KEY_D, true)
	await _wait(4)
	var normal := player.velocity.length()
	_key(KEY_D, false)
	_check(speed > normal * 8.0 and normal > 0.0, "the speed cheat is much faster: %.0f against %.0f" % [speed, normal])
	page.restore_defaults()
	_check(session.weather.forced == Weather.AUTOMATIC and (player.get_node("Health") as PlayerVital).current == 100.0, "defaults undo them")
