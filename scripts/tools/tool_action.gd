extends Resource
class_name ToolAction
## Base das ações de ferramentas. aim() decide o alvo e se ele é válido;
## apply() só é chamada com um alvo válido.


func aim(user: ToolUser, tool: ToolData) -> ToolAim:
	var result := ToolAim.new()
	result.cell = user.facing_cell(tool.reach)
	result.rect = Rect2(result.cell * WorldMap.TILE, Vector2.ONE * WorldMap.TILE)
	return result


func apply(_user: ToolUser, _tool: ToolData, _aim: ToolAim) -> void:
	pass
