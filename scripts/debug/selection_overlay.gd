extends Node2D
class_name SelectionOverlay
## Debug: áreas de cada objeto que o mouse pode apontar. Azul = desenho selecionável;
## amarelo = base que mede o alcance; vermelho = colisão física; branco = apontado
## agora. Alterna com a ação debug_selection.

const VISUAL := Color(0.3, 0.8, 1.0, 0.9)
const BASE := Color(1.0, 0.85, 0.2, 0.9)
const BODY := Color(1.0, 0.25, 0.25, 0.9)
const GROUPS: Array[StringName] = [Harvestable.GROUP, InteractionPoint.GROUP, Movable.GROUP]

@onready var _targeting: PlayerTargeting = $"../Targeting"


func _ready() -> void:
	top_level = true
	z_index = 5
	visible = DebugSettings.current().shows_selection_areas()
	set_process_unhandled_input(OS.is_debug_build())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_selection") and not event.is_echo():
		visible = not visible


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


func _draw() -> void:
	var point := _targeting.pointer()
	for group in GROUPS:
		for found: Node2D in get_tree().get_nodes_in_group(group):
			var object := found.get_parent() as Node2D
			_outline(Selection.shape_rect(object), BODY)
			_outline(found.base(), BASE)
			_outline(Selection.visual(object), Color.WHITE if found.is_pointed_at(point) else VISUAL)


func _outline(area: Rect2, color: Color) -> void:
	if area.has_area():
		draw_rect(area, color, false, 1.0)
