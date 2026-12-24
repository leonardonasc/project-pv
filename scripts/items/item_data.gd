extends Resource
class_name ItemData
## Definição de um item. Compartilhada por todas as pilhas dele: nunca guarde
## aqui estado de jogo, como quantidade ou desgaste.

enum Category { TOOL, MATERIAL, PRODUCE, SEED, DECORATION }

const CATEGORY_NAMES := { Category.TOOL: "Ferramenta", Category.MATERIAL: "Material", Category.PRODUCE: "Colheita", Category.SEED: "Semente", Category.DECORATION: "Decoração" }

## Único e definitivo: é o que os saves guardam. Não mude depois de publicado.
@export var id: StringName
@export var display_name: String
@export_multiline var description: String
@export var icon: Texture2D
@export var category := Category.MATERIAL
@export_range(1, 999, 1) var max_stack := 99
@export_group("Comércio")
## Preço por unidade, igual em todas as lojas. O de compra tem de ser maior que o de
## venda. 0 = não se compra, ou não se vende.
@export_range(0, 99999, 1) var buy_price := 0
@export_range(0, 99999, 1) var sell_price := 0
@export_group("")


## Verdadeiro se cada unidade tem identidade própria, como os objetos do cenário.
func has_identity() -> bool:
	return false


## Verdadeiro se o personagem ergue o item quando ele está na mão.
func is_held_up() -> bool:
	return category != Category.TOOL


func category_name() -> String:
	return CATEGORY_NAMES[category]
