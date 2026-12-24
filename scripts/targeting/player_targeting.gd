extends Node2D
class_name PlayerTargeting
## Único lugar que decide o que o mouse aponta, se está ao alcance e se há um
## obstáculo no caminho. Ferramentas, plantio, colheita e interações usam as mesmas
## regras.

const FEET := Vector2(0, -2)
const SCENERY_LAYER := 1 << 0
## Alcance das mãos, em tiles: interações e colheita.
const HAND_REACH := 1
const TOO_FAR := "Fora do alcance"
const BLOCKED := "Há algo no caminho"
const DOWN := 0
const LEFT := 1
const RIGHT := 2
const UP := 3

@onready var _player: PlayerController = get_parent()


## Posição do mouse no mundo.
func pointer() -> Vector2:
	return get_global_mouse_position()


## Com o mouse sobre um painel ou botão, nada no mundo é alvo.
func is_over_interface() -> bool:
	return get_viewport().gui_get_hovered_control() != null


func feet() -> Vector2:
	return _player.global_position + FEET


static func cell_at(point: Vector2) -> Vector2i:
	return Vector2i((point / WorldMap.TILE).floor())


## Célula sob um ponto. O alcance vale nas oito direções, a partir da célula do
## jogador.
func aim_at_cell(point: Vector2, reach: int) -> TargetAim:
	var aim := TargetAim.new()
	aim.cell = cell_at(point)
	aim.rect = Rect2(aim.cell * WorldMap.TILE, Vector2.ONE * WorldMap.TILE)
	aim.base = aim.rect
	var steps := (aim.cell - cell_at(feet())).abs()
	if maxi(steps.x, steps.y) > reach:
		_deny(aim, TargetAim.Access.TOO_FAR)
	elif steps != Vector2i.ZERO and _is_blocked(aim.rect.get_center(), aim.rect, null):
		_deny(aim, TargetAim.Access.BLOCKED)
	return aim


## Coletável do tipo pedido sob um ponto. Sem nenhum, devolve a célula apontada.
func aim_at_harvestable(point: Vector2, reach: int, kind: StringName) -> TargetAim:
	var aim := _aim_at_nearest(Harvestable.GROUP, point, reach, func(found: Harvestable) -> bool: return found.kind == kind and found.is_available())
	if aim == null:
		return aim_at_cell(point, reach)
	aim.harvestable = aim.source as Harvestable
	return aim


## Objeto interativo sob um ponto, ou null se não houver.
func aim_at_interaction(point: Vector2) -> TargetAim:
	var aim := _aim_at_nearest(InteractionPoint.GROUP, point, HAND_REACH, func(_found: InteractionPoint) -> bool: return true)
	if aim != null:
		aim.interaction = aim.source as InteractionPoint
		aim.prompt = aim.interaction.prompt
		aim.valid = aim.is_reachable()
	return aim


## Direção do personagem para encarar o alvo. Na célula sob os próprios pés, não muda.
func facing_towards(aim: TargetAim) -> int:
	var is_object := aim.harvestable != null or aim.interaction != null
	if not is_object and aim.base.has_point(feet()):
		return _player.facing_index
	var offset := aim.base.get_center() - feet()
	if absf(offset.x) > absf(offset.y):
		return LEFT if offset.x < 0.0 else RIGHT
	return UP if offset.y < 0.0 else DOWN


# Entre os objetos do grupo desenhados sob o ponto, prefere os que estão ao alcance e,
# entre eles, o que aparece na frente. O grupo oferece is_pointed_at() e base().
func _aim_at_nearest(group: StringName, point: Vector2, reach: int, accepts: Callable) -> TargetAim:
	var best: TargetAim
	for found: Node2D in get_tree().get_nodes_in_group(group):
		if not accepts.call(found) or not found.is_pointed_at(point):
			continue
		var object := found.get_parent() as Node2D
		var aim := _aim_at_object(object, found.base(), reach)
		aim.source = found
		if best == null or _is_better(aim, best):
			best = aim
	return best


func _is_better(aim: TargetAim, best: TargetAim) -> bool:
	if aim.is_reachable() != best.is_reachable():
		return aim.is_reachable()
	return (aim.source.get_parent() as Node2D).global_position.y > (best.source.get_parent() as Node2D).global_position.y


func _aim_at_object(object: Node2D, rect: Rect2, reach: int) -> TargetAim:
	var aim := TargetAim.new()
	aim.base = rect
	aim.rect = Selection.visual(object)
	if not aim.rect.has_area():
		aim.rect = rect
	aim.cell = cell_at(rect.get_center())
	var nearest := feet().clamp(rect.position, rect.end)
	var gap := (nearest - feet()).abs()
	if maxf(gap.x, gap.y) > reach * WorldMap.TILE:
		_deny(aim, TargetAim.Access.TOO_FAR)
	elif gap != Vector2.ZERO and _is_blocked(nearest, rect, object as CollisionObject2D):
		_deny(aim, TargetAim.Access.BLOCKED)
	return aim


func _deny(aim: TargetAim, access: TargetAim.Access) -> void:
	aim.access = access
	aim.reason = TOO_FAR if access == TargetAim.Access.TOO_FAR else BLOCKED


# Só conta o que está entre o jogador e o alvo: uma colisão dentro do próprio alvo
# é assunto da regra de cada ação.
func _is_blocked(to: Vector2, target: Rect2, object: CollisionObject2D) -> bool:
	var query := PhysicsRayQueryParameters2D.create(feet(), to, SCENERY_LAYER)
	if object != null:
		query.exclude = [object.get_rid()]
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and not target.has_point(hit.position)
