extends RefCounted
class_name SaveFile
## Lê e grava um save em disco. A primeira linha é o cabeçalho (versão e
## verificação do conteúdo) e a segunda, os dados em JSON.
##
## A gravação vai para um arquivo temporário, que só substitui o save depois de
## conferido; o save anterior vira a cópia ".bak".

enum Result { OK, MISSING, RECOVERED, INVALID }

const FORMAT := "pokevalley-save"
## Aumente ao mudar a estrutura dos dados e converta as versões antigas em _parse.
const VERSION := 1

var path: String


func _init(file_path: String) -> void:
	path = file_path


func write(data: Dictionary) -> Error:
	var body := JSON.stringify(data)
	var header := JSON.stringify({"format": FORMAT, "version": VERSION, "checksum": body.sha256_text()})
	var temporary := path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(header + "\n" + body + "\n")
	file.flush()
	var failed := file.get_error()
	file.close()
	if failed != OK:
		return failed
	if _parse(temporary).is_empty():
		return ERR_FILE_CORRUPT
	# Só um save íntegro pode virar a cópia de segurança.
	if FileAccess.file_exists(path) and not _parse(path).is_empty():
		var backup := DirAccess.rename_absolute(path, path + ".bak")
		if backup != OK:
			return backup
	return DirAccess.rename_absolute(temporary, path)


## Devolve {"result": Result, "data": Dictionary}. Se o save estiver ilegível, usa
## a cópia mais recente que estiver íntegra; arquivos ilegíveis são guardados com
## outro nome, nunca apagados.
func read() -> Dictionary:
	var data := _parse(path)
	if not data.is_empty():
		return {"result": Result.OK, "data": data}
	var damaged := FileAccess.file_exists(path)
	if damaged:
		DirAccess.rename_absolute(path, "%s.invalid-%d" % [path, int(Time.get_unix_time_from_system())])
	for candidate: String in [path + ".tmp", path + ".bak"]:
		data = _parse(candidate)
		if not data.is_empty():
			return {"result": Result.RECOVERED, "data": data}
		damaged = damaged or candidate.ends_with(".bak") and FileAccess.file_exists(candidate)
	return {"result": Result.INVALID if damaged else Result.MISSING, "data": {}}


## O conteúdo mais recente que estiver íntegro, sem mexer em nada.
func peek() -> Dictionary:
	for candidate: String in [path, path + ".tmp", path + ".bak"]:
		var data := _parse(candidate)
		if not data.is_empty():
			return data
	return {}


## Apaga o save e a cópia dele.
func delete() -> void:
	for file: String in [path, path + ".tmp", path + ".bak"]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)


# Vazio se o arquivo não existir, estiver incompleto ou for de outra versão.
func _parse(file_path: String) -> Dictionary:
	var file := FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		return {}
	var header: Variant = _json(file.get_line())
	var body := file.get_line()
	if not header is Dictionary or header.get("format") != FORMAT or header.get("version") != float(VERSION):
		return {}
	if header.get("checksum") != body.sha256_text():
		return {}
	var data: Variant = _json(body)
	return data if data is Dictionary else {}


# JSON.parse_string registra um erro no console para texto inválido; aqui isso é esperado.
func _json(text: String) -> Variant:
	var json := JSON.new()
	return json.data if json.parse(text) == OK else null
