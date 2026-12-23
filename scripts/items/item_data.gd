extends Resource
class_name ItemData
## Definição de um item. Compartilhada por todas as pilhas dele: nunca guarde
## aqui estado de jogo, como quantidade ou desgaste.

enum Category { TOOL, MATERIAL, PRODUCE, SEED }

const CATEGORY_NAMES := { Category.TOOL: "Ferramenta", Category.MATERIAL: "Material", Category.PRODUCE: "Colheita", Category.SEED: "Semente" }

## Único e definitivo: é o que os saves guardam. Não mude depois de publicado.
@export var id: StringName
@export var display_name: String
@export_multiline var description: String
@export var icon: Texture2D
@export var category := Category.MATERIAL
@export_range(1, 999, 1) var max_stack := 99


func category_name() -> String:
	return CATEGORY_NAMES[category]
