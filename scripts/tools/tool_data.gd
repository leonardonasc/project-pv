extends ItemData
class_name ToolData
## Item que o jogador usa no mundo. O que ele faz fica em action, então uma
## ferramenta nova ou melhorada é só outro recurso.

@export var action: ToolAction
## Distância do alvo, em tiles, na direção do personagem.
@export_range(1, 5, 1) var reach := 1
@export_range(0.1, 3.0, 0.05, "suffix:s") var use_time := 0.45
## Momento do uso em que o efeito acontece (0 = início, 1 = fim).
@export_range(0.0, 1.0, 0.05) var impact_moment := 0.4
## Sem balanceamento: só tem efeito com PlayerEnergy ligado.
@export_range(0.0, 100.0, 0.5) var energy_cost := 1.0
## Quanto cada golpe desgasta um objeto coletável.
@export_range(1, 20, 1) var power := 1
@export var tier := 1

@export_group("Aparência e som")
@export var sheet_down: Texture2D
@export var sheet_side: Texture2D
@export var sheet_up: Texture2D
@export_range(1, 12, 1) var sheet_frames := 4
## Ajuste do desenho de costas, para a ferramenta não se afastar do corpo.
@export var offset_up := Vector2.ZERO
## Toca só quando a ação tem efeito.
@export var impact_sound: AudioStream


func sheet_for(facing_index: int) -> Texture2D:
	match facing_index:
		0:
			return sheet_down
		3:
			return sheet_up
	return sheet_side
