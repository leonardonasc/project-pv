extends ToolAction
class_name HarvestAction
## Machado, picareta e foice: golpeiam objetos marcados como coletáveis.

## Tipo de coletável que a ferramenta atinge, como "tree" ou "rock".
@export var harvest_kind: StringName


func aim(user: ToolUser, tool: ToolData) -> ToolAim:
	var result := super.aim(user, tool)
	var found := user.harvestable_ahead(tool.reach, harvest_kind)
	if found != null:
		result.target = found
		result.rect = found.highlight_rect()
		result.reason = found.refusal(tool, user.bag())
		result.valid = result.reason.is_empty()
	return result


func apply(user: ToolUser, tool: ToolData, aim_result: ToolAim) -> void:
	aim_result.target.hit(tool.power, user.bag())
