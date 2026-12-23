extends RefCounted
class_name ToolAim
## Para onde a ferramenta aponta e se ela pode agir ali.

var valid := false
## Área destacada pelo indicador, em coordenadas globais.
var rect := Rect2()
var cell := Vector2i.ZERO
var target: Harvestable
