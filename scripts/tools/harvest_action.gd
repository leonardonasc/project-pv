extends ToolAction
class_name HarvestAction
## Machado, picareta e foice: golpeiam objetos marcados como coletáveis.

## Tipo de coletável que a ferramenta atinge, como "tree" ou "rock".
@export var harvest_kind: StringName
## Também retira plantas mortas da terra.
@export var clears_dead_crops := false


func aim(user: ToolUser, tool: ToolData, point: Vector2) -> TargetAim:
	var result := user.targeting().aim_at_harvestable(point, tool.reach, harvest_kind)
	if result.harvestable != null and result.is_reachable():
		result.reason = result.harvestable.refusal(tool, user.bag())
		result.valid = result.reason.is_empty()
	elif clears_dead_crops and result.harvestable == null:
		var crop := _dead_crop(user, PlayerTargeting.cell_at(point))
		if crop != null:
			result = user.targeting().aim_at_cell(point, tool.reach)
			result.valid = result.is_reachable()
	return result


func apply(user: ToolUser, tool: ToolData, aim_result: TargetAim) -> void:
	if aim_result.harvestable != null:
		aim_result.harvestable.hit(tool.power, user.bag())
	else:
		user.field().clear_dead(aim_result.cell)


func _dead_crop(user: ToolUser, cell: Vector2i) -> CropPlant:
	var found := user.field().plant_at(cell) if user.field() != null else null
	return found if found != null and found.dead else null
