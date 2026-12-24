extends Node
## Preferências do jogador, separadas do save. Uma categoria nova é outro objeto
## como AudioSettings, com read() e write(), lido e gravado aqui, e uma página em
## scenes/ui/settings_menu.tscn.

var path := "user://settings.cfg"
var audio := AudioSettings.new()
var interface := InterfaceSettings.new()

var _dirty := false


func _ready() -> void:
	audio.changed.connect(_on_changed)
	interface.changed.connect(_on_changed)
	load_settings()


func _exit_tree() -> void:
	save()


func load_settings() -> void:
	var file := ConfigFile.new()
	var error := file.load(path)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_warning("Preferências ilegíveis; valores padrão em uso (erro %d)." % error)
		file.clear()
	audio.read(file)
	interface.read(file)
	_dirty = false


## Grava só se algo mudou desde a última gravação.
func save() -> Error:
	if not _dirty:
		return OK
	var file := ConfigFile.new()
	audio.write(file)
	interface.write(file)
	var error := file.save(path)
	_dirty = error != OK
	return error


func _on_changed() -> void:
	_dirty = true
