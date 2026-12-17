extends Area2D
class_name MapTransition

@export_file("*.tscn") var target_scene_path: String
@export var target_map_id: StringName
@export var target_entry: StringName = &"start"
var _locked := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _locked or not body is PlayerController or target_scene_path.is_empty():
		return
	_locked = true
	var target_scene := load(target_scene_path) as PackedScene
	if target_scene != null:
		get_node("/root/WorldManager").call("request_map_change", target_scene, target_entry, body as PlayerController)
	else:
		_locked = false
