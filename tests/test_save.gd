extends "res://tests/support.gd"


func _play() -> void:
	var path: String = session.save_path
	var file := SaveFile.new(path)
	_check(file.read().result == SaveFile.Result.MISSING, "no save yet")
	_check(file.write({"n": 1}) == OK and file.write({"n": 2}) == OK, "two saves are written")
	_check(file.read() == {"result": SaveFile.Result.OK, "data": {"n": 2.0}}, "the newest is read")
	_check(_save_files().size() == 2, "the previous one is kept and no temporary file is left")

	var good := FileAccess.get_file_as_string(path)
	var broken := {"cut short": good.left(good.length() / 2), "changed": good.replace("2}", "9}"), "empty": "", "not a save": "hello\nworld", "from another version": good.replace('"version":1', '"version":99')}
	for kind: String in broken:
		_check(broken[kind] != good, "the %s case differs" % kind)
		_put(path, broken[kind])
		var read := file.read()
		_check(read.result == SaveFile.Result.RECOVERED and read.data.n == 1.0, "a save %s falls back to the copy" % kind)
	_check(_save_files().any(func(name: String) -> bool: return "invalid" in name), "damaged files are set aside, not deleted")
	# Power loss between the two renames: only the finished temporary file and the copy exist.
	_delete_saves()
	file.write({"n": 1})
	DirAccess.rename_absolute(path, path + ".bak")
	_put(path + ".tmp", good)
	_check(file.read().data.n == 2.0, "an interrupted replacement keeps the newest day")
	_put(path + ".tmp", good.left(40))
	_check(file.read().data.n == 1.0, "an unfinished file is ignored")
	_check(file.write({"n": 3}) == OK and file.read().data.n == 3.0, "saving works again afterwards")
	_put(path, "x")
	_put(path + ".bak", "x")
	_check(file.read().result == SaveFile.Result.INVALID, "nothing readable is reported")
	_check(SaveFile.new("user://missing_folder/save.json").write({"n": 1}) != OK, "a failed write is reported")

	# A damaged save does not stop the game from opening.
	_delete_saves()
	_put(path, "garbage")
	await _launch()
	_check(clock.day == 1 and hud.feed.get_node("%Notice").text.contains("guardado"), "the game starts over and says why")
	_check(inventory.bag.count_of(&"potato_seeds") == 5, "with the starting items")

	# Opening a map directly never touches a save.
	_delete_saves()
	await _open("res://scenes/levels/farm.tscn")
	session.saving_enabled = false
	await session.end_day(player)
	_check(_save_files().is_empty() and clock.day == 2, "maps opened on their own do not write saves")


func _put(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()
