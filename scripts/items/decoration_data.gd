extends ItemData
class_name DecorationData
## Item que vira um objeto do cenário quando colocado. O nó Movable dentro da cena
## aponta de volta para este item, e é isso que torna o objeto recolhível.

const INDOORS := 1
const OUTDOORS := 2

## Guardada como caminho porque a cena também usa este item.
@export_file("*.tscn") var scene_path: String
## Onde o objeto pode ser colocado.
@export_flags("Interiores:1", "Ao ar livre:2") var places := INDOORS

## Depois de colocado, não pode mais ser pego: só quebrado.
@export var fixed := false

## Erguido acima da cabeça enquanto está na mão. Móveis grandes e objetos de parede ou
## tapete só aparecem na prévia.
@export var held_up := false


func has_identity() -> bool:
	return true


func is_held_up() -> bool:
	return held_up


func fits_map(map: WorldMap) -> bool:
	return map.furniture_editable and places & (OUTDOORS if map.outdoors else INDOORS) != 0


## Um objeto novo, ainda fora do mapa. Null se a cena não servir.
func create() -> Movable:
	var scene := load(scene_path) as PackedScene if ResourceLoader.exists(scene_path) else null
	var object := scene.instantiate() if scene != null else null
	var piece := object.get_node_or_null("Movable") as Movable if object != null else null
	if piece == null:
		push_error("A decoração '%s' não tem uma cena com o nó Movable." % id)
		if object != null:
			object.free()
	return piece
