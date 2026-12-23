extends Area2D
class_name MapTransition
## Passagem para outro mapa. Enquanto target_scene_path estiver vazio, a passagem
## fica preparada mas não faz nada.

@export_file("*.tscn") var target_scene_path: String
@export var target_map_id: StringName
@export var target_entry: StringName = &"start"


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not body is PlayerController or target_scene_path.is_empty():
		return
	var target_scene := load(target_scene_path) as PackedScene
	if target_scene == null:
		push_error("Passagem '%s' aponta para uma cena inválida: %s" % [name, target_scene_path])
		return
	# Acesso pelo caminho: os testes com --script compilam antes dos autoloads.
	get_node("/root/WorldManager").request_map_change(target_scene, target_entry, body as PlayerController)
