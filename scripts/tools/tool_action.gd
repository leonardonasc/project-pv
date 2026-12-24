extends Resource
class_name ToolAction
## Base das ações de ferramentas. aim() diz se a ação serve no ponto indicado;
## apply() só é chamada com um alvo válido. Alcance e obstáculos vêm prontos de
## PlayerTargeting: cada ação só acrescenta a própria regra.


func aim(user: ToolUser, tool: ToolData, point: Vector2) -> TargetAim:
	return user.targeting().aim_at_cell(point, tool.reach)


func apply(_user: ToolUser, _tool: ToolData, _aim: TargetAim) -> void:
	pass
