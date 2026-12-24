extends Area2D
class_name MapTransition
## Passagem para outro mapa, ativada quando o personagem chega à área de detecção (a
## forma filha CollisionShape2D, ajustável no editor). Enquanto target_scene_path
## estiver vazio, a passagem fica preparada mas não faz nada.
##
## Quem chega ao mapa já dentro da área precisa sair e voltar para ativá-la, então
## uma passagem nunca devolve o jogador sozinha.

const CLOSED := "Caminho fechado por enquanto"

enum Activation { TOUCH = -1, MOVING_DOWN = 0, MOVING_LEFT = 1, MOVING_RIGHT = 2, MOVING_UP = 3 }

@export_file("*.tscn") var target_scene_path: String
@export var target_map_id: StringName
@export var target_entry: StringName = &"start"
## TOUCH ativa ao encostar. As outras opções exigem andar naquela direção, para
## que passar na frente de uma porta não a abra.
@export var activation := Activation.TOUCH

var _player_inside: PlayerController


func _ready() -> void:
	set_physics_process(false)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _physics_process(_delta: float) -> void:
	if not _player_inside.move_direction.is_zero_approx() and _player_inside.facing_index == activation:
		_activate(_player_inside)


func _on_body_entered(body: Node2D) -> void:
	var player := body as PlayerController
	if player == null or target_scene_path.is_empty() or _worlds().is_changing_map():
		return
	if not _worlds().is_open(target_map_id):
		(player.get_node("Hud") as PlayerHud).feed.notify(CLOSED)
		return
	if activation == Activation.TOUCH:
		_activate(player)
	else:
		_player_inside = player
		set_physics_process(true)


func _on_body_exited(body: Node2D) -> void:
	if body == _player_inside:
		_player_inside = null
		set_physics_process(false)


func _activate(player: PlayerController) -> void:
	_worlds().request_map_change(target_scene_path, target_entry, player)


# Acesso pelo caminho: os testes com --script compilam antes dos autoloads.
func _worlds() -> Node:
	return get_node("/root/WorldManager")
