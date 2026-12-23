extends ToolAction
class_name TillAction
## Enxada: transforma terreno arável em terra preparada.


func aim(user: ToolUser, tool: ToolData) -> ToolAim:
	var result := super.aim(user, tool)
	var field := user.field()
	result.valid = field != null and field.can_till(result.cell)
	return result


func apply(user: ToolUser, _tool: ToolData, aim_result: ToolAim) -> void:
	user.field().till(aim_result.cell)
