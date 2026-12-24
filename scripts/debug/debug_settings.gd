extends Resource
class_name DebugSettings
## Ajudas de validação, todas em resources/debug/debug_settings.tres. Nada aqui vale
## em uma build de produção (exportada sem debug), mesmo que esteja ligado.

const PATH := "res://resources/debug/debug_settings.tres"

## Barra de crescimento acima de cada plantação.
@export var crop_progress_bars := true
## Áreas de seleção, base e colisão dos objetos visíveis desde o começo. Durante o
## jogo, F3 (ação debug_selection) liga e desliga.
@export var selection_areas := false
## Itens entregues ao abrir uma partida que ainda não os tem.
@export var test_items: Array[ItemData]


static func current() -> DebugSettings:
	return load(PATH) as DebugSettings


func shows_crop_progress() -> bool:
	return crop_progress_bars and OS.is_debug_build()


func shows_selection_areas() -> bool:
	return selection_areas and OS.is_debug_build()


func test_items_to_give() -> Array[ItemData]:
	return test_items if OS.is_debug_build() else ([] as Array[ItemData])
