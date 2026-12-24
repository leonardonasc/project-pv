extends ToolAction
class_name PlantAction
## Planta a semente equipada na terra preparada sob o mouse.


func aim(user: ToolUser, tool: ToolData, point: Vector2) -> TargetAim:
	var result := super.aim(user, tool, point)
	if not result.is_reachable():
		return result
	var field := user.field()
	var crop := (tool as SeedData).crop
	if field == null:
		result.reason = "Não dá para plantar aqui"
	elif field.plant_at(result.cell) != null:
		result.reason = "Retire a planta morta com a foice" if field.plant_at(result.cell).dead else "Já há uma planta aqui"
	elif not crop.grows_in(user.season_id()):
		result.reason = "%s não cresce nesta estação" % crop.display_name
	elif not field.can_plant(result.cell, crop):
		result.reason = "Prepare a terra com a enxada antes de plantar"
	else:
		result.valid = true
	return result


func apply(user: ToolUser, tool: ToolData, aim_result: TargetAim) -> void:
	if user.bag().remove(tool.id, 1):
		user.field().plant(aim_result.cell, (tool as SeedData).crop)
