extends VBoxContainer
class_name SettingsPage
## Base de uma categoria do menu de configurações.

@export var title: String


## Falso esconde a categoria.
func is_available() -> bool:
	return true


## Mostra os valores atuais.
func refresh() -> void:
	pass


## Falso esconde o botão "Restaurar padrões" nesta categoria.
func has_defaults() -> bool:
	return true


func restore_defaults() -> void:
	pass


## Uma linha com nome, controle deslizante e valor em uma grade de três colunas.
static func add_slider_row(rows: GridContainer, text: String, lowest: float, highest: float, step: float) -> Dictionary:
	var label := Label.new()
	label.text = text
	rows.add_child(label)
	var slider := SteadySlider.new()
	slider.min_value = lowest
	slider.max_value = highest
	slider.step = step
	rows.add_child(slider)
	var value := Label.new()
	value.custom_minimum_size.x = 66
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rows.add_child(value)
	return {"slider": slider, "value": value}
