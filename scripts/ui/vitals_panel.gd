extends Control
class_name VitalsPanel
## Barras de vida, stamina e água no canto de baixo, à direita. Cada uma aparece só
## quando importa; a stamina, enquanto há uma ferramenta na mão.

const MARGIN := 12.0
const GAP := 6.0

@onready var health: EnergyBar = %HealthBar
@onready var stamina: EnergyBar = %EnergyBar
@onready var water: EnergyBar = %WaterBar

@onready var _player: PlayerController = owner.get_parent()
@onready var _inventory: PlayerInventory = _player.get_node("Inventory")


func _ready() -> void:
	health.watch(_player.get_node("Health"))
	stamina.watch(_player.get_node("Energy"))
	# A reserva de água ainda não existe: a barra espera por um nó Water no jogador.
	if _player.has_node("Water"):
		water.watch(_player.get_node("Water"))


func _process(_delta: float) -> void:
	stamina.needed = _inventory.selected_item() is ToolData


## No canto; acima da hotbar quando as duas não cabem lado a lado.
func place(hotbar: Control) -> void:
	var room := (get_parent() as Control).size
	var at := room - size - Vector2.ONE * MARGIN
	var bar := Rect2(hotbar.position, hotbar.size * hotbar.scale)
	if hotbar.visible and bar.end.y > at.y and bar.end.x + GAP > at.x and bar.position.y > room.y * 0.5:
		at.y = bar.position.y - GAP - size.y
	position = at
