extends RefCounted
class_name HeldGroup
## Lembrança de como estava o que acabou de ser pego: a orientação, o lugar de origem e o
## que havia em cima. Os objetos em si estão na mochila; isto só permite recolocá-los
## juntos ou desistir. Vale enquanto o objeto estiver na mão.

var uid: String
var facing: int
var origin: Vector2
var map: WorldMap
## Identidade do móvel em que o objeto estava, ou vazio.
var support_uid := ""
## [{"uid", "item", "facing", "offset"}]
var riders: Array[Dictionary] = []


static func of(piece: Movable) -> HeldGroup:
	var group := HeldGroup.new()
	group.uid = piece.uid
	group.facing = piece.facing
	group.origin = piece.place
	group.map = _map_of(piece)
	if piece.support != null:
		group.support_uid = piece.support.uid
	for rider in piece.riders():
		group.riders.append({"uid": rider.uid, "item": rider.item, "facing": rider.facing, "offset": rider.place - piece.place})
	return group


static func _map_of(piece: Movable) -> WorldMap:
	var node: Node = piece
	while node != null and node is not WorldMap:
		node = node.get_parent()
	return node
