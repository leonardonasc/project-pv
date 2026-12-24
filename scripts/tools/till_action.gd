extends ToolAction
class_name TillAction
## Enxada: transforma terreno arável em terra preparada.


func aim(user: ToolUser, tool: ToolData, point: Vector2) -> TargetAim:
	var result := super.aim(user, tool, point)
	if not result.is_reachable():
		return result
	var field := user.field()
	result.valid = field != null and field.can_till(result.cell)
	if not result.valid:
		result.reason = "A terra já está preparada" if field != null and field.is_tilled(result.cell) else "Não dá para preparar a terra aqui"
	return result


func apply(user: ToolUser, _tool: ToolData, aim_result: TargetAim) -> void:
	user.field().till(aim_result.cell)
