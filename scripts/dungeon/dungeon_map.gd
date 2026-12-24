extends WorldMap
class_name DungeonMap
## Mapa subterrâneo. Além do que todo mapa guarda, lembra quais alavancas já foram
## puxadas. As alavancas são identificadas pelo caminho na cena: não as renomeie depois de
## publicar.


func capture_state() -> Dictionary:
	var state := super.capture_state()
	var pulled: Array[String] = []
	for lever in _levers():
		if lever.is_pulled:
			pulled.append(String(get_path_to(lever)))
	state["levers"] = pulled
	return state


func restore_state(state: Dictionary) -> void:
	# Antes do resto: um portão aberto muda aonde os barris do dia podem chegar.
	var pulled: Variant = state.get("levers", [])
	for lever in _levers():
		if pulled is Array and String(get_path_to(lever)) in pulled:
			lever.restore_pulled()
	super.restore_state(state)


func _levers() -> Array[DungeonLever]:
	var found: Array[DungeonLever] = []
	found.assign(find_children("*", "DungeonLever", true, false))
	return found
