extends RefCounted
class_name Selection
## Onde um objeto pode ser apontado com o mouse: só sobre o que está desenhado. É
## independente da colisão física e da base usada para medir o alcance.

## Folga em volta do desenho, em pixels do mundo.
const TOLERANCE := 1.0


## Retângulo do desenho, em coordenadas globais. Vazio se o objeto não tem um.
static func visual(object: Node) -> Rect2:
	var sprite := sprite_of(object)
	return sprite.global_transform * sprite.get_rect() if sprite != null else Rect2()


## Verdadeiro com o ponto sobre um pixel visível do objeto, ou encostado em um.
static func is_over(object: Node, point: Vector2) -> bool:
	var sprite := sprite_of(object)
	if sprite == null or not (object as CanvasItem).visible or not visual(object).grow(TOLERANCE).has_point(point):
		return false
	var local := sprite.to_local(point)
	for step: Vector2 in [Vector2.ZERO, Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var at := local + step * TOLERANCE
		if sprite.get_rect().has_point(at) and sprite.is_pixel_opaque(at):
			return true
	return false


## Retângulo de uma forma filha, em coordenadas globais. Vazio se não houver.
static func shape_rect(node: Node) -> Rect2:
	var shape_node := node.get_node_or_null("CollisionShape2D") as CollisionShape2D
	return shape_node.global_transform * shape_node.shape.get_rect() if shape_node != null else Rect2()


static func sprite_of(object: Node) -> Sprite2D:
	return object.get_node_or_null("Sprite2D") as Sprite2D
