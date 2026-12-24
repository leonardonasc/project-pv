extends ItemData
class_name ToolData
## Item que o jogador usa no mundo. O que ele faz fica em action, então uma
## ferramenta nova ou melhorada é só outro recurso.

## Níveis de ferramenta, do mais fraco ao mais forte. Um nível novo entra no fim,
## com o nome em TIER_NAMES; objetos coletáveis escolhem o mínimo que exigem.
enum Tier { BASIC = 1, IRON = 2 }

const TIER_NAMES := { Tier.BASIC: "básica", Tier.IRON: "de ferro" }

@export var action: ToolAction
## Distância máxima do alvo, em tiles, em qualquer direção.
@export_range(1, 5, 1) var reach := 1
@export_range(0.1, 3.0, 0.05, "suffix:s") var use_time := 0.45
## Momento do uso em que o efeito acontece (0 = início, 1 = fim).
@export_range(0.0, 1.0, 0.05) var impact_moment := 0.4
## Gasta só quando a ação tem efeito. Valor provisório.
@export_range(0.0, 100.0, 0.5) var energy_cost := 1.0
## Quanto cada golpe desgasta um objeto coletável.
@export_range(1, 20, 1) var power := 1
@export var tier := Tier.BASIC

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
