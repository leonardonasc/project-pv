extends Node2D
class_name Movable
## Torna o objeto pai um móvel ou uma decoração que o jogador pode mudar de lugar. Só
## vale em mapas com furniture_editable; sem este nó, o objeto fica fixo.
##
## Cada área tem um dono: o desenho é o Sprite2D; a colisão física, o
## CollisionShape2D; a interação, o InteractionPoint; a ocupação do chão, footprint.
## A âncora de posicionamento é a origem do objeto.

## FLOOR ocupa o chão; RUG fica no chão, por baixo dos outros; SMALL também pode
## ficar em cima de um móvel com surface_width; WALL só fica na parede.
enum Kind { FLOOR, RUG, SMALL, WALL }

const GROUP := &"movable"

@export var kind := Kind.FLOOR
## O que o objeto vira na mochila. Sem item, ele pode mudar de lugar, mas não pode ser
## guardado: é o caso do baú, que leva o conteúdo junto.
@export var item: DecorationData
## Parte do chão que o objeto ocupa, em relação à origem dele. Vazia, vale a colisão;
## na parede, vale o desenho.
@export var footprint := Rect2()
## Parte do chão em que ninguém passa, quando é maior que a colisão.
@export var blocking := Rect2()
## Passo do alinhamento, em pixels. 0 = o do mapa.
@export_range(0, 16, 1) var grid := 0

@export_group("Orientações")
## Vazio, o objeto só tem um desenho e não gira.
@export var facing_set: FacingSet
## Orientação em que a cena está desenhada.
@export var facing := 0

@export_group("Tampo")
## Largura em que cabem objetos pequenos em cima deste móvel. 0 = nenhum.
@export_range(0.0, 64.0, 1.0) var surface_width := 0.0
## Altura do tampo a partir da base do desenho.
@export_range(0.0, 64.0, 1.0) var surface_height := 12.0
## Altura do tampo antes de o desenho mudar, para achar o que saves antigos deixaram em
## cima. 0 = nunca mudou.
@export_range(0.0, 64.0, 1.0) var old_surface_height := 0.0

## Ponto do mapa em que a base do desenho está. Num tampo, é a posição do objeto
## somada à altura do tampo.
var place := Vector2.ZERO
## Posição de fábrica, definida na cena do mapa.
var home := Vector2.ZERO
var home_facing := 0
## Caminho na cena do mapa, para os que vieram com ela; vazio para os que o jogador
## colocou.
var factory_id := ""
## Identidade que acompanha o objeto por toda a partida. Ver ObjectIds.
var uid := ""
## Móvel em cima do qual este está, ou null.
var support: Movable:
	set(value):
		if support != null and is_instance_valid(support):
			support._loads.erase(self)
		support = value
		if support != null:
			support._loads.append(self)
## Verdadeiro se foi colocado pelo jogador ou gerado, e não posto pela cena do mapa.
var added: bool:
	get:
		return factory_id.is_empty()

var _loads: Array[Movable] = []


func _ready() -> void:
	add_to_group(GROUP)
	home = object().position
	place = home
	home_facing = facing


func object() -> Node2D:
	return get_parent()


## Verdadeiro se o objeto corresponde a um item e pode sair do mapa.
func is_collectible() -> bool:
	return item != null


## Verdadeiro se o jogador pode levar o objeto na mochila.
func can_be_taken() -> bool:
	return is_collectible() and not item.fixed


func is_pointed_at(point: Vector2) -> bool:
	return Selection.is_over(object(), point)


## Quantas orientações o objeto tem.
func facing_count() -> int:
	if object().has_method("facing_count"):
		return object().facing_count()
	return facing_set.facings.size() if facing_set != null else 1


## Muda o desenho, a colisão e a ocupação para outra orientação. O que está em cima
## acompanha o tampo.
func set_facing(index: int) -> void:
	facing = posmod(index, facing_count())
	if facing_set == null:
		return
	var loads := riders()
	var data := facing_set.facings[facing]
	var sprite := Selection.sprite_of(object())
	sprite.region_rect = data.region
	sprite.offset = data.offset
	footprint = data.footprint
	surface_width = data.surface_width
	surface_height = data.surface_height
	for area: Node2D in [object(), object().get_node_or_null("InteractionPoint")]:
		if area != null:
			_set_box(area, data.body)
	for rider in loads:
		var room := maxf(surface_width - rider.base().size.x, 0.0) * 0.5
		rider.set_place(surface_point(clampf(rider.place.x - place.x, -room, room), place), self)


# As cenas compartilham as formas, então cada objeto girado ganha a sua.
func _set_box(area: Node2D, box: Rect2) -> void:
	var shape := area.get_node("CollisionShape2D") as CollisionShape2D
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = box.size
	shape.position = box.get_center() - (area.position if area != object() else Vector2.ZERO)


## Área ocupada se o objeto estivesse em um ponto.
func footprint_at(point: Vector2) -> Rect2:
	var area := footprint
	if not area.has_area():
		area = Selection.sprite_of(object()).get_rect() if kind == Kind.WALL else body_at(Vector2.ZERO)
	return Rect2(area.position + point, area.size)


## Colisão física se o objeto estivesse em um ponto. Vazia se ele não tem.
func body_at(point: Vector2) -> Rect2:
	if blocking.has_area():
		return Rect2(blocking.position + point, blocking.size)
	var shape := object().get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape == null:
		return Rect2()
	var area := shape.transform * shape.shape.get_rect()
	return Rect2(area.position + point, area.size)


func base() -> Rect2:
	return footprint_at(place)


func has_surface() -> bool:
	return surface_width > 0.0


## Ponto do tampo, a partir do centro, se este móvel estivesse em um lugar.
func surface_point(offset: float, at: Vector2) -> Vector2:
	return at + Vector2(offset, -surface_height)


## Em cima de outro móvel, o objeto é ordenado logo à frente dele e só o desenho sobe.
func set_place(point: Vector2, on: Movable = null) -> void:
	place = point
	support = on
	object().position = point if on == null else Vector2(point.x, on.place.y + 1.0)
	var sprite := Selection.sprite_of(object())
	if sprite != null:
		sprite.position.y = point.y - object().position.y


## Muda de lugar levando o que está em cima.
func move_to(point: Vector2, on: Movable = null) -> void:
	var riders := riders()
	var step := point - place
	set_place(point, on)
	for rider in riders:
		rider.set_place(rider.place + step, self)


## O objeto e tudo o que está em cima dele.
func with_riders() -> Array[Movable]:
	var group: Array[Movable] = [self]
	group.append_array(riders())
	return group


## Estado próprio do objeto, como o de uma cerca ou de um barril. Vazio se não há.
func save_state() -> Dictionary:
	return object().save_state() if object().has_method("save_state") else {}


## Estado que o objeto leva para a mochila. Só difere do anterior em um baú, cujo conteúdo
## no mapa é guardado à parte.
func pack_state() -> Dictionary:
	return object().pack_state() if object().has_method("pack_state") else save_state()


func load_state(state: Dictionary) -> void:
	if not state.is_empty() and object().has_method("load_state"):
		object().load_state(state)


func riders() -> Array[Movable]:
	return _loads.filter(func(other: Movable) -> bool: return is_instance_valid(other))
