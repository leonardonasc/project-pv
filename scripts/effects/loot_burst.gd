extends Node2D
class_name LootBurst
## Efeito de quebrar um objeto com conteúdo: lascas voam e os itens saltam até o jogador.
## Só mostra; os itens já estão na mochila quando ele começa.

const RISE_TIME := 0.25
const FLY_TIME := 0.3
const CHIP_TIME := 0.5
const CHIP_COLORS: Array[Color] = [Color("8c3b2f"), Color("b85445"), Color("5c2420"), Color("6b7a86")]

@onready var _break_sound: AudioStreamPlayer = $BreakSound
@onready var _collect_sound: AudioStreamPlayer = $CollectSound


func play(stacks: Array[ItemStack], player: Node2D, coin: Texture2D = null) -> void:
	_break_sound.play()
	for index in 12:
		_throw_chip(index)
	var icons: Array[Texture2D] = []
	for stack in stacks:
		icons.append(stack.item.icon)
	if coin != null:
		icons.append(coin)
	for index in icons.size():
		_throw_item(icons[index], index, icons.size(), player)
	var end := create_tween()
	end.tween_interval(RISE_TIME + FLY_TIME)
	end.tween_callback(_collect_sound.play)
	end.tween_interval(1.0)
	end.tween_callback(queue_free)


func _throw_chip(index: int) -> void:
	var chip := ColorRect.new()
	chip.size = Vector2(2 + index % 2, 1 + index % 3 % 2)
	chip.color = CHIP_COLORS[index % CHIP_COLORS.size()]
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.position = Vector2(randf_range(-6, 6), randf_range(-16, -4))
	add_child(chip)
	var ground := Vector2(chip.position.x * 3.0, randf_range(-2, 5))
	var fall := chip.create_tween()
	fall.tween_property(chip, "position", Vector2(chip.position.x * 2.0, chip.position.y - 10), CHIP_TIME * 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	fall.tween_property(chip, "position", ground, CHIP_TIME * 0.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	fall.tween_property(chip, "modulate:a", 0.0, 0.3)


func _throw_item(icon: Texture2D, index: int, count: int, player: Node2D) -> void:
	var picture := Sprite2D.new()
	picture.texture = icon
	picture.position = Vector2(0, -8)
	add_child(picture)
	var top := Vector2((index - (count - 1) * 0.5) * 14.0, -26)
	var fly := picture.create_tween()
	fly.tween_property(picture, "position", top, RISE_TIME).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	fly.tween_method(func(part: float) -> void: _follow(picture, top, player, part), 0.0, 1.0, FLY_TIME)
	fly.tween_callback(picture.hide)


func _follow(picture: Sprite2D, from: Vector2, player: Variant, part: float) -> void:
	var to: Vector2 = to_local(player.global_position) + Vector2(0, -12) if is_instance_valid(player) and player.is_inside_tree() else from
	picture.position = from.lerp(to, part * part)
