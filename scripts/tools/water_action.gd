extends ToolAction
class_name WaterAction
## Regador: marca terra preparada como regada.


func aim(user: ToolUser, tool: ToolData) -> ToolAim:
	var result := super.aim(user, tool)
	var field := user.field()
	result.valid = field != null and field.can_water(result.cell)
	if not result.valid:
		result.reason = "Já está regado" if field != null and field.is_watered(result.cell) else "Só dá para regar terra preparada"
	return result


func apply(user: ToolUser, _tool: ToolData, aim_result: ToolAim) -> void:
	user.field().water(aim_result.cell)
