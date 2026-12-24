extends "res://tests/support.gd"
## Main menu, save slots and the day card. The slots are redirected to files of
## the test: the player's own saves are never touched.

var title: TitleMenu


func _play() -> void:
	session.slot_pattern = "user://test_title.slot_%d.json"
	await _open_title()
	_check(clock.is_paused() and range(1, 4).all(func(slot: int) -> bool: return session.summary_of(slot).is_empty()), "three empty slots and the time stopped")
	_check(title.get_node("%Cards").get_child_count() == 3, "a card for each")
	await _create(2, "Zé")
	_check(current_scene is WorldMap and player.display_name == "Zé" and not clock.is_paused(), "a new game starts under the chosen name")
	_check(player.visual_profile.resource_path == session.DEFAULT_APPEARANCE, "with the original character")
	_check(not session.summary_of(2).is_empty() and session.summary_of(1).is_empty() and session.summary_of(3).is_empty(), "only its slot is taken")
	session.wallet.load_state(777)
	var card := worlds.screen_transition as ScreenTransition
	card.announcement_duration = 0.1
	var seen := []
	(card.get_node("Announcement") as Control).visibility_changed.connect(func() -> void: seen.append([(card.get_node("%AnnouncementTitle") as Label).text, (card.get_node("%AnnouncementSubtitle") as Label).text, card.get_node("Announcement").visible]))
	await session.end_day(player)
	_check(seen == [["Dia 2", "Primavera", true], ["Dia 2", "Primavera", false]], "the new day fills the screen, once: %s" % [seen])
	await worlds.request_map_change("res://scenes/levels/farm.tscn", &"from_house", player)
	_check(seen.size() == 2, "but not when going through a door")
	card.announcement_duration = 0.0
	await _open_title()
	var summary: Dictionary = session.summary_of(2)
	_check(summary.name == "Zé" and summary.date == "Primavera, dia 2" and summary.money == "777 moedas", "the slot tells the game apart: %s" % summary)
	await _create(1, "Ana")
	_check(session.wallet.balance != 777 and clock.day == 1, "another slot is another game")
	await _open_title()
	title.choose(2)
	await _wait(6)
	_use_player((current_scene as WorldMap).find_player())
	_check(player.display_name == "Zé" and session.wallet.balance == 777 and clock.day == 2, "and the first comes back as it was")
	await _open_title()
	title.ask_delete(1)
	(title.get_node("%KeepSave") as Button).pressed.emit()
	_check(not session.summary_of(1).is_empty(), "a refusal keeps the save")
	title.ask_delete(1)
	(title.get_node("%DeleteSave") as Button).pressed.emit()
	_check(session.summary_of(1).is_empty() and not session.summary_of(2).is_empty(), "deleting takes only that one")
	await _check_sizes()
	session.delete_slot(2)
	session.save_path = "user://test_test_title.json"
	_check(not DirAccess.get_files_at("user://").has("test_title.slot_2.json"), "nothing is left behind")


func _open_title() -> void:
	session.return_to_title()
	for _i in 5:
		await process_frame
	title = current_scene as TitleMenu


func _create(slot: int, character: String) -> void:
	title.choose(slot)
	var start := title.get_node("%Start") as Button
	_check(start.disabled and title.get_node("%CreatePanel").visible, "a name is needed")
	var edit := title.get_node("%NameEdit") as LineEdit
	edit.text = character
	edit.text_changed.emit(character)
	start.pressed.emit()
	await _wait(6)
	_use_player((current_scene as WorldMap).find_player())


func _check_sizes() -> void:
	for window: Vector2i in [Vector2i(1152, 648), Vector2i(1920, 1080), Vector2i(800, 600)]:
		root.size = window
		for percent: int in [50, 100, 150]:
			settings.interface.set_percent(InterfaceSettings.Part.MENU, percent)
			for show: Callable in [title.show_slots, title.choose.bind(3), title.ask_delete.bind(2)]:
				show.call()
				await _wait(3)
				for panel: Control in title.get_node("Root").get_children():
					_check(not panel.visible or root.get_visible_rect().grow(0.5).encloses(panel.get_global_rect()), "%s fits at %s and %d%%" % [panel.name, window, percent])
	settings.interface.restore_defaults()
	root.size = Vector2i(1152, 648)
	title.show_slots()
