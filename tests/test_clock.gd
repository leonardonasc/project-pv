extends "res://tests/support.gd"


func _play() -> void:
	var own := GameClock.new()
	own.settings = load("res://resources/world/calendar.tres")
	root.add_child(own)
	own.set_process(false)
	var settings := own.settings
	_check(own.minutes == 360.0 and own.day == 1 and own.season().id == &"spring", "starts on the first spring day at 06:00")
	_check(is_equal_approx((settings.day_end() - settings.day_start()) / settings.minutes_per_second(), 900.0), "a full day takes 15 real minutes")
	_check(settings.seasons.map(func(season: SeasonData) -> StringName: return season.id) == [&"spring", &"summer", &"autumn", &"winter"], "four seasons in order")

	var overs := [0]
	var days := []
	var seasons := []
	own.day_time_over.connect(func() -> void: overs[0] += 1)
	own.day_changed.connect(func(day: int) -> void: days.append(day))
	own.season_changed.connect(func(season: SeasonData) -> void: seasons.append(season.id))
	own.set_paused(&"a", true)
	own.set_paused(&"b", true)
	own.advance(60)
	own.set_paused(&"a", false)
	own.advance(60)
	_check(own.minutes == 360.0, "time stands still until every pause is released")
	own.set_paused(&"b", false)
	own.advance(60)
	_check(own.minutes == 420.0, "time passes again")
	for _i in 5:
		own.advance(5000)
	_check(own.minutes == 1440.0 and overs == [1] and own.day == 1, "midnight is announced once and the clock waits")
	for _i in 56:
		own.start_next_day()
	_check(days == range(2, 58), "each day is announced once")
	_check(seasons == [&"summer", &"autumn", &"winter", &"spring"], "each season is announced once, 14 days apart")
	_check(own.day == 57 and own.day_of_season() == 1, "the next year starts again in spring")
	own.day = 14
	_check(own.season().id == &"spring" and own.day_of_season() == 14, "day 14 is the last of spring")
	own.day = 15
	_check(own.season().id == &"summer" and own.day_of_season() == 1, "day 15 is the first of summer")
	var copy := GameClock.new()
	copy.settings = settings
	copy.load_state(JSON.parse_string(JSON.stringify(own.save_state())))
	_check(copy.day == own.day and copy.minutes == own.minutes, "state survives JSON")
	copy.free()
	own.free()

	# In the game.
	await _open("res://scenes/levels/farm.tscn")
	var before := clock.minutes
	await create_timer(0.3).timeout
	_check(clock.minutes > before, "the clock runs while playing")
	await _press(KEY_I)
	before = clock.minutes
	await _wait(20)
	_check(clock.is_paused() and clock.minutes == before, "an open window pauses the clock")
	await _press(KEY_I)
	_check(not clock.is_paused(), "closing it resumes")
	var light := session.get_node("Daylight") as Daylight
	var tones := {}
	for hour in [6, 12, 18, 23]:
		clock.minutes = hour * 60.0
		await process_frame
		await process_frame
		tones[hour] = light.color
	_check(tones[12] == Color.WHITE, "noon keeps the approved colours")
	_check(tones[23].get_luminance() < tones[18].get_luminance() and tones[18].get_luminance() < 1.0 and tones[6] != Color.WHITE, "morning, evening and night have their own light")
	clock.minutes = 18 * 60 + 47
	clock.advance(1.0)
	_check((hud.status.get_node("%Time") as Label).text == "18:40" and (hud.status.get_node("%Date") as Label).text == "Primavera, dia 1", "the panel shows time, day and season")
