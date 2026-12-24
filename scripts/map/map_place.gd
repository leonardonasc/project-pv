extends Resource
class_name MapPlace
## Um lugar com nome dentro de uma região. Com interior_id, quem está dentro dele
## aparece aqui.

@export var title: String
@export var region: StringName
## Posição na região, em tiles.
@export var tile := Vector2()
@export var interior_id: StringName
